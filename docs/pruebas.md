# Pruebas del proyecto

## Interfaz y búsqueda de lugares · 16 de diciembre de 2026

- La suite completa de Flutter pasó las 34 pruebas con la configuración local. El análisis estático terminó sin incidencias.
- Se compilaron la versión Web de producción y el APK Android de depuración. Ambos paquetes incluyen la imagen de portada. La verificación de Android de esta revisión cubrió la compilación y el contenido del APK.
- Las pruebas de widgets verificaron el catálogo de 360 a 1920 px y la navegación a 320 px. Con respuestas controladas se comprobó que el buscador descarta resultados tardíos, permite reintentar, centra la cámara y rellena el nombre y las coordenadas del punto elegido. En el mapa general se pudo buscar con una página vacía de publicaciones.
- En Edge, la portada de la compilación local cargó la imagen incluida en la app a 390 × 844 y 1200 × 800 px. Una consulta real a Photon desde ese origen por «Universidad del Valle Tiquipaya» devolvió HTTP 200 y «Universidad del Valle». Se verificó la ciudad de Tiquipaya, Bolivia, en la respuesta del servicio.

## Bienvenida y presentación · 16 de diciembre de 2026

### Ajuste posterior: fondo de color animado

Se sustituyó el fondo claro vacío de la bienvenida por un degradado lavanda/verde con luces, curvas y partículas que se mueven en un ciclo suave. El control «Pausar fondo» permanece accesible mientras se recorre la página. El lienzo decorativo no intercepta gestos ni añade contenido al lector de pantalla.

- `flutter analyze --no-pub`: sin incidencias.
- `flutter test --no-pub test/welcome_test.dart test/widget_test.dart`: 19 pruebas aprobadas. Se comprobó que pausar elimina los callbacks de animación, reanudar los activa y navegar al registro detiene el fondo. El modo de movimiento reducido conserva el fondo estático. Las pruebas de navegación usan movimiento reducido para poder esperar al reposo; una prueba específica ejercita el bucle activo.
- `flutter build web --release --no-pub --no-wasm-dry-run`: compilación correcta.
- Capturas actualizadas con el motor Flutter a 1440 × 1000 y 390 × 1000, revisadas visualmente. Esta comprobación no sustituye un ensayo interactivo en navegador o dispositivo.

Cambios limitados a presentación pública, tarjeta de formularios de cuenta y ajuste flexible de los botones de navegación. Se conserva la portada autenticada y la protección del catálogo. Sin cambios en backend ni nuevas dependencias.

| Verificación | Resultado observado |
| --- | --- |
| `dart format` sobre los archivos modificados | Formato aplicado. |
| `flutter analyze --no-pub` | Sin incidencias después de los ajustes. |
| `flutter test --no-pub test/welcome_test.dart test/widget_test.dart` | 18 pruebas aprobadas. Bienvenida y registro a 320, 390, 768, 1024 y 1440 px; también 320 px con texto al 200 %. Cambio de categoría, registro desde categoría y cierre, inicio de sesión y protección del catálogo comprobados. Regresión del catálogo hasta 1920 px aprobada. |
| Movimiento reducido | Todas las entradas visibles con opacidad 1 y sin animación activa; ningún callback transitorio pendiente al terminar. |
| Consultas públicas | La prueba sustituye el proveedor de productos recientes por uno que falla si se solicita. La bienvenida se renderiza y navega sin consultarlo. |
| `flutter build web --release --no-pub --no-wasm-dry-run` | Compilación final correcta en `build/web`. Ensayo Web sin configuración remota; no acredita registro real ni acceso a Supabase. |
| Revisión visual | Capturas del motor Flutter con fuentes locales. El navegador integrado no pudo conectar al servidor local y el control de Edge encontró sus ventanas minimizadas; no se acredita una prueba interactiva nueva de navegador. |

