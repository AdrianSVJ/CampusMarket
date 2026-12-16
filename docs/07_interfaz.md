# Interfaz y navegación

Material 3 conserva la identidad índigo y verde, superficies claras, `ColorScheme`, `AppSpace` y `AppLayout`. El contenido está en español. Los datos ficticios están limitados a las pruebas.

## Bienvenida pública · 16 de diciembre de 2026

La página inicial distingue entre visitante y sesión activa. Los visitantes ven una portada fotográfica, motivos para unirse, tres categorías editoriales interactivas, los pasos para comprar o publicar y accesos al registro e inicio de sesión. Las categorías explican usos de la plataforma; no son publicaciones ni afirman disponibilidad. Con sesión se conserva la vista de productos recientes.

La dirección visual toma como referencia [Unseen Projects](https://unseen.co/projects/) y las secciones de presentación de `Landing.tsx` y `CredentialShowcase.tsx` del RAR proporcionado. Se adapta a la identidad índigo/verde y a la compraventa universitaria. No se incorporaron código, dependencias, datos ni credenciales del archivo de referencia.

`WelcomeReveal` presenta cada sección una vez al entrar en pantalla; `WelcomeTilt` añade una inclinación leve de la fotografía con el puntero. Las categorías cambian con un fundido. El fondo público tiene un degradado lavanda y verde, luces suaves, líneas onduladas y partículas con un ciclo de 24 segundos. El botón «Pausar fondo» permite detenerlo y reanudarlo. `WelcomeBackdrop` repinta solo su lienzo, separado del contenido mediante `RepaintBoundary`. Se respetan `disableAnimations`, `accessibleNavigation` y `TickerMode`; con movimiento reducido el fondo conserva su color y queda estático. No hay audio automático ni desplazamiento intervenido. Las categorías siguen disponibles con tacto y teclado. Los formularios de cuenta usan una tarjeta visual coherente con la bienvenida.

No se consultan productos desde la bienvenida pública ni se modifican contratos, RLS o permisos. Los enlaces al catálogo siguen requiriendo sesión.

## Responsive

Por debajo de 960 dp se usa navegación inferior y filtros en un modal desplazable que considera el teclado. En escritorio los filtros son laterales y el contenido mantiene ancho máximo. La cuadrícula ajusta entre una y cuatro columnas. Se verificaron automáticamente 360, 390, 768, 1024, 1440 y 1920 px sin desbordamientos en catálogo; la navegación compacta también se prueba a 320 px.

## Rutas y comportamiento

| Pantalla | Ruta | Comportamiento |
| --- | --- | --- |
| Inicio | `/` | Presentación y productos recientes para la sesión activa. |
| Catálogo | `/catalog` | Consulta real, búsqueda con debounce, filtros, orden y páginas de 20. |
| Detalle | `/products/:productId` | Galería, precio, categoría, condición, estado, vendedor público, mapa y contacto. |
| Favoritos | `/favorites` | Instantáneas Drift por cuenta, quitar y actualizar disponibilidad. |
| Publicar | `/products/new` | Fotos, datos y punto público; evita envíos simultáneos. |
| Editar | `/products/:productId/edit` | Comprueba propietario y conserva la ubicación al cancelar. |
| Mis publicaciones | `/my-products` | Editar, publicar, vender, desactivar y confirmar eliminación. |
| Mapa general | `/map` | Páginas de 50, marcadores agrupados, foto y acceso a detalle. |
| Mapa individual | `/products/:productId/map` | Coordenadas de la publicación disponible. |
| Perfil | `/profile` | Nombre, universidad, correo y cierre de sesión. |
| Cuenta | `/login`, `/register`, `/reset-password` | Acceso, registro, confirmación y recuperación. |

Todas las rutas de datos requieren sesión. El router espera su resolución antes de mostrar contenido protegido; la propiedad de una edición se valida de nuevo en repositorio y backend. La navegación Web conserva la estrategia hash de Flutter (`/#/catalog`).

Los estados de carga, errores, reintentos y ausencia de resultados están presentes. La disponibilidad remota puede cambiar entre consultas: **Actualizar** comprueba el catálogo o detalle; el refresco de favoritos retira lo que dejó de estar disponible sin borrar instantáneas por un fallo de red.

## Mapas y contacto

El selector y el mapa general buscan lugares y direcciones mediante Photon. Las búsquedas se envían después de una pausa al escribir tres caracteres y priorizan el centro visible del mapa. En el selector, elegir un resultado coloca el marcador y propone un nombre editable. En el mapa general, la búsqueda centra la vista y conserva los marcadores de las publicaciones de la página. [API de Photon](https://github.com/komoot/photon/blob/master/docs/api-v1.md)

El selector también permite tocar el mapa o seleccionar su centro. Confirmar devuelve un `PickupLocation` y cancelar conserva el punto anterior. La atribución de OpenStreetMap está visible y enlazada. Si falla la carga de teselas, se puede recargar el mapa.

WhatsApp utiliza solo el teléfono autorizado y permite copiar número o mensaje si no se puede abrir. Ningún mensaje se envía automáticamente. Al cerrar sesión los favoritos de esa cuenta dejan de mostrarse.
