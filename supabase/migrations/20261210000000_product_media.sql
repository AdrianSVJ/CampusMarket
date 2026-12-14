begin;

-- Repeated creation after a lost HTTP response returns the same seller's draft.
alter table public.products add column client_request_id uuid;
create unique index products_seller_request_idx on public.products(seller_id, client_request_id);
grant insert(client_request_id) on public.products to authenticated;

-- Persist the assigned remote ID before sending any bytes. Jobs survive a
-- product/account deletion so a failed remote destroy can always be retried.
create table public.product_media_jobs (
  id uuid primary key,
  owner_id uuid not null,
  product_id uuid not null,
  slot integer not null check (slot between 0 and 2),
  digest text not null check (digest ~ '^[0-9a-f]{64}$'),
  public_id text not null unique,
  stage text not null check (stage in ('uploading','attached','garbage')),
  due_at timestamptz not null,
  created_at timestamptz not null default now()
);
alter table public.product_media_jobs enable row level security;
revoke all on public.product_media_jobs from public, anon, authenticated;
grant select, insert, update, delete on public.product_media_jobs to service_role;
create index product_media_due_idx on public.product_media_jobs(due_at) where stage <> 'attached';
create index product_media_owner_idx on public.product_media_jobs(owner_id, created_at);
create unique index product_media_slot_idx on public.product_media_jobs(product_id, slot) where stage <> 'garbage';

create function public.reserve_product_media(p_owner uuid, p_product uuid, p_slot integer, p_digest text)
returns jsonb language plpgsql set search_path = '' as $$
declare
  job public.product_media_jobs;
  existing public.product_images;
  new_id uuid := gen_random_uuid();
begin
  perform 1 from public.products where id=p_product and seller_id=p_owner for update;
  if not found then raise no_data_found; end if;
  if p_slot not between 0 and 2 then raise check_violation; end if;
  select * into existing from public.product_images where product_id=p_product and sort_order=p_slot;
  if found then
    if exists(select 1 from public.product_media_jobs where id=existing.id and digest=p_digest and stage='attached') then
      return jsonb_build_object('image',to_jsonb(existing));
    end if;
    raise exception using errcode='55000', message='Posición ocupada';
  end if;
  update public.product_media_jobs set stage='garbage', due_at=now()+interval '2 hours'
    where product_id=p_product and stage='uploading' and due_at<=now();
  if (select count(*) from public.product_images where product_id=p_product) +
     (select count(*) from public.product_media_jobs where product_id=p_product and stage='uploading') >= 3 then
    raise exception using errcode='55000', message='Límite de fotos';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(p_owner::text,0));
  if (select count(*) from public.product_media_jobs where owner_id=p_owner and created_at>now()-interval '1 minute') >= 12 then
    raise exception using errcode='P0429', message='Demasiadas cargas';
  end if;
  insert into public.product_media_jobs values (new_id,p_owner,p_product,p_slot,p_digest,
    'campusmarket/'||p_owner||'/'||p_product||'/'||new_id,'uploading',now()+interval '3 minutes',now())
    returning * into job;
  return jsonb_build_object('id',job.id,'public_id',job.public_id);
end $$;

create function public.confirm_product_media(p_owner uuid, p_product uuid, p_job uuid, p_url text)
returns jsonb language plpgsql set search_path = '' as $$
declare job public.product_media_jobs; image public.product_images;
begin
  perform 1 from public.products where id=p_product and seller_id=p_owner for update;
  if not found then raise no_data_found; end if;
  select * into strict job from public.product_media_jobs where id=p_job and owner_id=p_owner
    and product_id=p_product and stage='uploading' and due_at>now() for update;
  insert into public.product_images(id,product_id,cloudinary_public_id,secure_url,sort_order)
    values(job.id,p_product,job.public_id,p_url,job.slot) returning * into image;
  update public.product_media_jobs set stage='attached' where id=p_job;
  return to_jsonb(image);
end $$;

create function public.queue_removed_product_media() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.product_media_jobs set stage='garbage',due_at=now()
    where id=old.id and public_id=old.cloudinary_public_id;
  return old;
end $$;
create trigger product_images_queue_cleanup after delete on public.product_images
for each row execute function public.queue_removed_product_media();

create function public.detach_product_media(p_owner uuid,p_product uuid,p_image uuid)
returns text language plpgsql set search_path = '' as $$
declare target text;
begin
  perform 1 from public.products where id=p_product and seller_id=p_owner for update;
  if not found then raise no_data_found; end if;
  select public_id into target from public.product_media_jobs where id=p_image
    and owner_id=p_owner and product_id=p_product and stage in ('attached','garbage') for update;
  if not found then
    if exists(select 1 from public.product_images where id=p_image and product_id=p_product) then
      raise exception using errcode='55000', message='Origen de imagen sin verificar';
    end if;
    return null;
  end if;
  delete from public.product_images where id=p_image and product_id=p_product;
  if not exists(select from public.product_images where product_id=p_product) then
    update public.products set status='inactive' where id=p_product and status='available';
  end if;
  return target;
end $$;

create function public.claim_product_media_cleanup()
returns table(id uuid,public_id text) language plpgsql set search_path = '' as $$
begin
  -- A provider may complete an upload even after a timeout; wait past the
  -- signature lifetime before collecting any unconfirmed remote asset.
  update public.product_media_jobs j set stage='garbage',due_at=now()+interval '2 hours'
    where j.stage='uploading' and j.due_at<=now();
  return query with candidates as (
    select j.id from public.product_media_jobs j where j.stage='garbage' and j.due_at<=now()
    order by j.due_at limit 10 for update skip locked
  ) update public.product_media_jobs j set due_at=now()+interval '5 minutes'
    from candidates c where j.id=c.id returning j.id,j.public_id;
end $$;

revoke all on function public.queue_removed_product_media(), public.reserve_product_media(uuid,uuid,integer,text),
  public.confirm_product_media(uuid,uuid,uuid,text), public.detach_product_media(uuid,uuid,uuid),
  public.claim_product_media_cleanup() from public,anon,authenticated;
grant execute on function public.reserve_product_media(uuid,uuid,integer,text),
  public.confirm_product_media(uuid,uuid,uuid,text), public.detach_product_media(uuid,uuid,uuid),
  public.claim_product_media_cleanup() to service_role;
commit;
