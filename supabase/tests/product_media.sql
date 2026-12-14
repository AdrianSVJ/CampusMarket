-- Development DB only. Two identities, real roles and transactional fixtures.
begin;
select set_config('test.owner',gen_random_uuid()::text,true),
       set_config('test.buyer',gen_random_uuid()::text,true);
insert into auth.users(id) values(current_setting('test.owner')::uuid),(current_setting('test.buyer')::uuid);
set local role authenticated;
select set_config('request.jwt.claim.sub',current_setting('test.owner'),true);
select id from public.save_my_profile('Persona QA','Universidad QA',null);
do $$
declare listing uuid; cat int := (select id from public.categories where name='Libros');
  request_id uuid := gen_random_uuid();
begin
  for i in 1..2 loop
    insert into public.products(category_id,title,description,price,condition,contact_phone,contact_phone_consent,
      latitude,longitude,pickup_location_name,client_request_id)
    values(cat,'Libro QA','Descripción QA',12.25,'used','+59170000000',true,0,0,'Campus',request_id)
    on conflict(seller_id,client_request_id) do nothing;
  end loop;
  select id into strict listing from public.products where client_request_id=request_id;
  perform set_config('test.product',listing::text,true);
  begin
    perform public.reserve_product_media(auth.uid(),listing,0,repeat('a',64));
    raise exception 'Client granted administrative RPC';
  exception when insufficient_privilege then null; end;
end $$;
set local role service_role;
do $$
declare owner uuid:=current_setting('test.owner')::uuid; buyer uuid:=current_setting('test.buyer')::uuid;
  p uuid:=current_setting('test.product')::uuid; job jsonb; img jsonb;
begin
  begin
    perform public.reserve_product_media(buyer,p,0,repeat('a',64));
    raise exception 'Reserved a different seller''s listing';
  exception when no_data_found then null; end;
  for i in 0..2 loop
    job:=public.reserve_product_media(owner,p,i,repeat('a',64));
    begin
      perform public.confirm_product_media(buyer,p,(job->>'id')::uuid,'https://example.invalid/test.jpg');
      raise exception 'Buyer confirmed image';
    exception when no_data_found then null; end;
    img:=public.confirm_product_media(owner,p,(job->>'id')::uuid,'https://example.invalid/test.jpg');
    if (public.reserve_product_media(owner,p,i,repeat('a',64))->'image'->>'id') is distinct from (img->>'id') then
      raise exception 'Retry produced different image'; end if;
  end loop;
  begin
    perform public.reserve_product_media(owner,p,3,repeat('a',64));
    raise exception 'Fourth slot allowed';
  exception when check_violation then null; end;
  begin
    perform public.detach_product_media(buyer,p,(img->>'id')::uuid);
    raise exception 'Buyer removed image';
  exception when no_data_found then null; end;
end $$;
set local role authenticated;
select id from public.set_my_product_status(current_setting('test.product')::uuid,'available');
select set_config('request.jwt.claim.sub',current_setting('test.buyer'),true);
do $$ begin
  if (select count(*) from public.product_images where product_id=current_setting('test.product')::uuid)<>3 then
    raise exception 'Available listing photos are missing'; end if;
  update public.products set title='Edición ajena' where id=current_setting('test.product')::uuid;
  if found then raise exception 'Buyer modified listing'; end if;
end $$;
set local role service_role;
do $$
declare owner uuid:=current_setting('test.owner')::uuid; p uuid:=current_setting('test.product')::uuid; img uuid; job jsonb;
begin
  for img in select id from public.product_images where product_id=p loop
    perform public.detach_product_media(owner,p,img);
  end loop;
  if (select status from public.products where id=p) is distinct from 'inactive' then raise exception 'Available listing without photos'; end if;
  if (select count(*) from public.claim_product_media_cleanup() where public_id like 'campusmarket/'||owner||'/%')<>3 then
    raise exception 'Detached images missing from cleanup'; end if;
  job:=public.reserve_product_media(owner,p,0,repeat('b',64));
  update public.product_media_jobs set due_at=now()-interval '1 second' where id=(job->>'id')::uuid;
  perform public.claim_product_media_cleanup();
  if not exists(select from public.product_media_jobs where id=(job->>'id')::uuid and stage='garbage' and due_at>now()) then
    raise exception 'Timed-out upload lost'; end if;
end $$;
set local role authenticated;
select set_config('request.jwt.claim.sub',current_setting('test.owner'),true);
select public.delete_my_product(current_setting('test.product')::uuid);
rollback;
