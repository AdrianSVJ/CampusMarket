# Bases de datos y seguridad

## PostgreSQL en Supabase

Las migraciones se aplican por fecha. La primera crea las tablas, índices, permisos y políticas. La segunda agrega ocho categorías, consentimiento de contacto y operaciones de catálogo, perfil y propiedad. [Esquema inicial](../supabase/migrations/20261202000000_initial_schema.sql) · [Migración del Bloque 1](../supabase/migrations/20261206000000_supabase_foundation.sql)

| Entidad | Campos y restricciones | Relaciones e índices |
| --- | --- | --- |
| `profiles` | `id` UUID, `full_name`, `university`, `avatar_url` HTTPS opcional, `created_at`, `updated_at` | PK y FK de `id` a `auth.users`; una cuenta tiene como máximo un perfil. El usuario autenticado guarda su perfil tras confirmar el correo. |
| `categories` | `id` entero autogenerado, `name` único sin distinguir mayúsculas, `is_active` booleano | PK en `id`. Una categoría tiene varias publicaciones y se desactiva cuando deja de ofrecerse. |
| `products` | `id` UUID, `seller_id`, `category_id`, `title`, `description`, `price`, `condition`, `status`, `contact_phone`, `contact_phone_consent`, `latitude`, `longitude`, `pickup_location_name`, `created_at`, `updated_at` | PK en `id`, FK a perfil y categoría. Índices por vendedor/fecha, categoría y catálogo disponible por fecha o precio. |
| `product_images` | `id` UUID, `product_id`, `cloudinary_public_id` único, `secure_url` HTTPS, `sort_order` entero no negativo, `created_at` | PK en `id`, FK al producto con borrado en cascada, unicidad e índice por `(product_id, sort_order)`. |

- `price` usa `numeric(12,2)` y es positivo. La app valida un máximo de dos decimales antes de enviar el valor ya que PostgreSQL ajusta la escala al guardar. El rango del contrato es de 1 a 999999999999 centavos.
- Coordenadas WGS84 en grados decimales y valores finitos. Latitud de −90 a 90 y longitud de −180 a 180. El vendedor confirma que el punto es público.
- `condition` admite `new` y `used`. `status` admite `inactive`, `available` y `sold`. Crear devuelve un borrador inactivo. Publicar lo hace visible y marcar como vendido lo retira del catálogo.
- El teléfono usa formato internacional. El alta exige `contact_phone_consent = true`. Las filas anteriores siguen accesibles al dueño y requieren su consentimiento para aparecer en el catálogo. El formulario debe informar que los compradores autenticados podrán ver el teléfono y el punto público.
- Las fechas son `timestamptz`. El trigger actualiza `updated_at` en perfil y producto. Supabase Auth gestiona credenciales. PostgreSQL no guarda favoritos.

### Acceso por recurso

| Recurso | Cliente autenticado | Backend |
| --- | --- | --- |
| Perfiles | Lee, crea y actualiza el propio perfil. La función `get_product_seller` devuelve nombre, universidad, avatar e ID a partir de un anuncio visible. | Supabase Auth conserva el correo y las credenciales. |
| Categorías | Consulta categorías. El selector filtra activas y el detalle puede resolver una categoría archivada. | Carga datos iniciales y administra categorías. Al cambiar de categoría o reactivar el anuncio, se exige una categoría activa. |
| Productos | Lee disponibles y propios. Crea y edita los suyos con campos permitidos. `seller_id` procede de la sesión y el cliente no puede cambiarlo ni escribir `status` directamente. | Las operaciones de estado y borrado pasan por una operación autenticada que valida propiedad. La publicación comprueba que hay foto confirmada. |
| Imágenes | Lee si tiene acceso al producto asociado. | Confirma y elimina tras verificar al dueño. Para quitar la última foto de un producto disponible, lo desactiva antes. |

