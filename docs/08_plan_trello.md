# Seguimiento de CampusMarket

[Tablero del equipo](https://trello.com/b/Z327FNBg/campusmarket) · [Repositorio](https://github.com/AdrianSVJ/CampusMarket)

## Actualización propuesta al 14 de diciembre de 2026

Las 34 tarjetas estaban en Pendiente al consultar el tablero. Ayelen puede abrir cada enlace desde su cuenta, conservar el historial, copiar el bloque correspondiente y asignar a los miembros. Revisar el nombre «En revision» y añadir la tilde. Las fechas son metas del calendario original, no fechas de finalización. Usar la fecha efectiva de cada movimiento. Validar las asignaciones conjuntas con el equipo.

Los enlaces a PR acreditan solo el alcance ya integrado. Las correcciones locales de Ayelen necesitan el enlace del PR final cuando se cree. En revisión incluye entregables locales con verificación o integración pendiente. En Bloqueado, registrar la causa y el paso de desbloqueo. Para cerrar una tarea se requiere evidencia de su criterio y, si hay código, integración en main.

## Pendiente

### [TF · Video demostrativo](https://trello.com/c/FLaFjDrv)

Grabar el recorrido de ambos roles.

- **Responsable** — Jonathan y Ayelen
- **Fecha prevista** — 09/12/2026
- **Aceptación** — Enlace accesible y participación de los dos.
- **Evidencia** — Guion preparado, grabación pendiente
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Entrega final en Teams](https://trello.com/c/jghVOfGb)

Entregar una sola vez el material conjunto.

- **Responsable** — Jonathan
- **Fecha prevista** — 09/12/2026
- **Aceptación** — Verificar recepción y permisos de todos los enlaces.
- **Evidencia** — Falta comprobante de entrega
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

## En proceso

### [T1 · Configuración del tablero Trello](https://trello.com/c/ilOoDNl7)

Distribuir tareas y registrar avance.

- **Responsable** — Jonathan y Ayelen
- **Fecha prevista** — 02/12/2026
- **Aceptación** — Cinco listas, integrantes asignados y evidencias enlazadas.
- **Evidencia** — 34 tarjetas existentes, falta actualizar desde la cuenta de Ayelen
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Generación del APK](https://trello.com/c/XM3fmgBL)

Generar desde main tras integrar el PR.

- **Responsable** — Jonathan
- **Fecha prevista** — 08/12/2026
- **Aceptación** — Instalar y validar el APK definitivo.
- **Evidencia** — Compilación candidata local de Ayelen, pendiente versión de main
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Preparación de la defensa](https://trello.com/c/uEoDXVMH)

Explicar código, integración y decisiones.

- **Responsable** — Jonathan y Ayelen
- **Fecha prevista** — 09/12/2026
- **Aceptación** — Ambos completan ensayo y cambio breve en vivo.
- **Evidencia** — Guías y preguntas preparadas, falta ensayo
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

## En revisión

### [T2 · Configuración de Supabase](https://trello.com/c/P4JVjpLd)

Vincular la aplicación al proyecto existente.

- **Responsable** — Jonathan
- **Fecha prevista** — 04/12/2026
- **Aceptación** — Confirmar migraciones y retornos de Auth en ambas plataformas.
- **Evidencia** — Dos lecturas negativas reales, falta revisión del panel
- **Commit o PR** — [PR #3](https://github.com/AdrianSVJ/CampusMarket/pull/3)

### [T2 · Base de datos PostgreSQL y RLS](https://trello.com/c/OEiyeyVh)

Proteger perfiles, productos e imágenes.

- **Responsable** — Jonathan
- **Fecha prevista** — 04/12/2026
- **Aceptación** — Escrituras ajenas rechazadas en el entorno alojado.
- **Evidencia** — supabase/tests/foundation_rls.sql pasó en PGlite
- **Commit o PR** — [PR #3](https://github.com/AdrianSVJ/CampusMarket/pull/3)

### [T2 · Autenticación de usuarios](https://trello.com/c/OL4LCd1L)

Permitir registro, acceso, recuperación y cierre.

- **Responsable** — Jonathan
- **Fecha prevista** — 04/12/2026
- **Aceptación** — Abrir el enlace de correo en ambas plataformas y cerrar la sesión.
- **Evidencia** — test/account_flow_test.dart con dobles
- **Commit o PR** — [PR #5](https://github.com/AdrianSVJ/CampusMarket/pull/5)

### [T2 · Gestión del perfil](https://trello.com/c/ojejZ5Wu)

Completar y editar el perfil.

- **Responsable** — Jonathan
- **Fecha prevista** — 04/12/2026
- **Aceptación** — Persistencia tras nuevo inicio y edición solo por su dueño.
- **Evidencia** — lib/features/profile, falta ensayo alojado
- **Commit o PR** — [PR #5](https://github.com/AdrianSVJ/CampusMarket/pull/5)

### [T2 · CRUD de publicaciones](https://trello.com/c/iulnsYxH)

Gestionar el ciclo de vida del anuncio.

- **Responsable** — Jonathan
- **Fecha prevista** — 05/12/2026
- **Aceptación** — Publicar con foto y confirmar venta, edición y baja en la nube.
- **Evidencia** — lib/features/products, pendiente foto real
- **Commit o PR** — [PR #6](https://github.com/AdrianSVJ/CampusMarket/pull/6)

### [T2 · Catálogo de productos](https://trello.com/c/7HkaPGD0)

Consultar anuncios disponibles por páginas.

- **Responsable** — Ayelen
- **Fecha prevista** — 06/12/2026
- **Aceptación** — Un comprador ve productos activos y puede avanzar.
- **Evidencia** — SupabaseProductRepository y CatalogViewModel
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [T2 · Búsqueda y filtros](https://trello.com/c/ZKSUNmTb)

Combinar texto, categoría, condición, precio y orden.

- **Responsable** — Ayelen
- **Fecha prevista** — 06/12/2026
- **Aceptación** — Validar intervalos y reiniciar paginación.
- **Evidencia** — test/catalog_contact_test.dart y test/widget_test.dart
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [T2 · Detalles de productos](https://trello.com/c/SZLcJWpW)

Mostrar fotos, datos, vendedor y punto.

- **Responsable** — Ayelen
- **Fecha prevista** — 06/12/2026
- **Aceptación** — Abrir por ID y controlar una publicación retirada.
- **Evidencia** — ProductDetailView y test/widget_test.dart
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [T2 · Favoritos locales](https://trello.com/c/cPJ7XHWZ)

Conectar corazones y actualizar instantáneas.

- **Responsable** — Ayelen
- **Fecha prevista** — 06/12/2026
- **Aceptación** — Conservar sin red y retirar vendidos al refrescar.
- **Evidencia** — test/favorites_refresh_test.dart, base previa PR 4
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [T2 · Contacto mediante WhatsApp](https://trello.com/c/Zxh60LVK)

Preparar contacto consentido y alternativa de copia.

- **Responsable** — Ayelen
- **Fecha prevista** — 06/12/2026
- **Aceptación** — Abrir wa.me desde ambas plataformas sin enviar.
- **Evidencia** — lib/features/contact y pruebas de enlace
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Auditoría de seguridad](https://trello.com/c/JMwPVl08)

Revisar permisos, rutas, archivos y compilación.

- **Responsable** — Ayelen
- **Fecha prevista** — 08/12/2026
- **Aceptación** — Validar además permisos en el proyecto remoto.
- **Evidencia** — Pruebas negativas locales y en Supabase
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Correcciones del backend](https://trello.com/c/Ib6Vlbh7)

Revalidar categoría al activar un anuncio.

- **Responsable** — Ayelen
- **Fecha prevista** — 08/12/2026
- **Aceptación** — Rechazar categorías archivadas sin perder el borrador.
- **Evidencia** — Migración 20261214000000 y prueba SQL local
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Perfeccionamiento de interfaz](https://trello.com/c/h8LS1sjN)

Ajustar filtros, navegación y estados.

- **Responsable** — Ayelen
- **Fecha prevista** — 08/12/2026
- **Aceptación** — Sin desbordamiento en anchos probados y errores legibles.
- **Evidencia** — test/widget_test.dart
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Pruebas de SQLite y mapas](https://trello.com/c/8ntTHdct)

Repetir persistencia y selección sobre la versión integrada.

- **Responsable** — Ayelen
- **Fecha prevista** — 08/12/2026
- **Aceptación** — Conservar favorito y coordenadas en Android y Web.
- **Evidencia** — docs/pruebas.md, evidencias previas por componente
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Manual de usuario](https://trello.com/c/RA54MoDr)

Explicar compra, venta y privacidad.

- **Responsable** — Ayelen
- **Fecha prevista** — 09/12/2026
- **Aceptación** — Contrastar instrucciones con la versión integrada.
- **Evidencia** — docs/manual_usuario.md
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Informe académico final](https://trello.com/c/4Igi9xZJ)

Consolidar aportes y tres resultados.

- **Responsable** — Jonathan y Ayelen
- **Fecha prevista** — 09/12/2026
- **Aceptación** — Máximo tres páginas con enlaces finales revisados.
- **Evidencia** — Informe conjunto en Word y PDF, faltan enlaces finales
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

## Terminado

### [T1 · Definición del proyecto y MVP](https://trello.com/c/dZTXWrMU)

Delimitar el intercambio entre estudiantes.

- **Responsable** — Jonathan y Ayelen
- **Fecha prevista** — 02/12/2026
- **Aceptación** — Alcance, flujos y exclusiones documentados.
- **Evidencia** — docs/02_mvp.md
- **Commit o PR** — [PR #1](https://github.com/AdrianSVJ/CampusMarket/pull/1)

### [T1 · Creación del proyecto Flutter](https://trello.com/c/bQ2Ah133)

Crear la aplicación Android y Web.

- **Responsable** — Jonathan
- **Fecha prevista** — 02/12/2026
- **Aceptación** — Arranca una sola aplicación campus_market.
- **Evidencia** — pubspec.yaml y lib/main.dart
- **Commit o PR** — [cadb6c4](https://github.com/AdrianSVJ/CampusMarket/commit/cadb6c49a343eb02862ea463cab49824a556588d)

### [T1 · Configuración del repositorio GitHub](https://trello.com/c/DZik1l9t)

Centralizar el código y la revisión.

- **Responsable** — Jonathan
- **Fecha prevista** — 02/12/2026
- **Aceptación** — main e historial compartidos accesibles.
- **Evidencia** — Repositorio y PR integrados
- **Commit o PR** — [cadb6c4](https://github.com/AdrianSVJ/CampusMarket/commit/cadb6c49a343eb02862ea463cab49824a556588d)

### [T1 · Arquitectura MVVM y contratos](https://trello.com/c/pW2zyhEM)

Separar vista, estado y acceso a datos.

- **Responsable** — Jonathan
- **Fecha prevista** — 02/12/2026
- **Aceptación** — Contratos Dart independientes del proveedor.
- **Evidencia** — lib/core/config y lib/features
- **Commit o PR** — [cadb6c4](https://github.com/AdrianSVJ/CampusMarket/commit/cadb6c49a343eb02862ea463cab49824a556588d)

### [T1 · Organización de la documentación](https://trello.com/c/wq1VxyX5)

Registrar roles y decisiones.

- **Responsable** — Jonathan
- **Fecha prevista** — 02/12/2026
- **Aceptación** — Documentos de planificación y contratos localizables.
- **Evidencia** — docs/01_planificacion.md y docs/06_contrato_integracion.md
- **Commit o PR** — [PR #1](https://github.com/AdrianSVJ/CampusMarket/pull/1)

### [T1 · Diseño visual y componentes](https://trello.com/c/fTZHiwcd)

Unificar controles y navegación.

- **Responsable** — Ayelen
- **Fecha prevista** — 03/12/2026
- **Aceptación** — Diseño adaptable probado en varios anchos.
- **Evidencia** — lib/shared/widgets y test/widget_test.dart
- **Commit o PR** — [PR #2](https://github.com/AdrianSVJ/CampusMarket/pull/2)

### [T1 · Navegación inicial con GoRouter](https://trello.com/c/dzJmmqtr)

Conectar vistas con rutas.

- **Responsable** — Ayelen
- **Fecha prevista** — 03/12/2026
- **Aceptación** — Cuatro o más pantallas navegables.
- **Evidencia** — lib/app/router
- **Commit o PR** — [PR #2](https://github.com/AdrianSVJ/CampusMarket/pull/2)

### [T2 · SQLite mediante Drift](https://trello.com/c/Yt4de97t)

Guardar datos separados por cuenta.

- **Responsable** — Ayelen
- **Fecha prevista** — 04/12/2026
- **Aceptación** — Recuperar filas tras reapertura y evitar duplicados.
- **Evidencia** — docs/pruebas.md y test/favorites_repository_test.dart
- **Commit o PR** — [PR #4](https://github.com/AdrianSVJ/CampusMarket/pull/4)

### [T2 · OpenStreetMap y selector de ubicación](https://trello.com/c/AsyWyjJr)

Elegir un punto público y navegar a la ficha.

- **Responsable** — Ayelen
- **Fecha prevista** — 05/12/2026
- **Aceptación** — Selector, retorno y marcadores con atribución verificados.
- **Evidencia** — Pruebas del mapa en Edge y Pixel 10 en docs/pruebas.md
- **Commit o PR** — [PR #7](https://github.com/AdrianSVJ/CampusMarket/pull/7)

## Bloqueado

### [T2 · Integración de Cloudinary](https://trello.com/c/xgOWbYVd)

Firmar y confirmar imágenes desde el servidor.

- **Responsable** — Jonathan
- **Fecha prevista** — 05/12/2026
- **Aceptación** — Subir una foto real y comprobar borrado autorizado.
- **Evidencia** — product-media respondió HTTP 404. Configurar secretos y desplegar.
- **Commit o PR** — [PR #6](https://github.com/AdrianSVJ/CampusMarket/pull/6)

### [T2 · Pruebas de integración del MVP](https://trello.com/c/8xz6KMQu)

Comprar y vender con dos usuarios de ensayo.

- **Responsable** — Jonathan y Ayelen
- **Fecha prevista** — 07/12/2026
- **Aceptación** — Completar el recorrido alojado con fotos.
- **Evidencia** — docs/pruebas.md, faltan cuentas autorizadas y función
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Pruebas funcionales Android y Web](https://trello.com/c/jNFNS6JV)

Validar la versión integrada.

- **Responsable** — Jonathan y Ayelen
- **Fecha prevista** — 08/12/2026
- **Aceptación** — Recorrer los dos roles y comprobar errores de red.
- **Evidencia** — Pendiente entorno con fotos y cuentas de ensayo
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

### [TF · Despliegue Web](https://trello.com/c/GmCDKvHM)

Publicar el paquete estático desde main.

- **Responsable** — Jonathan
- **Fecha prevista** — 08/12/2026
- **Aceptación** — URL HTTPS probada, retornos de Auth y persistencia.
- **Evidencia** — web/vercel.json, pendiente acceso autorizado a hosting
- **Commit o PR** — Sin commit asociado por ahora. Añadir evidencia al completar.

## Plan de siete días

| Día | Fecha | Meta verificable |
| --- | --- | --- |
| 1 | 2 dic. | Definir MVP, roles, contratos y arquitectura, iniciar la app y preparar tablero y repositorio. |
| 2 | 3 dic. | Integrar navegación y sistema visual inicial en GitHub. |
| 3 | 4 dic. | Demostrar Auth, consultas Supabase y persistencia de favoritos local. |
| 4 | 5 dic. | Mostrar carga/lectura de foto, selector y marcador OSM. |
| 5 | 6 dic. | Integrar catálogo y formularios, mostrar estados de carga y errores. |
| 6 | 7 dic. | Completar Tarea 2 y probar el recorrido, corregir fallas y preparar README y demostración. |
| 7 | 8 dic. | Demostrar el producto entre integrantes, ensayar la defensa y revisar evidencias de Trello y GitHub. |

El 9 de diciembre corresponde a la entrega final y la demostración según el calendario indicado. En cada seguimiento, dedicar un minuto a qué se terminó, qué sigue y qué bloqueos existen.
