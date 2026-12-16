# Matriz de cumplimiento · 14 de diciembre de 2026

Fuente — [Proyecto_Final_Flutter.docx](../Proyecto_Final_Flutter.docx), apartados 1 a 9. La matriz desglosa los requisitos y los controles de entrega del MVP. Cada fila cuenta una vez y se limita a la evidencia indicada. Las verificaciones de componentes no acreditan el recorrido completo en producción.

**Implementación completa por fila** — 24/32 (75,0 %) al sumar los criterios verificados y los implementados que esperan prueba real. **Verificación según la evidencia indicada** — 14/32 (43,8 %). Se excluyen de ambos numeradores los parciales, pendientes y bloqueados. No equivale a una nota ni al porcentaje de pruebas con servicios reales.

| Requisito | Estado | Evidencia | Archivo o funcionalidad | Observaciones |
| --- | --- | --- | --- | --- |
| Planificación | Cumplido y verificado | Objetivo, roles y calendario de siete días | 01_planificacion.md y 02_mvp.md | Calendario original del 2 al 9 de diciembre. |
| Trello | Parcialmente implementado | Cinco listas y 34 tarjetas consultadas | [Tablero](https://trello.com/b/Z327FNBg/campusmarket) y 08_plan_trello.md | Todas en Pendiente al consultar. Actualizar responsables, listas y evidencias. |
| GitHub e integración | Parcialmente implementado | PR 1 a 7 integrados en main | [Repositorio](https://github.com/AdrianSVJ/CampusMarket) | La rama de cierre requiere revisión y PR. |
| Contribuciones individuales | Cumplido y verificado | Historial cruzado con tarjetas y autores | 03_roles.md | Los cambios locales aparecen separados. |
| MVVM | Cumplido y verificado | Vista, estado y contrato separados y probados | CatalogView, CatalogViewModel y ProductRepository | Riverpod inyecta adaptadores. |
| GoRouter y cuatro pantallas | Cumplido y verificado | Pruebas de navegación y guarda Android | app_routes.dart y widget_test.dart | Inicio, catálogo, detalle, mapa, cuenta y otras rutas. |
| Base local real | Cumplido y verificado | SQLite reabierto en Android y Web en el bloque de persistencia | favorites.drift y pruebas.md | Evidencia del 07/12 y pruebas actuales de repositorio. |
| Base en la nube real | Implementado, pendiente de verificación real | PostgreSQL alojado denegó acceso anónimo con 42501 | SupabaseProductRepository | Verificar lectura y escritura autorizadas en nube. |
| Autenticación | Implementado, pendiente de verificación real | Rechazo alojado y ciclo de cuenta con dobles | account_flow_test.dart | Verificar correo, recuperación, caducidad y cierre reales. |
| Operación protegida y RLS | Implementado, pendiente de verificación real | Pruebas locales de acceso ajeno y rechazo remoto anónimo | foundation_rls.sql | Repetir con dos cuentas alojadas. |
| OpenStreetMap | Cumplido y verificado | Teselas reales y atribución en Edge y Pixel 10 en el bloque de mapas | MeetingMap y pruebas.md | Evidencia con publicación de prueba. |
| Marcadores útiles | Cumplido y verificado | Selector, fichas agrupadas, coordenadas y navegación | map_test.dart | Probados con datos controlados. |
| Cloudinary | Implementado, pendiente de verificación real | Código de firma y verificación con HTTP simulado | product-media/handler.ts | Requiere función y secretos configurados. |
| Carga real de fotografías | Bloqueado | OPTIONS de product-media devolvió HTTP 404 | ImageRepository | Comprobar despliegue, una foto real y limpieza. |
| CRUD de publicaciones | Implementado, pendiente de verificación real | Flujo de borrador, estado y foto en pruebas | PublicationViewModel | Ensayar con vendedor autorizado. |
| Catálogo, búsqueda y filtros | Implementado, pendiente de verificación real | Búsqueda, rango, orden y vista adaptable en pruebas | catalog_contact_test.dart y widget_test.dart | Falta catálogo alojado autenticado. |
| Favoritos integrados | Implementado, pendiente de verificación real | Pruebas de lotes, cambio de usuario y pérdida de red | favorites_refresh_test.dart | Repetir venta y reinicio desde la interfaz. |
| Contacto WhatsApp | Implementado, pendiente de verificación real | Validación y codificación de URL probadas | WhatsAppContact | Abrir en ambos clientes sin enviar. |
| Async y await | Cumplido y verificado | Espera de consultas y respuestas tardías en pruebas | FavoritesViewModel | Se corta la escritura si cambia la sesión. |
| Indicadores de carga | Cumplido y verificado | Estados de espera implementados e inspeccionados | CatalogView y vistas de cuenta | Revisar duración con red lenta. |
| Validaciones | Cumplido y verificado | Intervalo inválido y corrección en 360 px | widget_test.dart | También hay restricciones SQL. |
| Manejo de errores | Cumplido y verificado | Pruebas de reintento de mapas y fallo al refrescar | map_test.dart y favorites_refresh_test.dart | Se mantienen instantáneas ante fallo de lectura. |
| Compatibilidad Android | Implementado, pendiente de verificación real | APK release instalado y abierto en Pixel 10 | Inicio y acceso protegido | Falta prueba completa con sesión real. |
| Compatibilidad Web | Implementado, pendiente de verificación real | Compilación y recursos HTTP locales correctos | build/web | Repetir navegación y recarga. Edge falló al iniciar la suite del navegador. |
| Despliegue Web | Parcialmente implementado | Paquete estático y configuración de cabeceras | web/vercel.json y scripts/prepare_web.ps1 | Falta URL HTTPS autorizada desde main. |
| README y manual | Cumplido y verificado | Objetivo, equipo, enlaces y flujos revisados | README.md y manual_usuario.md | Añadir URL de producción al existir. |
| Informe académico | Parcialmente implementado | Word y PDF de tres páginas con tabla de aportes | Informe conjunto del equipo | Incorporar enlaces finales y resultados alojados. |
| Casos de prueba | Cumplido y verificado | Tres casos con entradas, alcance y resultados | pruebas.md e informe | Distinguir servicios alojados y datos controlados. |
| Video demostrativo | Pendiente | Guion para ambos preparado | Recorrido de dos cuentas | Grabar y comprobar permisos. |
| Preparación de la defensa | Cumplido y verificado | Dos guías, recorrido y 36 preguntas | Material privado de estudio | Falta ensayo de los dos integrantes. |
| Presentación y defensa individual | Pendiente | Orden de exposición previsto | Demostración en vivo | Cada integrante explica su código. |
| Entrega única en Teams | Pendiente | Lista de materiales preparada | Entrega del equipo | Verificar aceptación y recibo. |

## Rúbrica y evidencia pendiente

Los 100 puntos de la rúbrica se distribuyen entre planificación y Trello (10), GitHub y aportes (15), Flutter y arquitectura (10), bases de datos (15), autenticación (10), mapa y fotografías (15), asincronía y errores (10), pruebas y documentación (5) y defensa (10). Una integración instalada exige demostración funcional para su evaluación.

La consigna técnica permite otra opción de autenticación y la rúbrica menciona Firebase Authentication. El equipo mantiene Supabase Auth y debe confirmar la equivalencia con el docente.

En Teams, un integrante entrega los enlaces al repositorio con README, al tablero con historial y al video conjunto, junto con el informe de hasta tres páginas. Ambos deben preparar la demostración y su defensa. [Pruebas](pruebas.md) · [Responsabilidades](03_roles.md) · [Instalación y despliegue](instalacion.md)
