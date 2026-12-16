-- Run as postgres in the development SQL Editor. All fixtures are rolled back.
begin;
select set_config('campus_test.seller', gen_random_uuid()::text, true),
       set_config('campus_test.buyer', gen_random_uuid()::text, true);
insert into auth.users (id) values
  (current_setting('campus_test.seller')::uuid), (current_setting('campus_test.buyer')::uuid);

set local role anon;
do $$ begin
  begin
    perform id from public.products;
    raise exception 'Anonymous read succeeded';
  exception when insufficient_privilege then null; end;
end $$;

set local role authenticated;
select set_config('request.jwt.claim.sub', current_setting('campus_test.seller'), true);
-- First authenticated visit provisions the profile. A concurrent retry with
-- registration metadata must preserve the name edited by its owner.
insert into public.profiles (id, full_name, university)
values (auth.uid(), 'Vendedor QA', 'Universidad QA') on conflict (id) do nothing;
select id from public.save_my_profile('Vendedor de prueba', 'Universidad QA', null);
insert into public.profiles (id, full_name, university)
values (auth.uid(), 'Vendedor QA', 'Universidad QA') on conflict (id) do nothing;
do $$
declare
  category integer := (select id from public.categories where name = 'Libros');
  listing uuid;
begin
  begin
    insert into public.products(category_id,title,description,price,condition,contact_phone,
      latitude,longitude,pickup_location_name) values
      (category,'Libro QA','Descripción de prueba',10.15,'used','+59170000000',0,0,'Campus');
    raise exception 'Missing consent accepted';
  exception when check_violation then null; end;
  insert into public.products(category_id,title,description,price,condition,contact_phone,
    contact_phone_consent,latitude,longitude,pickup_location_name) values
    (category,'Libro QA','Descripción de prueba',10.15,'used','+59170000000',true,0,0,'Campus')
    returning id into listing;
  perform set_config('campus_test.product', listing::text, true);
  begin
    perform public.set_my_product_status(listing, 'available');
    raise exception 'Published without a confirmed photo';
  exception when sqlstate '55000' then null; end;
  begin
    update public.products set seller_id = current_setting('campus_test.buyer')::uuid where id = listing;
    raise exception 'Ownership transfer succeeded';
  exception when insufficient_privilege then null; end;
end $$;

select set_config('request.jwt.claim.sub', current_setting('campus_test.buyer'), true);
do $$
declare listing uuid := current_setting('campus_test.product')::uuid;
begin
  if exists (select from public.products where id = listing) or
     exists (select from public.get_product_seller(listing)) then
    raise exception 'Buyer sees inactive listing or seller';
  end if;
end $$;

-- A verified image is simulated by the fixture owner, never by the app role.
reset role;
-- Archiving a category must prevent republishing an existing draft/listing.
update public.categories set is_active = false where name = 'Libros';
set local role authenticated;
select set_config('request.jwt.claim.sub', current_setting('campus_test.seller'), true);
do $$ begin
  begin
    perform public.set_my_product_status(current_setting('campus_test.product')::uuid, 'available');
    raise exception 'Archived category accepted for publication';
  exception when check_violation then null; end;
end $$;
reset role;
update public.categories set is_active = true where name = 'Libros';
insert into public.product_images(product_id, cloudinary_public_id, secure_url, sort_order)
values (current_setting('campus_test.product')::uuid, current_setting('campus_test.product'),
        'https://example.invalid/test.jpg', 0);
set local role authenticated;
select set_config('request.jwt.claim.sub', current_setting('campus_test.seller'), true);
select id from public.set_my_product_status(current_setting('campus_test.product')::uuid, 'available');
select set_config('request.jwt.claim.sub', current_setting('campus_test.buyer'), true);
do $$
declare listing uuid := current_setting('campus_test.product')::uuid;
begin
  if not exists (select from public.search_available_products('  LIBRO  ') where id = listing and price = 10.15)
    or not exists (select from public.product_images where product_id = listing)
    or not exists (select from public.get_product_seller(listing) where full_name = 'Vendedor de prueba')
    or exists (select from public.profiles where id = current_setting('campus_test.seller')::uuid) then
    raise exception 'Unexpected catalog, photo or profile visibility';
  end if;
  update public.products set title = 'Cambio ajeno' where id = listing;
  if found then raise exception 'Buyer modified listing'; end if;
  update public.profiles set full_name = 'Cambio ajeno' where id = current_setting('campus_test.seller')::uuid;
  if found then raise exception 'Buyer modified seller profile'; end if;
  begin
    perform public.delete_my_product(listing);
    raise exception 'Buyer deleted listing';
  exception when no_data_found then null; end;
  begin
    perform public.set_my_product_status(listing, 'sold');
    raise exception 'Buyer changed status';
  exception when no_data_found then null; end;
  begin
    update public.categories set is_active = false where name = 'Libros';
    raise exception 'Buyer changed category';
  exception when insufficient_privilege then null; end;
  begin
    insert into public.product_images(product_id,cloudinary_public_id,secure_url,sort_order)
      values (listing,'unexpected','https://example.invalid/other.jpg',1);
    raise exception 'Buyer attached unverified image';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub', current_setting('campus_test.seller'), true);
update public.products set title = 'Libro actualizado' where id = current_setting('campus_test.product')::uuid;
select id from public.set_my_product_status(current_setting('campus_test.product')::uuid,'sold');
do $$ begin
  if not exists (select from public.products where id = current_setting('campus_test.product')::uuid
    and title = 'Libro actualizado' and status = 'sold') then raise exception 'Owner edit failed'; end if;
  begin
    perform public.delete_my_product(current_setting('campus_test.product')::uuid);
    raise exception 'Deleted before remote cleanup';
  exception when sqlstate '55000' then null; end;
end $$;
select set_config('request.jwt.claim.sub', current_setting('campus_test.buyer'), true);
do $$ begin
  if exists (select from public.product_images where product_id = current_setting('campus_test.product')::uuid)
    or exists (select from public.products where id = current_setting('campus_test.product')::uuid) then
    raise exception 'Buyer sees sold listing'; end if;
end $$;
reset role;
delete from public.product_images where product_id = current_setting('campus_test.product')::uuid;
set local role authenticated;
select set_config('request.jwt.claim.sub', current_setting('campus_test.seller'), true);
select public.delete_my_product(current_setting('campus_test.product')::uuid);
do $$ begin
  if exists (select from public.products where id = current_setting('campus_test.product')::uuid)
    then raise exception 'Owner delete failed'; end if;
end $$;
rollback;
