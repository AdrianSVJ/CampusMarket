# Equipo y responsabilidades

| Integrante | GitHub | Responsabilidades |
| --- | --- | --- |
| Jonathan Adrian Sanchez Velasco | [AdrianSVJ](https://github.com/AdrianSVJ) | Inicialización, MVVM, configuración, dependencias, contratos, Supabase Auth y PostgreSQL, RLS, perfil, CRUD de publicaciones, Cloudinary, Edge Functions, despliegue Android/Web y pruebas de backend. |
| Ayelen Jadiye Cori Canaviri | [Jadiye132](https://github.com/Jadiye132) | UI/UX, sistema de diseño, GoRouter, responsive, catálogo, búsqueda y filtros, detalles, SQLite con Drift, favoritos, OpenStreetMap con Flutter Map, selector de punto de encuentro, WhatsApp y pruebas de interfaz. |
| Ambos | | Integración, revisión de PR, pruebas funcionales, Trello, documentación, informe, video demostrativo y defensa técnica. |

## Propiedad de archivos

| Área | Responsable |
| --- | --- |
| `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.gitignore`, `config/`, `lib/main.dart`, `lib/app/app.dart`, `lib/core/config/`, `android/` y metadatos Web | Jonathan |
| Router, tema, vista de inicio, widgets compartidos de navegación y pruebas de interfaz | Ayelen |
| Modelos y contratos compartidos, `supabase/` y adaptadores de Auth, perfil, publicaciones y Cloudinary | Jonathan, en coordinación con Ayelen si cambian los contratos |
| `lib/core/database/`, activos Drift en Web, adaptador de favoritos, catálogo y mapas | Ayelen. Ayelen integró el selector en el formulario en el PR #7. |
| README, documentación pública y pruebas de integración | Ambos |

## Aportes para el informe final

| Integrante | Responsabilidad | Tarjeta Trello | Commit o PR | Resultado verificable |
| --- | --- | --- | --- | --- |
| Jonathan | Creación del proyecto Flutter | [Tarjeta 2](https://trello.com/c/bQ2Ah133) | [cadb6c4](https://github.com/AdrianSVJ/CampusMarket/commit/cadb6c49a343eb02862ea463cab49824a556588d) | Base Flutter para Android y Web. |
| Jonathan | Base de datos PostgreSQL y RLS | [Tarjeta 10](https://trello.com/c/OEiyeyVh) | [PR #3](https://github.com/AdrianSVJ/CampusMarket/pull/3) | Esquema, políticas y contratos. |
| Jonathan | Autenticación de usuarios | [Tarjeta 11](https://trello.com/c/OL4LCd1L) | [PR #5](https://github.com/AdrianSVJ/CampusMarket/pull/5) | Cuenta y edición del perfil. |
| Jonathan | CRUD de publicaciones | [Tarjeta 16](https://trello.com/c/iulnsYxH) | [PR #6](https://github.com/AdrianSVJ/CampusMarket/pull/6) | CRUD y carga firmada. Verificación alojada pendiente. |
| Ayelen | Navegación inicial con GoRouter | [Tarjeta 7](https://trello.com/c/dzJmmqtr) | [PR #2](https://github.com/AdrianSVJ/CampusMarket/pull/2) | Rutas y navegación adaptable. |
| Ayelen | SQLite mediante Drift | [Tarjeta 13](https://trello.com/c/Yt4de97t) | [PR #4](https://github.com/AdrianSVJ/CampusMarket/pull/4) | Persistencia de favoritos por usuario. |
| Ayelen | OpenStreetMap y selector de ubicación | [Tarjeta 14](https://trello.com/c/AsyWyjJr) | [PR #7](https://github.com/AdrianSVJ/CampusMarket/pull/7) | Selector, mapas e integración con el editor. |
| Ayelen | Catálogo de productos | [Tarjeta 17](https://trello.com/c/7HkaPGD0) | Sin commit asociado por ahora. Añadir evidencia al completar. | Catálogo, detalle, favoritos, contacto, pruebas y validación SQL de categoría en la rama local. |