Se revocan los permisos de lectura/escritura a visitas anónimas. Verificar en el entorno alojado con sesión ausente y dos cuentas, incluidas lecturas de productos no disponibles y escrituras sobre recursos ajenos. Publicar y quitar la última foto deben serializar la comprobación por producto en el backend. [RLS de Supabase](https://supabase.com/docs/guides/database/postgres/row-level-security)

## SQLite local con Drift

`favorites` guarda una instantánea para que la lista se pueda abrir localmente.

| Columna | Tipo lógico |
| --- | --- |
| `user_id` | TEXT, UUID de la cuenta |
| `product_id` | TEXT, UUID de la publicación |
| `title` | TEXT |
| `price` | INTEGER, centavos de boliviano, mayor que cero |
| `image_url` | TEXT nullable, HTTPS |
| `created_at` | INTEGER, microsegundos desde la época Unix. Dart recupera la fecha en UTC. |

El esquema de versión 1 define la clave primaria compuesta `(user_id, product_id)`. Guardar de nuevo actualiza título, precio e imagen con una sola sentencia y conserva la fecha del primer guardado. La consulta observable ordena por fecha descendente y por ID de producto ascendente en caso de empate. Eliminar una fila ausente es válido. [Esquema y consultas](../lib/core/database/favorites.drift)

Riverpod obtiene la cuenta del lector de sesión compartido. `favoritesProvider` expone la lista observable y `favoritesViewModelProvider` ofrece `save(product)` y `remove(productId)`. Cambiar de cuenta cambia la consulta. Cerrar sesión deja la lista vacía y conserva las filas para el próximo inicio de esa cuenta. La pantalla de favoritos y los botones de las tarjetas consumen estos providers. `refresh()` actualiza instantáneas y retira productos vendidos, ocultos o eliminados solo tras una respuesta remota correcta; un error de red conserva los datos locales. [ViewModel y proveedores](../lib/features/favorites/viewmodels/favorites_view_model.dart)

En Android, Drift abre `campus_market_favorites.sqlite` en los documentos privados de la aplicación. En Web, los datos pertenecen al origen y perfil del navegador. Borrar los datos del sitio o de la aplicación elimina los favoritos. Cada dispositivo mantiene su propia lista. [Instalación y despliegue de Drift Web](instalacion.md#drift-en-el-despliegue-web)

## Carga firmada en Cloudinary

1. Flutter envía los bytes a `product-media` con la sesión del vendedor. La función verifica el token con Supabase Auth y consulta el vendedor bajo RLS antes de invocar operaciones privilegiadas. Acepta JPEG, PNG o WebP y limita la lectura a 5 MiB por imagen.
2. PostgreSQL reserva una de tres posiciones bajo bloqueo del producto. Genera el identificador remoto a partir del dueño, del producto y de un UUID. Repetir una carga confirmada con los mismos bytes y posición devuelve la misma foto. El alta del borrador también admite reintentos mediante un UUID único por vendedor. [Migración de publicaciones e imágenes](../supabase/migrations/20261210000000_product_media.sql)
3. La función firma los parámetros con SHA-256 y envía el archivo a Cloudinary por HTTPS. Antes de asociarlo comprueba el identificador, la URL de entrega de la cuenta configurada, el formato y el tamaño que devolvió el proveedor. Las credenciales de Cloudinary y de servicio residen en el backend. [Firmas de Cloudinary](https://cloudinary.com/documentation/authentication_signatures)
4. El borrado verifica al dueño, desvincula la imagen y desactiva un anuncio disponible si era su última foto. Una cola privada conserva el identificador hasta que Cloudinary confirma su eliminación o ausencia. La tarea programada reintenta los borrados y recoge cargas interrumpidas tras un periodo de gracia de dos horas.

## Revisión final del esquema

La migración `20261214000000_publication_category.sql` reemplaza únicamente la operación de cambio de estado. Revalida la categoría activa al publicar y toma un bloqueo compartido sobre ella; no modifica filas existentes. Las migraciones históricas permanecen intactas. En local, PGlite 0.6.1 aplicó las cuatro migraciones y aprobó ambas suites de roles y propiedad el 14 de diciembre de 2026. Esto no demuestra que las migraciones estén aplicadas en el Supabase alojado.

Estado remoto: la existencia de las versiones `20261210000000` y `20261214000000` en `supabase_migrations.schema_migrations` requiere acceso administrativo para confirmarse. El endpoint `product-media` devolvió 404 el 14 de diciembre. No se aplicaron migraciones remotas durante esta revisión.

```mermaid
erDiagram
  AUTH_USERS ||--o| PROFILES : identifica
  PROFILES ||--o{ PRODUCTS : publica
  CATEGORIES ||--o{ PRODUCTS : clasifica
  PRODUCTS ||--o{ PRODUCT_IMAGES : contiene
```

`product_media_jobs` conserva dueño y producto como UUID sin FK deliberadamente: la cola debe sobrevivir a la eliminación de la cuenta o publicación para limpiar Cloudinary. Guarda digest, posición, identificador remoto, etapa y vencimiento; solamente el rol de servicio puede acceder. SQLite mantiene otra base independiente con la clave `(user_id, product_id)` y no guarda tokens ni teléfonos.
