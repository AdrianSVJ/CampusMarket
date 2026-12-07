begin;

insert into public.categories (name) values
  ('Libros'), ('Tecnología'), ('Material universitario'), ('Ropa'),
  ('Accesorios'), ('Deportes'), ('Hogar'), ('Otros')
on conflict (lower(name)) do nothing;

-- Existing rows have no recorded consent. Keep them private until confirmed.
alter table public.products add column contact_phone_consent boolean not null default false;
grant insert (contact_phone_consent), update (contact_phone_consent)
  on public.products to authenticated;

alter policy products_read on public.products using (
  seller_id = (select auth.uid()) or (status = 'available' and contact_phone_consent)
);

create function public.validate_product_changes() returns trigger
language plpgsql set search_path = '' as $$
begin
  if not new.contact_phone_consent and
    (tg_op = 'INSERT' or new.contact_phone is distinct from old.contact_phone
     or new.status = 'available') then
    raise check_violation using message = 'Se requiere consentimiento para el teléfono.';
  end if;
  if tg_op = 'INSERT' or new.category_id is distinct from old.category_id then
    perform 1 from public.categories where id = new.category_id and is_active;
    if not found then
      raise check_violation using message = 'La categoría debe estar activa.';
    end if;
  end if;
  return new;
end;
$$;

create trigger products_validate_changes before insert or update on public.products
for each row execute function public.validate_product_changes();

-- PostgREST can embed product_images and apply typed filters and pagination.
create function public.search_available_products(search_term text default '')
returns setof public.products language sql stable security invoker set search_path = '' as $$
  select p.* from public.products p
  where p.status = 'available' and p.contact_phone_consent and
    (strpos(lower(p.title), lower(btrim(search_term))) > 0 or
     strpos(lower(p.description), lower(btrim(search_term))) > 0);
$$;

-- Disclose only the public profile fields for the seller of a visible listing.
create function public.get_product_seller(product_id uuid)
returns table(id uuid, full_name text, university text, avatar_url text)
language sql stable security definer set search_path = '' as $$
  select s.id, s.full_name, s.university, s.avatar_url
  from public.products p join public.profiles s on s.id = p.seller_id
  where p.id = product_id and auth.uid() is not null and
    (p.seller_id = auth.uid() or (p.status = 'available' and p.contact_phone_consent));
$$;

create function public.save_my_profile(display_name text, school text, avatar text)
returns setof public.profiles language sql security invoker set search_path = '' as $$
  insert into public.profiles (id, full_name, university, avatar_url)
  values (auth.uid(), btrim(display_name), btrim(school), avatar)
  on conflict (id) do update set full_name = excluded.full_name,
    university = excluded.university, avatar_url = excluded.avatar_url
  returning *;
$$;

create function public.set_my_product_status(product_id uuid, next_status public.product_status)
returns setof public.products language plpgsql security definer set search_path = '' as $$
begin
  perform 1 from public.products p where p.id = product_id and p.seller_id = auth.uid()
    for update;
  if not found then
    raise no_data_found;
  end if;
  if next_status = 'available' and not exists
    (select 1 from public.product_images i where i.product_id = $1) then
    raise exception using errcode = '55000', message = 'Falta una fotografía confirmada.';
  end if;
  return query update public.products p set status = next_status
    where p.id = product_id and p.seller_id = auth.uid() returning p.*;
end;
$$;

-- Products with remote assets need verified Cloudinary cleanup in block 3.
create function public.delete_my_product(product_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  perform 1 from public.products p where p.id = product_id and p.seller_id = auth.uid()
    for update;
  if not found then
    raise no_data_found;
  end if;
  if exists (select 1 from public.product_images i where i.product_id = $1) then
    raise exception using errcode = '55000', message = 'Retira las fotografías antes de eliminar.';
  end if;
  delete from public.products p where p.id = product_id and p.seller_id = auth.uid();
end;
$$;

revoke all on function public.validate_product_changes(), public.set_updated_at(),
  public.search_available_products(text), public.get_product_seller(uuid),
  public.save_my_profile(text,text,text), public.set_my_product_status(uuid,public.product_status),
  public.delete_my_product(uuid) from public, anon, authenticated;
grant execute on function public.search_available_products(text), public.get_product_seller(uuid),
  public.save_my_profile(text,text,text), public.set_my_product_status(uuid,public.product_status),
  public.delete_my_product(uuid) to authenticated;

commit;
