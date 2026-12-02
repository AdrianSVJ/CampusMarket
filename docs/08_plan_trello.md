# Plan de Trello

Tablero del equipo — [Enlace al tablero real pendiente].

Crea las listas **Pendiente**, **En proceso**, **En revisión**, **Terminado** y **Bloqueado**. Carga cada tarjeta en Pendiente, asigna la cuenta real y vincula el commit o PR al entregar. En Bloqueado registra el motivo y la acción necesaria para resolverlo. Mantén los resultados en las tarjetas a medida que se observen.

## Tarea 1 · 2 de diciembre de 2026, 12:00

| Título | Descripción | Responsable | Límite | Criterio de aceptación | Commit o PR |
| --- | --- | --- | --- | --- | --- |
| Definir MVP y crear espacios del equipo | Acordar alcance, roles, backlog y enlazar GitHub y Trello. | Integrante 1 con Integrante 2 | 02/12, 12:00 | README con integrantes y enlaces reales, tablero con las cinco listas y tarjetas asignadas. | [Enlace] |
| Crear la base Flutter | Configurar Android/Web, Material 3, MVVM y dependencias. | Integrante 1 | 02/12, 12:00 | Inicio en español y resultado registrado de análisis, prueba y compilación Web. | [Enlace] |
| Definir datos y contratos | Preparar migración SQL, diseño local, tipos Dart y coordinación del selector. | Integrante 1 | 02/12, 12:00 | Modelo de datos revisable y el Integrante 2 prepara una vista de catálogo usando los contratos. | [Enlace] |

## Tarea 2 · hasta el 7 de diciembre de 2026

| Título | Descripción | Responsable | Límite | Criterio de aceptación | Commit o PR |
| --- | --- | --- | --- | --- | --- |
| Integrar tema y rutas | Diseñar interfaz responsive, navegación y guardas. | Integrante 2 | 03/12 | Cuatro pantallas navegables y acceso protegido demostrado en la integración. | [Enlace] |
| Implementar Auth, perfiles y RLS | Aplicar esquema, cargar categorías y completar ciclo de cuenta. | Integrante 1 | 04/12 | Acceso y recuperación funcionales, perfil editable y prueba negativa entre dos cuentas. | [Enlace] |
| Guardar favoritos con Drift | Crear tabla, conexión Android/Web y acciones locales. | Integrante 2 | 04/12 | Unicidad por cuenta y producto, lectura tras reinicio y aislamiento por cuenta. | [Enlace] |
| Publicar, editar y marcar vendido | Implementar operaciones propias y mapear datos de PostgreSQL. | Integrante 1 | 05/12 | Se guarda un borrador y puede publicarse con foto, editarse, marcarse vendido y eliminarse. | [Enlace] |
| Integrar Cloudinary | Autorizar carga firmada, verificar imagen, guardar y limpiar metadatos. | Integrante 1 | 05/12 | Foto visible desde detalle y acceso denegado para una cuenta ajena. | [Enlace] |
| Implementar selector y marcador OSM | Capturar punto público y mostrarlo con atribución. | Integrante 2 | 05/12 | Se devuelve `PickupLocation` y el marcador coincide con la publicación. | [Enlace] |
| Completar catálogo, detalles y WhatsApp | Conectar filtros, fotos, datos y contacto a repositorios. | Integrante 2 | 06/12 | Búsqueda y filtros combinados, detalle navegable y enlace de WhatsApp válido. | [Enlace] |
| Integrar selector y validar recorrido | Conectar formulario y mapa, probar carga, errores y estados del producto. | Integrantes 1 y 2 | 07/12 | Recorrido de dos cuentas en Android y Web con al menos un caso inválido controlado. | [Enlace] |

## Entrega final · 9 de diciembre de 2026

| Título | Descripción | Responsable | Límite | Criterio de aceptación | Commit o PR |
| --- | --- | --- | --- | --- | --- |
| Cerrar pruebas y preparar despliegue | Ejecutar pruebas de regresión, actualizar las instrucciones de ejecución y comprobar ambas plataformas. | Integrantes 1 y 2 | 08/12 | Tres pruebas documentadas con resultados reales y pasos de ejecución reproducibles. | [Enlace] |
| Preparar informe, video y defensa | Consolidar aportes y grabar la demostración con participación de ambos. | Integrantes 1 y 2 | 09/12 | Informe de hasta tres páginas, tabla de aportes, enlaces válidos y video. | [Enlace] |
| Entregar en Teams | Un integrante publica los materiales del equipo y verifica el envío. | Integrante 1 | 09/12 | Entrega formal con código, Trello, informe y video, lista para demostración. | [Enlace] |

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
