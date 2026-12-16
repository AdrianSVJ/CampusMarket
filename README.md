# CampusMarket

CampusMarket facilita la compraventa de productos nuevos y usados entre estudiantes. Permite encontrar artículos, consultar fotografías y acordar un punto público de encuentro mediante WhatsApp desde Android y Web.

## Funcionalidades

- Registro, confirmación de correo, acceso, recuperación y perfil universitario con Supabase Auth.
- Catálogo de Supabase con búsqueda, categoría, condición, precios, orden y paginación.
- Publicaciones propias con hasta tres fotografías de Cloudinary, edición, venta, desactivación y eliminación.
- Detalle con fotos, vendedor, mapa y contacto autorizado por WhatsApp.
- Favoritos por cuenta en SQLite con Drift, instantáneas locales y actualización de disponibilidad.
- OpenStreetMap con marcadores y selector de punto público, sin solicitar GPS.

El entorno alojado requiere completar el despliegue de la función de imágenes. Consulta los [resultados y verificaciones pendientes](docs/pruebas.md) y la [matriz de requisitos](docs/09_requisitos_docente.md).

## Tecnologías y equipo

Flutter/Dart, Material 3, MVVM, Riverpod, GoRouter, Supabase Auth/PostgreSQL, Drift/SQLite, Cloudinary, Edge Functions, flutter_map/OpenStreetMap y url_launcher.

- Jonathan Adrian Sanchez Velasco ([AdrianSVJ](https://github.com/AdrianSVJ)).
- Ayelen Jadiye Cori Canaviri ([Jadiye132](https://github.com/Jadiye132)).

[Repositorio](https://github.com/AdrianSVJ/CampusMarket) · [Trello](https://trello.com/b/Z327FNBg/campusmarket). La aplicación Web todavía no tiene una URL de despliegue verificada.

## Ejecución

Completa `config/defines.local.json` según la [guía de instalación](docs/instalacion.md).

```bat
flutter pub get
flutter run -d edge --web-port=7357 --dart-define-from-file=config/defines.local.json
```

[Manual de usuario](docs/manual_usuario.md) · [Arquitectura](docs/04_arquitectura.md) · [Contribuciones](docs/03_roles.md)
