# Bases de datos y seguridad

## PostgreSQL en Supabase

Las migraciones se aplican por fecha. La primera crea las tablas, índices, permisos y políticas. La segunda agrega ocho categorías, consentimiento de contacto y operaciones de catálogo, perfil y propiedad. [Esquema inicial](../supabase/migrations/20261202000000_initial_schema.sql) · [Migración del Bloque 1](../supabase/migrations/20261206000000_supabase_foundation.sql)

| Entidad | Campos y restricciones | Relaciones e índices |
| --- | --- | --- |
| `profiles` | `id` UUID, `full_name`, `university`, `avatar_url` HTTPS opcional, `created_at`, `updated_at` | PK y FK de `id` a `auth.users`; una cuenta tiene como máximo un perfil. El usuario autenticado guarda su perfil tras confirmar el correo. |
| `categories` | `id` entero autogenerado, `name` único sin distinguir mayúsculas, `is_active` booleano | PK en `id`. Una categoría tiene varias publicaciones y se desactiva cuando deja de ofrecerse. |
| `products` | `id` UUID, `seller_id`, `category_id`, `title`, `description`, `price`, `condition`, `status`, `contact_phone`, `latitude`, `longitude`, `pickup_location_name`, `created_at`, `updated_at` | PK en `id`, FK a perfil y categoría. Índices por vendedor/fecha, categoría y catálogo disponible por fecha o precio. |
| `product_images` | `id` UUID, `product_id`, `cloudinary_public_id` único, `secure_url` HTTPS, `sort_order` entero no negativo, `created_at` | PK en `id`, FK al producto con borrado en cascada, unicidad e índice por `(product_id, sort_order)`. |

- `price` usa `numeric(12,2)` y es positivo. La app valida un máximo de dos decimales antes de enviar el valor ya que PostgreSQL ajusta la escala al guardar. El rango del contrato es de 1 a 999999999999 centavos.
- Coordenadas WGS84 en grados decimales y valores finitos. Latitud de −90 a 90 y longitud de −180 a 180. El vendedor confirma que el punto es público.
- `condition` admite `new` y `used`. `status` admite `inactive`, `available` y `sold`. Crear devuelve un borrador inactivo. Publicar lo hace visible y marcar como vendido lo retira del catálogo.
- El teléfono usa formato internacional. El alta exige `contact_phone_consent = true`. Las filas anteriores siguen accesibles al dueño y requieren su consentimiento para aparecer en el catálogo. El formulario debe informar que los compradores autenticados podrán ver el teléfono y el punto público.
- Las fechas son `timestamptz`. El trigger actualiza `updated_at` en perfil y producto. Supabase Auth gestiona credenciales. PostgreSQL no guarda favoritos.

### Acceso previsto

| Recurso | Cliente autenticado | Backend |
| --- | --- | --- |
| Perfiles | Lee, crea y actualiza el propio perfil. La función `get_product_seller` devuelve nombre, universidad, avatar e ID a partir de un anuncio visible. | Supabase Auth conserva el correo y las credenciales. |
| Categorías | Consulta categorías. El selector filtra activas y el detalle puede resolver una categoría archivada. | Carga datos iniciales y administra categorías. Al cambiar una categoría, el adaptador y el backend deberán exigir que la nueva esté activa. |
| Productos | Lee disponibles y propios. Crea y edita los suyos con campos permitidos. `seller_id` procede de la sesión y el cliente no puede cambiarlo ni escribir `status` directamente. | Las operaciones de estado y borrado pasan por una operación autenticada que valida propiedad. La publicación comprueba que hay foto confirmada. |
| Imágenes | Lee si tiene acceso al producto asociado. | Confirma y elimina tras verificar al dueño. Para quitar la última foto de un producto disponible, lo desactiva antes. |

