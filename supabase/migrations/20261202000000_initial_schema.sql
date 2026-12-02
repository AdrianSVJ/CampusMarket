begin;

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null check (char_length(btrim(full_name)) between 2 and 100),
  university text not null check (char_length(btrim(university)) between 2 and 120),
  avatar_url text check (avatar_url is null or avatar_url ~ '^https://[^[:space:]]+$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.categories (
  id integer generated always as identity primary key,
  name text not null check (name = btrim(name) and char_length(name) between 2 and 80),
  is_active boolean not null default true
);

create unique index categories_name_unique on public.categories (lower(name));

create type public.product_condition as enum ('new', 'used');
create type public.product_status as enum ('available', 'sold', 'inactive');

create table public.products (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  category_id integer not null references public.categories (id) on delete restrict,
  title text not null check (char_length(btrim(title)) between 3 and 100),
  description text not null check (char_length(btrim(description)) between 10 and 2000),
  price numeric(12, 2) not null check (price > 0 and price <> 'NaN'::numeric),
  condition public.product_condition not null,
  status public.product_status not null default 'inactive',
  contact_phone text not null check (contact_phone ~ '^[+][1-9][0-9]{7,14}$'),
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  pickup_location_name text not null check (char_length(btrim(pickup_location_name)) between 2 and 120),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index products_seller_created_idx on public.products (seller_id, created_at desc, id);
create index products_category_idx on public.products (category_id);
create index products_available_created_idx
  on public.products (created_at desc, id) where status = 'available';
create index products_available_price_idx
  on public.products (price, id) where status = 'available';

create table public.product_images (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  cloudinary_public_id text not null unique check (char_length(btrim(cloudinary_public_id)) > 0),
  secure_url text not null check (secure_url ~ '^https://[^[:space:]]+$'),
  sort_order integer not null check (sort_order >= 0),
  created_at timestamptz not null default now(),
  unique (product_id, sort_order)
);

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create trigger products_set_updated_at
before update on public.products
for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_images enable row level security;

revoke all on public.profiles, public.categories, public.products, public.product_images
  from public, anon, authenticated;

grant select on public.profiles, public.categories, public.products, public.product_images
  to authenticated;
grant insert (id, full_name, university, avatar_url),
  update (full_name, university, avatar_url) on public.profiles to authenticated;
grant insert (category_id, title, description, price, condition, contact_phone,
    latitude, longitude, pickup_location_name),
  update (category_id, title, description, price, condition, contact_phone,
    latitude, longitude, pickup_location_name) on public.products to authenticated;
grant select, insert, update, delete on public.profiles, public.categories,
  public.products, public.product_images to service_role;
grant usage, select on sequence public.categories_id_seq to service_role;

create policy profiles_read_own on public.profiles
for select to authenticated using (id = (select auth.uid()));

create policy profiles_insert_own on public.profiles
for insert to authenticated with check (id = (select auth.uid()));

create policy profiles_update_own on public.profiles
for update to authenticated using (id = (select auth.uid()))
with check (id = (select auth.uid()));

-- Existing listings retain a readable category even if it is deactivated.
create policy categories_read on public.categories
for select to authenticated using (true);

create policy products_read on public.products
for select to authenticated
using (status = 'available' or seller_id = (select auth.uid()));

create policy products_insert_own on public.products
for insert to authenticated with check (
  seller_id = (select auth.uid())
  and exists (select 1 from public.categories
    where id = products.category_id and is_active)
);

create policy products_update_own on public.products
for update to authenticated
using (seller_id = (select auth.uid()))
with check (seller_id = (select auth.uid()));

create policy product_images_read on public.product_images
for select to authenticated using (
  exists (select 1 from public.products
    where id = product_images.product_id)
);

commit;
