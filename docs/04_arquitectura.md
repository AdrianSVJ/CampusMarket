# Arquitectura de CampusMarket

```text
lib/
  main.dart               Entrada y ProviderScope
  app/                    MaterialApp, navegación y pantalla inicial
  core/                   config, database, network, theme y utils
  shared/                 modelos y widgets compartidos
  features/
    auth/                 identidad y contrato de acceso
    profile/              perfil y contrato de edición
    catalog/              consulta y categorías
    products/             publicaciones, imágenes y contratos
    favorites/            instantáneas y contrato local
    map/                  mapas, marcadores y selector
    contact/              contacto por WhatsApp y copia alternativa
    settings/             espacio para ajustes futuros
supabase/
  migrations/             esquema, permisos, imágenes y categorías
  functions/              product-media para carga y limpieza
test/                     pruebas de lógica, widgets, cuentas y persistencia
```

La View dibuja y remite eventos al ViewModel. El ViewModel valida entradas, gestiona carga/éxito/error con Riverpod y llama al Repository. El Repository separa la interfaz del adaptador Supabase, Drift o Cloudinary. La raíz instala `ProviderScope`. Los providers exponen contratos y permiten sustituir adaptadores con `overrides` en pruebas.

La aplicación comparte un tema Material 3 y navegación responsive. El catálogo usa `CatalogViewModel` para búsqueda con debounce, filtros, orden y página. Sus providers consultan `ProductRepository` y `CategoryRepository`, implementados por Supabase. Los datos de prueba residen exclusivamente en `test/support/`. [Interfaz y navegación](07_interfaz.md)

El código compartido usa valores compatibles con Web. Las imágenes viajan como bytes obtenidos de `XFile`, y el modelo de mapa usa coordenadas primitivas. El adaptador del mapa convierte entre `PickupLocation` y `LatLng`.

## Dependencias

| Uso | Paquetes |
| --- | --- |
| Interfaz, estado y rutas | `material_ui`, `flutter_riverpod`, `go_router` |
| Cuenta y base remota | `supabase_flutter` |
| Favoritos locales | `drift`, `drift_flutter`; generación con `drift_dev` y `build_runner` |
| OSM y coordenadas | `flutter_map`, `latlong2` |
| Fotos, HTTP y WhatsApp | `image_picker`, `http`, `url_launcher` |

Las versiones resueltas están en `pubspec.lock`. Material se importa desde el paquete separado que usa la plantilla de Flutter 3.50. [Base de datos](05_base_datos.md) documenta la preparación de Drift y [Contratos](06_contrato_integracion.md) las interfaces.

## Flujo integrado

```mermaid
flowchart LR
  View[Views en español] --> VM[ViewModels Riverpod]
  VM --> Contracts[Contratos Dart]
  Contracts --> Supabase[Supabase Auth y PostgreSQL con RLS]
  Contracts --> Drift[SQLite local con Drift]
  Contracts --> Edge[Edge Function product-media]
  Edge --> Cloudinary[Cloudinary]
  View --> Map[OSM: punto público]
  View --> Contact[WhatsApp: enlace autorizado]
```

`productRevisionProvider` invalida catálogo, recientes, detalles y mapa después de mutaciones, incluso si una carga quedó incompleta. Las lecturas remotas observan la sesión. `FavoritesViewModel.refresh()` conserva las filas cuando falla la red y comprueba nuevamente la cuenta antes de escribir respuestas tardías.

Los modelos no importan SDK de Supabase, Cloudinary ni mapas. Las Views reciben el resultado asíncrono, muestran estados y delegan las operaciones. `WhatsAppContact` valida y construye el enlace; `ContactButton` usa el servicio de plataforma y ofrece copia si falla la apertura. `PublicationEditor` conserva su contrato de selección y los bytes de fotos para reintentar.
