-- Read-only. Run in the SQL Editor of the same project as the Flutter app.
-- Shows only check names and booleans. It never calls a privileged RPC.
with rpc(signature) as (
  values
    ('public.reserve_product_media(uuid,uuid,integer,text)'),
    ('public.confirm_product_media(uuid,uuid,uuid,text)'),
    ('public.detach_product_media(uuid,uuid,uuid)'),
    ('public.claim_product_media_cleanup()')
), checks(label, ok) as (
  select signature,
    coalesce(has_function_privilege('service_role', to_regprocedure(signature), 'EXECUTE')
      and not has_function_privilege('authenticated', to_regprocedure(signature), 'EXECUTE')
      and not has_function_privilege('anon', to_regprocedure(signature), 'EXECUTE'), false)
  from rpc
  union all
  select 'products.client_request_id + contact_phone_consent',
    count(*) = 2 from information_schema.columns
    where table_schema = 'public' and table_name = 'products'
      and column_name in ('client_request_id', 'contact_phone_consent')
  union all
  select 'product_images_queue_cleanup', exists (
    select 1 from pg_trigger where tgrelid = to_regclass('public.product_images')
      and tgname = 'product_images_queue_cleanup' and tgenabled in ('O','A'))
  union all
  select 'RLS: products, product_images, product_media_jobs', count(*) = 3
    from pg_tables where schemaname = 'public' and rowsecurity
      and tablename in ('products','product_images','product_media_jobs')
  union all
  select 'product_media_jobs: acceso privado',
    coalesce(has_table_privilege('service_role', to_regclass('public.product_media_jobs'), 'SELECT')
      and not has_table_privilege('authenticated', to_regclass('public.product_media_jobs'), 'SELECT,INSERT,UPDATE,DELETE')
      and not has_table_privilege('anon', to_regclass('public.product_media_jobs'), 'SELECT,INSERT,UPDATE,DELETE'), false)
)
select label as comprobacion, ok from checks order by ok, label;
