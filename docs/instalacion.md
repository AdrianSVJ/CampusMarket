# Instalación y ejecución

## Requisitos

- Flutter 3.50.0 o una versión compatible y Dart 3.14.x o posterior dentro de la serie 3. Usa el Dart incluido con Flutter.
- Para Android, Android Studio con Android SDK, herramientas de plataforma y un emulador o dispositivo con depuración USB.
- La compilación Android de este bloque usa Android NDK `28.2.13676358` y CMake `3.22.1`. Ambos se encuentran en **SDK Manager → SDK Tools**. Si faltan y sus licencias están aceptadas, Gradle puede descargarlos al compilar.
- Para Web, Chrome o Microsoft Edge.

```powershell
git clone https://github.com/AdrianSVJ/CampusMarket.git
cd CampusMarket
flutter doctor -v
flutter pub get
```

## Configuración pública

Las pantallas iniciales arrancan sin cuenta de Supabase. Para un entorno que use Supabase, copia `config/defines.example.json` a `config/defines.local.json` y completa solo `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY`. Añade `--dart-define-from-file=config/defines.local.json` al comando de ejecución o compilación. Las variables de Flutter Web son visibles desde el navegador.

```bat
if not exist config\defines.local.json copy config\defines.example.json config\defines.local.json
notepad config\defines.local.json
flutter run -d edge --web-port=7357 --dart-define-from-file=config/defines.local.json
```

Usa la URL HTTPS del proyecto y su clave `sb_publishable_…`. En una base nueva, aplica las [migraciones](../supabase/migrations/) en orden de fecha. Para confirmar cuentas y recuperar contraseñas, habilita el proveedor de correo y autoriza las URL de retorno de las plataformas que uses: `http://localhost:7357/`, `com.campusmarket.campusmarket://auth-callback` y la URL base HTTPS de tu despliegue Web. Abre el enlace desde el navegador o la instalación que inició la solicitud. El siguiente comando verifica el rechazo de credenciales inválidas y de lecturas anónimas con la configuración del proyecto.

```bat
flutter test test/supabase_repository_test.dart --dart-define-from-file=config/defines.local.json
```

## Android y Web

Inicia el emulador desde Android Studio o conecta un dispositivo. Reemplaza `ID_ANDROID` por el identificador que muestra Flutter.

```powershell
flutter devices
flutter run -d ID_ANDROID --dart-define-from-file=config/defines.local.json
flutter run -d edge --web-port=7357 --dart-define-from-file=config/defines.local.json
```

## Backend del proyecto existente

Para resolver un error 404 en la función y acreditar una carga real, sigue la [guía de product-media](../supabase/functions/README.md). Incluye la opción de despliegue por panel, dos consultas de solo lectura y los controles de CORS y de integridad de la foto.

Solo el administrador autorizado ejecuta cambios remotos. Comparar la referencia del panel con el host configurado y hacer copia de seguridad. En CMD con Node y npm disponibles, revisar primero el estado.

```bat
set /p PROJECT_REF=Referencia del proyecto Supabase existente:
npx supabase login
npx supabase link --project-ref %PROJECT_REF%
npx supabase migration list --linked
npx supabase db push --dry-run
```

Contrastar las cuatro versiones locales con el historial del panel y el esquema efectivo. Si se usó SQL Editor, puede faltar historial aunque existan objetos. Consultar en el editor antes de ejecutar migraciones.

```sql
select version from supabase_migrations.schema_migrations order by version;
select tablename, rowsecurity from pg_tables where schemaname = 'public';
select proname, pg_get_function_identity_arguments(oid)
from pg_proc where pronamespace = 'public'::regnamespace order by proname;
```

Si falta la tabla de historial o hay diferencias, detener la aplicación de cambios y comparar definiciones, permisos y políticas con el SQL versionado. No volver a crear tablas existentes. Con el historial conciliado y únicamente migraciones pendientes aprobadas, aplicar `npx supabase db push`. Revisar en especial las versiones de medios del 10/12 y de categoría del 14/12. Comprobar que existen ocho categorías en una base nueva.

En [product-media](../supabase/functions/product-media/handler.ts), el servidor valida el token de usuario con Supabase y la propiedad antes de operar con privilegios. La limpieza usa su propio token. Por ello se delega la validación en el manejador al desplegar esta función. Configurar en el panel de secretos o, en una máquina privada, preparar `.local/product-media.env` ignorado por Git. Incluir una línea por variable con formato NOMBRE=valor. Usar CLOUDINARY_CLOUD_NAME, CLOUDINARY_API_KEY, CLOUDINARY_API_SECRET y PRODUCT_MEDIA_CLEANUP_TOKEN. El último es un valor aleatorio largo e independiente, solo de servidor. Verificar que la plataforma inyecta URL y claves de Supabase para ambos roles. No incluir estas credenciales en Flutter.

```bat
npx supabase secrets set --env-file .local/product-media.env --project-ref %PROJECT_REF%
npx supabase functions deploy product-media --use-api --no-verify-jwt --project-ref %PROJECT_REF%
curl.exe -i -X OPTIONS https://%PROJECT_REF%.supabase.co/functions/v1/product-media
```

Esperar respuesta 2xx con cabeceras CORS. Verificar desde la aplicación que un vendedor puede subir una foto y que las operaciones sin sesión o de otro titular se rechazan. El preflight por sí solo no comprueba Cloudinary.

### Limpieza de fotos

Con autorización, habilitar Cron, pg_net y Vault en el proyecto. Crear en Vault los secretos campus_project_url (URL sin barra final) y campus_media_cleanup_token (mismo valor que PRODUCT_MEDIA_CLEANUP_TOKEN). Verificar primero si ya hay un trabajo con el mismo nombre. Programar una sola vez en SQL Editor y controlar las respuestas en los registros de la función.

