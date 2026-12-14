# Interfaz inicial de CampusMarket

## Tema y componentes

El tema Material 3 usa índigo `#4F46E5` para las acciones principales, verde `#047857` como color secundario de mayor contraste y fondo `#F8FAFC`. Los colores de texto, superficies, bordes y estados proceden de `ColorScheme`. `AppSpace` y `AppLayout` concentran los espaciados y las medidas de composición. La marca CampusMarket combina dos colores en una misma línea tipográfica.

Los widgets comunes incluyen botones, campos, búsqueda, carga, paneles de estado, confirmación y contenedores de página. El catálogo reutiliza las tarjetas de producto y las etiquetas de categoría y condición. El estado vacío del catálogo permite restablecer la búsqueda. Los paneles de error de carga ofrecen reintento.

## Diseño responsive

| Ancho disponible | Navegación y filtros |
| --- | --- |
| Menos de 960 dp | Barra inferior, categorías de acceso rápido y filtros en una hoja modal desplazable. |
| Desde 960 dp | Navegación superior, filtros laterales y contenido centrado con ancho máximo de 1280 dp. La navegación inferior sigue disponible con escalado de texto alto. |

La cuadrícula decide entre una y cuatro columnas según el espacio disponible para las tarjetas. Los controles táctiles mantienen espacio alrededor y la página se desplaza cuando el contenido supera la altura visible. Las restricciones de tamaño determinan el diseño en ambas plataformas.

## Navegación

| Pantalla | Ruta | Estado |
| --- | --- | --- |
| Inicio | `/` | Accesos a catálogo, favoritos, publicación y mapa de ejemplo. |
| Catálogo | `/catalog` | Búsqueda y filtros combinables con seis productos de demostración. |
| Detalles | `/products/:productId` | Detalle de publicaciones disponibles y ejemplos identificados, con acceso a su ubicación. |
| Favoritos | `/favorites` | Vista preliminar del estado vacío. |
| Publicar | `/products/new` | Formulario de publicación con fotos y selector de ubicación. |
| Editar | `/products/:productId/edit` | Edición de publicaciones propias con ubicación anterior. |
| Mis publicaciones | `/my-products` | Gestión de anuncios propios, edición, venta y eliminación. |
| Mapa | `/products/:productId/map` | Mapa OSM del punto de encuentro con atribución. |
| Perfil | `/profile` | Edición del perfil universitario y acceso a publicaciones. |
| Inicio de sesión | `/login` | Autenticación con enlaces a registro y recuperación. |
| Registro | `/register` | Creación de cuenta. |
| Recuperación | `/reset-password` | Recuperación y cambio de contraseña. |

`AppRoute` asigna nombres estables. El router protege perfil, publicaciones propias, alta y edición mediante la sesión; con Supabase configurado también protege las consultas indicadas por el contrato. La recuperación de contraseña tiene una ruta específica. [Contratos de integración](06_contrato_integracion.md)

`CatalogViewModel` conserva la búsqueda, la categoría y la condición durante la navegación. Los providers solicitan los datos al repositorio de demostración, que usa `CatalogQuery`, `Product`, `Category` y `PickupLocation`. Los IDs, precios y ubicaciones son ejemplos identificados en pantalla. Las ilustraciones de las tarjetas representan categorías.

## Mapa y puntos de encuentro · Tarea 2

Desde Inicio, **Mapa de productos** abre `/map`. Con una cuenta activa, el mapa consulta las publicaciones disponibles en páginas de 50. Seleccionar un marcador muestra título, precio, lugar y acceso al detalle. Las publicaciones con las mismas coordenadas comparten un marcador y mantienen fichas independientes. El detalle conserva la ruta `/products/:productId/map` para mostrar su punto. Los ejemplos del catálogo inicial llevan un aviso de demostración.

En **Publicar o Editar → Elegir en el mapa**, desplaza el mapa hasta un lugar público, tócalo o selecciona el centro y escribe un nombre de 2 a 120 caracteres. Confirmar actualiza el nombre y las coordenadas del formulario PublicationEditor y cancelar conserva el valor anterior. El selector inicial sitúa la cámara en Cochabamba y espera una selección explícita. Una edición abre las coordenadas existentes. La selección manual funciona sin permisos de ubicación. [Contrato del selector](06_contrato_integracion.md)
