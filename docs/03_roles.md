# Roles y archivos compartidos

| Responsable | Nombre | Trabajo principal |
| --- | --- | --- |
| Integrante 1 | [Nombre y apellido] | Proyecto, MVVM, dependencias, Supabase, Auth, RLS, perfil, CRUD de productos, formularios de publicación, Cloudinary, despliegue y pruebas de backend. |
| Integrante 2 | [Nombre y apellido] | Diseño y responsive, tema, GoRouter, catálogo, búsquedas, filtros, detalles, Drift, favoritos, OSM, selector de punto, WhatsApp y pruebas de interfaz. |
| Ambos | [Integrantes del equipo] | Documentación, integración, revisión de código, pruebas del recorrido completo y defensa. |

| Archivo o ruta compartida | Responsable de mantener |
| --- | --- |
| `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.gitignore`, `main.dart`, `app/app.dart`, `config/`, `core/config/`, `android/`, metadatos de arranque en `web/` | Integrante 1. El Integrante 2 coordina con él las dependencias y los activos de SQLite Web. |
| `app/router/app_router.dart`, `app/views/home_view.dart`, `core/theme/app_theme.dart`, `shared/widgets/section_scaffold.dart`, `test/widget_test.dart` | Integrante 2 después de integrar la base inicial. |
| `shared/models/*.dart` y cada archivo `features/*/models/*.dart` y `features/*/repositories/*_repository.dart` entregado en Tarea 1 | Integrante 1. Avisa al Integrante 2 antes de cambiar firmas o campos. |
| `supabase/migrations/`, `supabase/functions/`, adaptadores de Auth, perfil, productos y Cloudinary | Integrante 1. |
| `core/database/`, activos Drift en `web/`, adaptador SQLite de favoritos, mapas, vistas y ViewModels del catálogo y los favoritos | Integrante 2. El Integrante 1 integra el selector en el formulario. |
| `README.md`, `AGENTS.md`, `docs/` y pruebas de integración | Ambos. El dueño de la tarjeta registra su evidencia. |

## Aportes para el informe final

| Integrante | Responsabilidad | Tarjeta Trello | Commit o PR | Resultado verificable |
| --- | --- | --- | --- | --- |
| [Integrante 1] | [Área] | [Enlace] | [Enlace] | [Evidencia real] |
| [Integrante 2] | [Área] | [Enlace] | [Enlace] | [Evidencia real] |