Durante la primera ejecución se detectaron un desbordamiento en la navegación de Registro a 1024 px y un conflicto de `AnimatedSize` con duración cero. Se corrigieron con botones flexibles y un fundido de contenido que respeta movimiento reducido; la repetición completa de las dos suites pasó. No se ejecutó una nueva compilación ni prueba en dispositivo Android.

## Regresión del 14 de diciembre de 2026

En CMD desde la raíz, con Flutter 3.50.0, Dart 3.14.0, Node 24 y la [configuración pública](instalacion.md). Para aislar SQL, instalar PGlite en una carpeta local ignorada solo si no se dispone de ella.

```bat
flutter pub get
flutter analyze
flutter test --reporter expanded --dart-define-from-file=config/defines.local.json
if not exist .local\pg-check\node_modules\@electric-sql\pglite npm install --prefix .local\pg-check @electric-sql/pglite@0.6.1
node scripts/check_sql.mjs .local\pg-check
node --experimental-transform-types scripts/test_edge.mjs
flutter build web --release --dart-define-from-file=config/defines.local.json
flutter build apk --release --dart-define-from-file=config/defines.local.json
```

| Prueba | Entrada y resultado esperado | Observación |
| --- | --- | --- |
| Supabase alojado | Consultar categorías sin sesión debe denegar acceso. | PostgreSQL respondió 42501. También se rechazaron credenciales de una cuenta inexistente. |
| Filtro de precios | En 360 px introducir 85 y 60, luego 85 y 85,00. Se espera error y después un resultado. | Se mostró la validación del máximo y luego Mochila urbana. Prueba de widget con datos controlados. |
| Android | Instalar APK release en Pixel 10 x86_64, arrancar en frío y abrir Explorar catálogo sin sesión. Debe pedir acceso. | Instalación correcta, inicio visible y formulario de acceso sin anuncios. Firma de depuración, limitada a ensayos. |
| Flutter | Analizar y ejecutar con configuración pública. | Sin incidencias, 32 pruebas aprobadas. Las dos comprobaciones negativas anteriores usan Supabase alojado. El resto usa componentes locales, SQLite o dobles. |
| Favoritos | Actualizar 41 instantáneas, cambiar de cuenta o quitar un elemento durante la espera. | Lotes de 40 y 1, sin recrear filas retiradas ni mezclar usuarios. Ante una lectura fallida se conservan los datos del lote. |
| PostgreSQL local | Aplicar cuatro migraciones en orden en una instancia desechable y ejecutar permisos y medios. | PGlite 0.6.1, ocho categorías y dos suites aprobadas, incluida categoría archivada. Roles y auth.uid simulados. |
| Función de medios | Validar identidad, firma, tamaño, formato, URL devuelta y limpieza. | 9/9 en Deno 2.9.9 y los mismos 9/9 en Node, con HTTP simulado. Servidor Deno local con OPTIONS 200, GET 405 y POST sin sesión 401. El endpoint alojado devolvió NOT_FOUND (404). |
| Flutter Web | Compilar y consultar por HTTP local index, sqlite3.wasm y drift_worker.js. | HTTP 200 y tipos text/html, application/wasm y application/javascript. Hashes SHA-256 de los dos recursos iguales a web/. Verificado vercel.json en el paquete. |
| Navegador | Repetir widget_test y map_test en Edge mediante el ejecutor Web de Flutter. | El proceso de Edge terminó antes de iniciar la conexión con el ejecutor. También falló con los recursos del SDK local. No se acreditan nuevas pruebas de navegador. |

Las pruebas SQL locales se ejecutan únicamente en una base desechable. Las pruebas Edge de Node emplean un adaptador de Deno.test. No sustituyen el despliegue, las políticas alojadas ni una carga real. Para repetir el ensayo de navegador con Chrome instalado usar `flutter test --platform chrome test/widget_test.dart test/map_test.dart`.

## Comprobar la carga de fotografías

