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

Usa la URL HTTPS del proyecto y su clave `sb_publishable_…`. En una base nueva, aplica las dos [migraciones](../supabase/migrations/) en orden de fecha. Para confirmar cuentas y recuperar contraseñas, habilita el proveedor de correo y autoriza las URL de retorno de las plataformas que uses: `http://localhost:7357/`, `com.campusmarket.campusmarket://auth-callback` y la URL base HTTPS de tu despliegue Web. Abre el enlace desde el navegador o la instalación que inició la solicitud. El siguiente comando verifica el rechazo de credenciales inválidas y de lecturas anónimas con la configuración del proyecto.

```bat
flutter test test/supabase_repository_test.dart --dart-define-from-file=config/defines.local.json
```

## Android y Web

Inicia el emulador desde Android Studio o conecta un dispositivo. Reemplaza `ID_ANDROID` por el identificador que muestra Flutter.

```powershell
flutter devices
flutter run -d ID_ANDROID
flutter run -d edge
# Alternativa si está instalado Chrome
flutter run -d chrome
```

## Compilar

```powershell
flutter build web
flutter build apk --debug
```

La salida Web queda en `build/web/`. El APK de depuración se genera en `build/app/outputs/flutter-apk/app-debug.apk`.

## Drift en el despliegue Web

Publica el contenido completo de `build/web/` por HTTPS. El worker y SQLite se sirven desde el mismo directorio que `index.html`. Si alojas la aplicación en una subcarpeta, indica esa ruta al compilar, por ejemplo `flutter build web --base-href /campusmarket/`. En el servidor, las solicitudes de ambos archivos deben devolver el recurso con estado 200 antes de aplicar la redirección de rutas a `index.html`.

| Recurso incluido | Tipo de contenido |
| --- | --- |
| `drift_worker.js` | `text/javascript` o `application/javascript` |
| `sqlite3.wasm` | `application/wasm` |

Los dos archivos de `web/` corresponden a Drift 2.35.4, con `drift_flutter` 0.3.1 y `sqlite3` 3.9.2 en el archivo de bloqueo. Al actualizar Drift, sustituye ambos por los de la misma versión y despliega la aplicación y sus recursos juntos. Tras cambiar el esquema o las consultas, ejecuta `dart run build_runner build` y conserva el Dart generado. Los cambios de esquema posteriores a la versión 1 requieren una migración que preserve las filas existentes. [Recursos oficiales de Drift](https://github.com/simolus3/drift/releases/tag/drift-2.35.4)

Drift selecciona OPFS o IndexedDB según el navegador. Si solo dispone de memoria temporal, la operación devuelve un error de almacenamiento. Para habilitar modos con memoria compartida, el servidor puede enviar `Cross-Origin-Opener-Policy: same-origin` y `Cross-Origin-Embedder-Policy: require-corp` o `credentialless`. Comprueba el inicio de sesión y las imágenes y mapas externos si activas esos encabezados. En navegadores que solo ofrecen IndexedDB sin coordinación entre pestañas, usa una sola pestaña. [Guía Web de Drift](https://drift.simonbinder.eu/platforms/web/)

Para comprobar la persistencia, usa el mismo origen, puerto y perfil al recargar. La prueba de reinicio del proyecto también se puede ejecutar antes de integrar la pantalla. [Pruebas de favoritos](pruebas.md#favoritos-locales)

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