```sql
select cron.schedule('campus-product-photo-cleanup', '*/5 * * * *', $cron$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'campus_project_url')
           || '/functions/v1/product-media?action=cleanup',
    headers := jsonb_build_object(
      'Authorization', 'Bearer ' || (select decrypted_secret from vault.decrypted_secrets where name = 'campus_media_cleanup_token'),
      'Content-Type', 'application/json'
    ),
    body := '{}'::jsonb, timeout_milliseconds := 55000
  );
$cron$);
```

## Compilación y despliegue

Ejecutar desde la raíz con el código revisado de main. El script valida las dos variables públicas, compila Flutter Web en release y comprueba el paquete. Vercel recibe únicamente el directorio estático. Elegir el proyecto y el equipo correctos, sin comando de compilación adicional. Publicar en producción solo tras aprobar la vista previa.

```bat
flutter pub get
flutter analyze
flutter test --dart-define-from-file=config/defines.local.json
flutter build apk --release --dart-define-from-file=config/defines.local.json
adb devices
adb install -r build\app\outputs\flutter-apk\app-release.apk
powershell -NoProfile -File scripts\prepare_web.ps1
npx vercel login
npx vercel build/web
```

Conservar datos del dispositivo si hay conflicto de firma. Usar un emulador de prueba compatible. El APK release actual usa la firma de depuración del proyecto, apta para ensayo interno. Para distribución formal se necesita la firma privada del responsable fuera del repositorio.

Tras revisar la vista previa, ejecutar `npx vercel build/web --prod` con autorización. Añadir el origen real a las URL de retorno de Auth y ajustar Site URL al dominio definitivo. En cada entorno verificar acceso directo y recarga en /#/catalog, /#/favorites y /#/products/ID_REAL, recuperación de cuenta y recursos. Flutter usa rutas con fragmento. [Configuración de Vercel](../web/vercel.json) distingue archivos y navegación y evita forzar aislamiento de origen para conservar los recursos externos.

## Drift en el despliegue Web

Publica el contenido completo de `build/web/` por HTTPS. El worker y SQLite se sirven desde el mismo directorio que `index.html`. Si alojas la aplicación en una subcarpeta, indica esa ruta al compilar, por ejemplo `flutter build web --base-href /campusmarket/`. En el servidor, las solicitudes de ambos archivos deben devolver el recurso con estado 200 antes de aplicar la redirección de rutas a `index.html`.

| Recurso incluido | Tipo de contenido |
| --- | --- |
| `drift_worker.js` | `text/javascript` o `application/javascript` |
| `sqlite3.wasm` | `application/wasm` |

Los dos archivos de `web/` corresponden a Drift 2.35.4, con `drift_flutter` 0.3.1 y `sqlite3` 3.9.2 en el archivo de bloqueo. Al actualizar Drift, sustituye ambos por los de la misma versión y despliega la aplicación y sus recursos juntos. Tras cambiar el esquema o las consultas, ejecuta `dart run build_runner build` y conserva el Dart generado. Los cambios de esquema posteriores a la versión 1 requieren una migración que preserve las filas existentes. [Recursos oficiales de Drift](https://github.com/simolus3/drift/releases/tag/drift-2.35.4)

Drift selecciona OPFS o IndexedDB según el navegador. Si solo dispone de memoria temporal, la operación devuelve un error de almacenamiento. Para habilitar modos con memoria compartida, el servidor puede enviar `Cross-Origin-Opener-Policy: same-origin` y `Cross-Origin-Embedder-Policy: require-corp` o `credentialless`. Comprueba el inicio de sesión y las imágenes y mapas externos si activas esos encabezados. En navegadores que solo ofrecen IndexedDB sin coordinación entre pestañas, usa una sola pestaña. [Guía Web de Drift](https://drift.simonbinder.eu/platforms/web/)

Para comprobar la persistencia, usa el mismo origen, puerto y perfil al recargar. La prueba de reinicio del proyecto permite aislar el almacenamiento de la interfaz. [Pruebas de favoritos](pruebas.md#favoritos-locales)

## Solución de problemas

| Problema | Acción |
| --- | --- |
| Flutter no aparece en la terminal | Agrega `flutter/bin` al PATH de tu entorno y abre una terminal nueva. |
| Flutter no detecta un dispositivo Android | Inicia un emulador o activa depuración USB y acepta la autorización del equipo en el teléfono. Repite `flutter devices`. |
| Gradle solicita el NDK `28.2.13676358` | Selecciona esa versión en **SDK Manager → SDK Tools → Show Package Details → NDK (Side by side)**. [Guía de Android](https://developer.android.com/studio/projects/install-ndk) |
| Flutter no detecta Chrome | Comprueba la instalación. Si está en otra ruta, define `$env:CHROME_EXECUTABLE` con la ruta real a `chrome.exe` en la sesión de PowerShell. También puedes ejecutar en Edge. |

Consulta las [pruebas del proyecto](pruebas.md) para verificar la instalación.

## Mapas en Android y Web

Las teselas de OpenStreetMap requieren acceso a Internet por HTTPS. En Web permite las conexiones a `https://tile.openstreetmap.org` si el alojamiento usa una política CSP y conserva el encabezado `Referer` del navegador. Android identifica la aplicación como `com.campusmarket.campus_market`. El cliente conserva la caché de teselas del navegador o de flutter_map y carga la zona visible. La atribución enlaza a la licencia en el mapa. [Condiciones del servicio de teselas de OpenStreetMap](https://operations.osmfoundation.org/policies/tiles/)