La [guía de product-media](../supabase/functions/README.md) describe la prueba remota. En PGlite se verificaron las ocho comprobaciones de esquema y el filtro de evidencia de fotos con datos controlados. El filtro devolvió una fila para una foto asociada y publicada, y ninguna para una reserva incompleta o con propietario distinto. La comprobación de bytes se probó con una respuesta simulada y se rechazó una URL ajena. La carga real y la lectura desde el CDN de Cloudinary siguen pendientes.

## Recorrido pendiente con dos cuentas

Usar solo productos, fotos, número y cuentas de prueba autorizados. Registrar por plataforma la fecha, el commit, el resultado y capturas sin datos personales. Repetir invirtiendo Android y Web. Antes de empezar, configurar [backend, dominios y medios](instalacion.md).

1. Registrar y confirmar la cuenta vendedora. Comprobar perfil incompleto, completar nombre y universidad, editar y reabrir. Verificar cierre, expiración y recuperación por correo en el mismo cliente. Un enlace vencido debe permitir solicitar otro.
2. Probar precio nulo, teléfono inválido, falta de consentimiento, ubicación sin nombre y foto inválida o mayor de 5 MiB. Los errores deben evitar envío. Crear un artículo de prueba con una imagen admitida y un punto público. Comprobar un único anuncio aun ante doble pulsación.
3. La segunda cuenta debe encontrar el artículo por búsqueda y filtros, abrir fotos, mapa y detalle. Comprobar acceso directo por URL y recarga, también después de cerrar sesión. Probar edición ajena del producto de ensayo y verificar que el servidor la rechace y el producto quede intacto.
4. Guardar en favoritos. Reabrir Android en frío y recargar Web manteniendo origen y perfil. Verificar persistencia, separación tras cambiar de cuenta y recuperación ante un corte de red. Abrir WhatsApp y comprobar el mensaje sin enviarlo. Si no abre, probar la opción de copiar.
5. Editar precio y ubicación como vendedor, sustituir y retirar fotos y revisar la cola de limpieza. Actualizar como comprador y comprobar precio y marcador. Desactivar y reactivar. Marcar vendido, actualizar catálogo y favoritos. El artículo debe desaparecer y el ID anterior debe tener un estado de indisponibilidad.
6. En un producto desechable con permiso explícito comprobar eliminación, fallo de red y reintento. Revisar CORS y recursos en HTTPS, retorno de Auth y ausencia de secretos en el paquete. Guardar evidencia de cada resultado sin tokens.

## Evidencia de la Tarea 1

El 2 de diciembre de 2026 se resolvieron las dependencias, el análisis terminó sin incidencias y pasó la prueba inicial de navegación entre Inicio, Catálogo, Favoritos y Perfil. Se generó la compilación Web y se verificó la pantalla inicial en Edge con `es-BO`.

### Interfaz inicial · 6 de diciembre de 2026

| Verificación | Resultado observado |
| --- | --- |
| `flutter pub get` | Dependencias resueltas con el archivo de bloqueo existente. |
| `dart format` | Se formatearon los 16 archivos Dart de la entrega. |
| `flutter analyze` | Sin incidencias. |
| `flutter test` | Pasaron las tres pruebas de widgets. Cubren navegación, búsqueda y filtros combinados, estado vacío, detalle, mapa preliminar y un enlace a un producto ausente. Verifican el diseño a 320, 390, 768 y 1280 dp sin excepciones de layout. |
| `flutter build web` | Compilación generada en `build/web`. |
| Edge local, modo sin ventana | A 390 × 844 se comprobó el recorrido de Inicio al catálogo y el modal de filtros. A 1280 × 900 se aplicó el filtro lateral de condición y se abrió el detalle y el mapa preliminar con su URL. Las capturas del catálogo en ambos tamaños se revisaron sin desbordamientos visibles. |

La ejecución en un dispositivo Android queda pendiente. [Pruebas de widgets](../test/widget_test.dart)

## Favoritos locales

