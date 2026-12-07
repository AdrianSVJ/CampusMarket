# Arquitectura inicial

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
    map/                  espacio para mapa y selector
    settings/             espacio para ajustes futuros
supabase/
  migrations/             esquema SQL inicial revisable
  functions/              diseño de funciones de servidor
test/                     prueba de arranque y rutas
```

La View dibuja y remite eventos al ViewModel. El ViewModel valida entradas, gestiona carga/éxito/error con Riverpod y llama al Repository. El Repository separa la interfaz del adaptador Supabase, Drift o Cloudinary. La raíz instala `ProviderScope`. Cuando haya adaptadores, los providers expondrán los contratos y permitirán sustituirlos con `overrides` en pruebas.

La estructura inicial comparte un tema Material 3 y navegación responsive. El catálogo usa un ViewModel de Riverpod para gestionar la búsqueda y los filtros, y un repositorio de demostración que usa los tipos existentes. [Interfaz y navegación](07_interfaz.md)

El código compartido usa valores compatibles con Web. Las imágenes viajan como bytes obtenidos de `XFile`, y el modelo de mapa usa coordenadas primitivas. El adaptador del mapa convierte entre `PickupLocation` y `LatLng`.

## Dependencias

| Uso | Paquetes |
| --- | --- |
| Interfaz, estado y rutas | `material_ui`, `flutter_riverpod`, `go_router` |
| Cuenta y base remota | `supabase_flutter` |
| Favoritos locales | `drift`, `drift_flutter`; generación con `drift_dev` y `build_runner` |
| OSM y coordenadas | `flutter_map`, `latlong2` |
| Fotos, HTTP y WhatsApp | `image_picker`, `http`, `url_launcher` |

Las versiones resueltas están en `pubspec.lock`. Material se importa desde el paquete separado que usa la plantilla de Flutter 3.50. Para la Tarea 2, [Base de datos](05_base_datos.md) documenta la preparación de Drift y [Contratos](06_contrato_integracion.md) las interfaces.
