begin;

-- A category can be archived after a draft was created. Recheck at publication.
-- Existing rows are preserved; only future status transitions are affected.
create or replace function public.set_my_product_status(product_id uuid, next_status public.product_status)
returns setof public.products language plpgsql security definer set search_path = '' as $$
declare listing public.products;
begin
  select * into listing from public.products p
    where p.id = product_id and p.seller_id = auth.uid() for update;
  if not found then raise no_data_found; end if;
  if next_status = 'available' then
    perform 1 from public.categories c where c.id = listing.category_id and c.is_active for share;
    if not found then
      raise check_violation using message = 'Selecciona una categoría activa antes de publicar.';
    end if;
    if not exists (select 1 from public.product_images i where i.product_id = $1) then
      raise exception using errcode = '55000', message = 'Falta una fotografía confirmada.';
    end if;
  end if;
  return query update public.products p set status = next_status
    where p.id = product_id and p.seller_id = auth.uid() returning p.*;
end;
$$;
revoke all on function public.set_my_product_status(uuid,public.product_status) from public, anon;
grant execute on function public.set_my_product_status(uuid,public.product_status) to authenticated;
commit;