La suite usa SQLite real con cuentas y publicaciones de prueba. Cubre inserción y emisión de cambios, actualización concurrente sin duplicados, fecha del primer guardado, orden, eliminación repetida, separación por cuenta y reapertura de un archivo. El ViewModel se prueba con un lector de sesión controlado que cambia de cuenta y cierra sesión. [Repositorio](../test/favorites_repository_test.dart) · [ViewModel](../test/favorites_view_model_test.dart)

El punto de entrada de prueba usa la misma conexión de producción que abrirá la interfaz. En un emulador de prueba o perfil de navegador normal, ejecútalo y espera el mensaje de guardado. En Web, recarga la página en la misma pestaña. En Android, cierra la aplicación por completo y vuelve a abrirla desde su icono. La segunda ejecución comprueba el producto, título, precio y fecha, y elimina la fila de prueba. [Prueba de reinicio](../test/platform/favorites_restart_probe.dart)

```bat
flutter run -d edge --web-port 7357 -t test/platform/favorites_restart_probe.dart
flutter run -d ID_ANDROID -t test/platform/favorites_restart_probe.dart
```

El 7 de diciembre de 2026, en Edge 158, el worker y el módulo WebAssembly cargaron desde el mismo origen local. Sin encabezados de aislamiento se observó `campus_market_favorites` en IndexedDB. Con COOP `same-origin` y COEP `require-corp` se observó `drift_db` en OPFS. En ambos casos, la segunda ejecución recuperó la fila después de recargar sin caché. Se utilizó una publicación de prueba y acceso directo al repositorio local.

En el emulador Android Pixel 10 x86_64 se instaló el APK de prueba y se guardó el favorito. Después de detener el proceso con `am force-stop`, el archivo privado `app_flutter/campus_market_favorites.sqlite` ocupaba 12 288 bytes. Al abrir la aplicación de nuevo, otro proceso recuperó la misma instantánea y la eliminó.

Se formatearon los siete archivos Dart del bloque. `flutter analyze` terminó sin incidencias y `flutter test` registró diez pruebas aprobadas y una de Supabase omitida por falta de configuración local. `flutter build web` generó la aplicación con los mismos SHA-256 del worker y el módulo SQLite que la release de Drift.

## Mapas y selector · 9 y 10 de diciembre de 2026

| Comprobación | Resultado observado |
| --- | --- |
| Selector | Se rechazó confirmar sin punto y sin nombre. Se cambió el zoom, se tocó el mapa y se verificó que la latitud y longitud devueltas coincidieran con el marcador. Al reabrir apareció el punto guardado y cancelar devolvió nulo. Se comprobaron los límites WGS84 y el rechazo de valores no finitos. |
| Mapa de productos | Con un repositorio de prueba se verificaron error, reintento y estado vacío. Dos publicaciones de prueba en las mismas coordenadas compartieron marcador. Al elegir la segunda ficha se abrió el detalle correspondiente a su ID. |
| Android y Web | En el emulador Pixel 10 x86_64 y en Edge se observó el mapa de la publicación de demostración con calles de Cochabamba, marcador y atribución a OpenStreetMap. En Edge se registraron respuestas HTTP 200 de tipo PNG desde el servidor de teselas. |
| Selector en Edge | Las tres pruebas de mapas pasaron tanto con JavaScript como con WebAssembly al servir los recursos del motor desde el SDK local. Los gestos automatizados usaron teselas locales de prueba. |
| Verificaciones técnicas | Formato aplicado, análisis sin incidencias, 14 pruebas aprobadas, compilación Web y APK de depuración x86_64 correctos. Dos pruebas remotas de Supabase se omitieron por falta de configuración local. |

El recorrido con una cuenta autenticada y una publicación **real** en el mapa queda pendiente de un entorno Supabase configurado con datos. El selector ya se puede usar en Publicar. La escritura del punto en una publicación depende del formulario de alta o edición. [Pruebas del bloque](../test/map_test.dart)
