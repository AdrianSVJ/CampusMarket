# Contratos de integración

Las firmas y los tipos están en `features/*/repositories/`, `features/*/models/` y `shared/models/`. El catálogo de demostración conserva sus proveedores. Para la integración en línea, los ViewModels pueden importar [los proveedores Riverpod](../lib/core/config/repository_providers.dart).

## Proveedores de integración

| Proveedor | Uso |
| --- | --- |
| `authSessionRepositoryProvider` | `watchUser()` emite la sesión inicial y sus cambios. Favoritos puede seguir observando el ID de la cuenta. |
| `authRepositoryProvider` | Implementa las acciones de `AuthRepository`. El registro devuelve `confirmationRequired` si hay que confirmar el correo. |
| `accountSessionProvider` | Estado Riverpod compartido con navegación. Una sesión caducada se trata como invitado hasta su renovación. `AuthUser.isPasswordRecovery` indica que el SDK recibió el evento de recuperación. |
| `profileRepositoryProvider` | Perfil propio y `getSellerForProduct(productId)`. Esta consulta devuelve `PublicSeller?` con ID, nombre, universidad y avatar del vendedor de un anuncio visible. |
| `categoryRepositoryProvider` | Categorías activas para el filtro y consulta por ID para detalles históricos. |
| `productRepositoryProvider` | Catálogo, detalle con fotos ordenadas, publicaciones del usuario y mutaciones autorizadas. |
| `productImageReaderProvider` | `listForProduct(productId)` devuelve las fotos visibles en orden. |
| `imageRepositoryProvider` | Ofrece lectura, carga por bytes y eliminación mediante el contrato `ImageRepository`. El vendedor recibe la foto confirmada con su posición de 0 a 2. |
| `pickupSelectorProvider` | El formulario admite un selector con firma `Future<PickupLocation?> Function(BuildContext, PickupLocation?)`. Las rutas de creación y edición inyectan showPickupLocationPicker mediante un override de Riverpod. El editor pasa su ubicación actual y actualiza nombre, latitud y longitud al confirmar. Cancelar conserva los datos del formulario. También admite edición manual de las coordenadas. |

Las consultas en línea requieren sesión. Al integrar el catálogo, observar la sesión e invalidar las consultas al cambiar de cuenta. Un borrador nuevo requiere `contactPhoneConsent: true` tras la aceptación explícita del vendedor. El valor predeterminado es falso para los consumidores anteriores. Para publicar se necesita una foto confirmada. La eliminación de un anuncio con fotos devuelve `conflict` hasta que el backend complete su limpieza.

| Contrato | Métodos y resultados | Comportamiento |
| --- | --- | --- |
| AuthRepository | `watchUser()` → stream de `AuthUser?`; `signUp(email, password, fullName, university)` → `SignUpStatus`; `signIn(email, password)` → `AuthUser`; `signOut()`, `sendPasswordReset(email)`, `updatePassword(newPassword)` → `void` futuro. | Emitir la sesión inicial y sus cambios. `null` indica ausencia de sesión. Si se exige confirmación, `signUp` devuelve `confirmationRequired`. Completar cambio de contraseña con sesión de recuperación válida. |
| ProfileRepository | `getCurrentProfile()` → `Profile?`; `saveCurrentProfile(fullName, university, avatarUrl?)` → `Profile`. | En la primera consulta autenticada, los datos válidos del registro permiten crear el perfil propio bajo RLS. Se ignoran duplicados para respetar ediciones concurrentes. Si faltan datos, devuelve `null` y la persona puede completar el formulario. Guardar actualiza el perfil propio y un avatar nulo lo quita. |
| CategoryRepository | `listActive()` → `List<Category>`; `getById(categoryId)` → `Category?`. | Orden por nombre ascendente y desempate por ID. El detalle puede consultar una categoría archivada por su ID. |
| ProductRepository | `listAvailable(CatalogQuery)`, `listMine(offset, limit)` → `List<Product>`; `getById(productId)` → `Product?`; `create(draft)`, `update(productId, draft)`, `setStatus(productId, status)` → `Product`; `delete(productId)` → `void` futuro. | Sesión requerida. Crear devuelve un borrador `inactive`, luego se adjuntan fotos y se solicita `available`. Editar conserva imágenes y estado. El detalle devuelve `null` cuando la fila falta o está oculta por RLS. Mis publicaciones incluye los tres estados. |
| ImageRepository | `upload(productId, bytes, fileName, contentType, sortOrder)` → `ProductImage`; `delete(productId, imageId)` → `void` futuro. | Requiere sesión y propiedad. Devuelve metadatos tras confirmación en servidor. Usa `Uint8List` y MIME como `image/jpeg`. |
| FavoritesRepository | `watchByUser(userId)` → stream de `List<Favorite>`; `save(favorite)` y `remove(userId, productId)` → `void` futuro. | Emite lista inicial y cambios. `save` actualiza la instantánea conservando fecha del primer guardado. Eliminar un favorito ya ausente es válido. El ViewModel entrega el ID de la sesión actual y cambia de suscripción al cambiar de cuenta. |