Se revocan los permisos de lectura/escritura a visitas anónimas. Probar en la Tarea 2 con sesión ausente y dos cuentas, incluidas lecturas de productos no disponibles y escrituras sobre recursos ajenos. Publicar y quitar la última foto deben serializar la comprobación por producto en el backend. [RLS de Supabase](https://supabase.com/docs/guides/database/postgres/row-level-security)

## SQLite local con Drift

`favorites` guarda una instantánea para que la lista se pueda abrir localmente.

| Columna | Tipo lógico |
| --- | --- |
| `user_id` | TEXT, UUID de la cuenta |
| `product_id` | TEXT, UUID de la publicación |
| `title` | TEXT |
| `price` | INTEGER, centavos de boliviano, mayor que cero |
| `image_url` | TEXT nullable, HTTPS |
| `created_at` | DateTime Drift, UTC |

La clave primaria compuesta `(user_id, product_id)` hace idempotente guardar. La consulta por usuario ordena por fecha descendente, seguida del ID para desempatar. El repositorio conserva la fecha del primer guardado al refrescar la instantánea. Al cerrar sesión se deja de observar esa cuenta. La persistencia corresponde al dispositivo Android o al origen y perfil del navegador en Web. Eliminar datos del navegador elimina la base local y un modo de almacenamiento temporal puede impedir persistencia. Ayelen probará con dos usuarios y reabrirá desde el mismo origen.

### Preparación de Drift

La resolución de esta base usa Drift 2.35.4, `drift_flutter` 0.3.1 y `sqlite3` 3.9.2. En Android, el adaptador usará `driftDatabase` con SQLite nativo y archivo en el directorio de documentos de la aplicación. SQLite 3.x usa assets nativos. En Web el navegador necesita los archivos de SQLite/worker aunque Flutter compile la app a JavaScript. [Plataformas de Drift](https://drift.simonbinder.eu/platforms/)

1. Para la Tarea 2, obtener `sqlite3.wasm` y `drift_worker.js` compatibles de la release de Drift 2.35.4 y guardarlos en `web/`. Si cambia la versión, consultar `pubspec.lock` y cambiar ambos en la misma integración. [Release de Drift 2.35.4](https://github.com/simolus3/drift/releases/tag/drift-2.35.4)
2. Pasar `DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js'))` a `driftDatabase`. Generar código después de definir la base con `dart run build_runner build`.
3. Servir `.wasm` como `application/wasm`. OPFS puede requerir `Cross-Origin-Opener-Policy: same-origin` y `Cross-Origin-Embedder-Policy: require-corp` o `credentialless`. Validar que esos encabezados permiten las integraciones de Auth, OSM y Cloudinary antes de activarlos. Comprobar almacenamiento persistente en el navegador y el fallback de IndexedDB. [Guía Web de Drift](https://drift.simonbinder.eu/platforms/web/)

## Carga firmada en Cloudinary

1. Flutter selecciona una imagen y envía a una Edge Function autenticada el `productId`, tipo, tamaño y orden propuesto. La función valida el JWT de Supabase, consulta el producto bajo RLS y comprueba que `seller_id` sea el usuario verificado. Devuelve 401 sin sesión, 403 si la operación está prohibida y 422 para datos inválidos. [Autenticación de Edge Functions](https://supabase.com/docs/guides/functions/auth)
2. El backend limita la frecuencia, valida el número de fotos y genera el ID de imagen bajo una ruta de usuario/producto. Define `public_id`, timestamp, preset y parámetros permitidos. Entrega firma, API key pública de Cloudinary, destino HTTPS y campos firmados. El preset firmado limita formatos, tamaño y reemplazo. [Carga del lado cliente de Cloudinary](https://cloudinary.com/documentation/client_side_uploading)
3. Flutter envía bytes a Cloudinary con los campos firmados. La confirmación en backend verifica que el activo corresponda a la autorización y al dueño, y obtiene sus metadatos verificables antes de persistir `cloudinary_public_id`, `secure_url` y el orden. Los reintentos usan el mismo identificador de carga para evitar filas y activos duplicados. Registrar y limpiar activos huérfanos con un proceso de reintento.
4. Las eliminaciones verifican nuevamente la propiedad. Al borrar un producto, se desactiva, se intentan eliminaciones idempotentes en Cloudinary y se borra la fila al completar la limpieza. Si falla un paso, la publicación permanece inactiva y la operación puede reintentarse. Eliminar una fila SQL no elimina por sí solo el activo remoto.

La Edge Function conserva `CLOUDINARY_API_SECRET` en secretos de Supabase. Si necesita permisos de servicio para registrar metadatos verificados, la credencial se usa en servidor después de verificar identidad y propiedad. Flutter usa solo URL y clave publicable de Supabase y los campos devueltos para cada carga. [Claves de Supabase](https://supabase.com/docs/guides/getting-started/api-keys)
