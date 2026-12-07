# Instalación y ejecución

## Requisitos

- Flutter 3.50.0 o una versión compatible y Dart 3.14.x o posterior dentro de la serie 3. Usa el Dart incluido con Flutter.
- Para Android, Android Studio con Android SDK, herramientas de plataforma y un emulador o dispositivo con depuración USB.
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
copy config\defines.example.json config\defines.local.json
notepad config\defines.local.json
flutter run -d edge --dart-define-from-file=config/defines.local.json
```

Usa la URL HTTPS del proyecto y su clave `sb_publishable_…`. En una base nueva, aplica las dos [migraciones](../supabase/migrations/) en orden de fecha. Para comprobar la conexión con la Data API y el rechazo de lecturas anónimas, ejecuta la prueba con la configuración de ese proyecto. Las pantallas del catálogo siguen mostrando la demostración durante esta etapa.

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

## Solución de problemas

| Problema | Acción |
| --- | --- |
| Flutter no aparece en la terminal | Agrega `flutter/bin` al PATH de tu entorno y abre una terminal nueva. |
| Flutter no detecta un dispositivo Android | Inicia un emulador o activa depuración USB y acepta la autorización del equipo en el teléfono. Repite `flutter devices`. |
| Gradle solicita el NDK `28.2.13676358` | Selecciona esa versión en **SDK Manager → SDK Tools → Show Package Details → NDK (Side by side)**. [Guía de Android](https://developer.android.com/studio/projects/install-ndk) |
| Flutter no detecta Chrome | Comprueba la instalación. Si está en otra ruta, define `$env:CHROME_EXECUTABLE` con la ruta real a `chrome.exe` en la sesión de PowerShell. También puedes ejecutar en Edge. |

Consulta las [pruebas del proyecto](pruebas.md) para verificar la instalación.