## Campos y convenciones

Al crear un anuncio, el formulario asigna un `ProductDraft.clientRequestId` (UUID) y lo conserva al reintentar. Los consumidores anteriores pueden omitirlo.

- `AuthUser` tiene `id` y `email`. `Profile` usa `id`, `fullName`, `university`, `avatarUrl?`, `createdAt` y `updatedAt`. `Category` usa `id` entero, `name` e `isActive`.
- `Product` usa `id`, `sellerId`, `data` de tipo `ProductDraft`, `status`, fechas de creación y actualización, e `images` ordenadas por `sortOrder`. El borrador tiene `categoryId`, `title`, `description`, `priceCentavos`, `condition`, `contactPhone` y `pickupLocation`. `ProductCondition.newItem` se serializa como `new`. Los estados se mapean por nombre.
- `ProductImage` incluye `id`, `productId`, `cloudinaryPublicId`, `secureUrl`, `sortOrder` y `createdAt`. `Favorite` incluye `userId`, `productId`, `title`, `priceCentavos`, `imageUrl?` y `createdAt`. Fechas UTC, IDs UUID como texto salvo categoría y URLs de imagen HTTPS.
- `CatalogQuery` usa búsqueda opcional por título o descripción, categoría, condición, precio mínimo/máximo inclusivos, orden y paginación. Aplicar `trim` y búsqueda sin distinguir mayúsculas. `offset` es cero o positivo y `limit` va de 1 a 100, con valores iniciales 0 y 20. Desempatar cada orden con el ID en sentido ascendente. La lista vacía indica que no hay más resultados. Una búsqueda nueva reinicia el desplazamiento.
- `PickupLocation` entrega `latitude` y `longitude` como `double` en WGS84 y `name` como `String`. El selector retorna el objeto al confirmar o `null` al cancelar. Ayelen construye el selector y Jonathan lo invoca desde el formulario de publicación.
  El formulario puede usar `PickupLocationField(initialValue: punto, onSaved: ...)` o invocar directamente `await showPickupLocationPicker(context, initial: punto)`. [Selector y campo de formulario](../lib/features/map/views/pickup_location_picker.dart)
- `RepositoryException` expone código y mensaje seguro en español. `validation` indica entrada inválida; `unauthenticated`, falta de sesión; `forbidden`, permiso denegado identificado; `notFound`, recurso ausente o inaccesible para una mutación; `conflict`, duplicado o estado incompatible; `network`, conectividad; `unavailable`, servicio o almacenamiento indisponible; `unexpected`, fallo desconocido. Evitar detalles internos al usuario. Los streams pueden emitir el mismo tipo de error. La View muestra progreso y puede ofrecer reintento ante red o servicio.

## Rutas

| Pantalla | Ruta | Acceso previsto en Tarea 2 |
| --- | --- | --- |
| Inicio | `/` | Inicial, abierta. |
| Inicio de sesión | `/login` | Pública. |
| Registro | `/register` | Pública. |
| Recuperación | `/reset-password` | Solicitud pública; nueva contraseña con sesión de recuperación válida. |
| Catálogo | `/catalog` | Ruta inicial; consulta con sesión. |
| Detalles | `/products/:productId` | Con sesión y visibilidad del producto. |
| Favoritos | `/favorites` | Ruta inicial; datos locales de la cuenta. |
| Publicar | `/products/new` | Sesión y perfil. Registrar la ruta fija antes del parámetro de detalle. |
| Editar publicación | `/products/:productId/edit` | Propietario. |
| Mis publicaciones | `/my-products` | Sesión. |
| Mapa | `/products/:productId/map` | Sesión y visibilidad. El marcador usa el punto de la publicación. Los identificadores del catálogo de demostración muestran un aviso de ejemplo. |
| Mapa de productos | `/map` | Consulta `ProductRepository.listAvailable` por páginas de 50. Un marcador puede agrupar varias publicaciones en las mismas coordenadas. Cada ficha abre el detalle por ID. |
| Perfil | `/profile` | Ruta inicial; datos protegidos con sesión. |

GoRouter observa la sesión y protege las rutas privadas en línea. Sin configuración de Supabase se puede explorar el catálogo de demostración. La recuperación recibe el enlace en la aplicación y abre `/reset-password` al reconocer la sesión de recuperación. [Propiedad de archivos](03_roles.md)
