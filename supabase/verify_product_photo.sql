-- Read-only. Use after uploading the original web/icons/Icon-192.png in Flutter Web.
-- This URL identifies a test asset. Keep the result local.
select i.created_at, p.status, j.stage, i.secure_url
from public.product_images i
join public.products p on p.id = i.product_id
join public.product_media_jobs j on j.id = i.id
  and j.product_id = i.product_id
  and j.owner_id = p.seller_id
  and j.slot = i.sort_order
  and j.public_id = i.cloudinary_public_id
where p.title = 'Prueba de foto CampusMarket'
  and p.status = 'available'
  and j.stage = 'attached'
  and j.digest = '3dce99077602f70421c1c6b2a240bc9b83d64d86681d45f2154143310c980be3'
  and i.created_at >= now() - interval '1 hour'
  and i.secure_url like 'https://res.cloudinary.com/%/image/upload/v%/' || j.public_id || '.png'
order by i.created_at desc limit 1;
