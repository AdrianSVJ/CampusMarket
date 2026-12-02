# Alcance del MVP

Una misma cuenta inicia sesión, compra y vende. Una persona publica con foto y punto de encuentro. Otra consulta la publicación en el catálogo, ve el marcador, guarda un favorito y contacta al vendedor.

| ID | Requisito funcional | Criterio de aceptación del MVP |
| --- | --- | --- |
| RF01 | Registro, acceso, cierre y recuperación de contraseña | Se crea la cuenta, se confirma si corresponde, se inicia y se cierra sesión y se completa la recuperación por correo. Una sesión ausente no puede publicar. |
| RF02 | Consulta y edición de perfil | El usuario guarda nombre, universidad y avatar opcional y los recupera en otra sesión. |
| RF03 | Publicación con datos y fotos | Se guardan título, descripción, precio en bolivianos, categoría, condición, teléfono, punto público y al menos una foto visible en el detalle. |
| RF04 | Punto público de entrega | El vendedor confirma un punto en OSM con nombre y coordenadas. El comprador ve un marcador y una atribución visible. |
| RF05 | Explorar, buscar, filtrar y abrir detalles | El catálogo muestra productos disponibles. Una búsqueda por título o descripción y los filtros de categoría, condición y rango de precio pueden combinarse. El detalle presenta fotos, precio y ubicación. |
| RF06 | Favoritos | Guardar dos veces el mismo producto deja una fila para esa cuenta. Al reabrir la app se recupera la selección. Quitar un favorito actualiza la lista. |
| RF07 | Contacto | El detalle abre WhatsApp para el teléfono de la publicación y muestra un mensaje si el enlace no puede abrirse. |
| RF08 | Mis publicaciones | El vendedor modifica o elimina su publicación y puede marcarla vendida. Una cuenta ajena no puede modificarla. Una publicación vendida desaparece del catálogo. |

## Requisitos no funcionales

- Android y Web desde el mismo código. La interfaz se acomoda a móvil y escritorio, admite teclado en Web y comunica etiquetas y estados en español.
- Formularios validados, operaciones con `async/await`, estados de carga y errores accionables. Evitar envíos duplicados durante el guardado.
- Claves privadas en servidor, RLS en las tablas expuestas y consentimiento para mostrar el número a usuarios autenticados. El selector usa puntos públicos y conserva la atribución de OSM. [Atribución de OpenStreetMap](https://www.openstreetmap.org/copyright)
- Precio exacto en centavos en Flutter y SQLite. Publicaciones disponibles desde otras sesiones con Supabase y favoritos limitados al usuario y al origen/dispositivo local.
- Archivos, estados de publicación y permisos de una segunda cuenta comprobados mediante pruebas reproducibles.

Fuera de alcance quedan pagos en línea, chat interno, envíos, seguimiento GPS, verificación institucional compleja y panel administrativo. Las pantallas y sus rutas están en [Contratos de integración](06_contrato_integracion.md).
