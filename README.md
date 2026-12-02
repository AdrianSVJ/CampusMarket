# CampusMarket

Compraventa universitaria de productos nuevos y usados. Una misma cuenta podrá publicar con foto y punto de encuentro, explorar el catálogo, guardar favoritos y contactar al vendedor por WhatsApp.

## Equipo

- Integrante 1 — [Nombre y apellido].
- Integrante 2 — [Nombre y apellido].
- GitHub — [Enlace real pendiente].
- Trello — [Enlace real pendiente].

## Ejecutar la Tarea 1

El proyecto `campus_market` usa Flutter 3.50.0, Dart 3.14.0, Material 3, Riverpod y GoRouter. Supabase Flutter, Drift, Cloudinary mediante HTTP, `flutter_map`, `latlong2`, `image_picker` y `url_launcher` conforman la base del MVP. La pantalla inicial y las rutas de Catálogo, Favoritos y Perfil funcionan como navegación preliminar sin credenciales.

```powershell
flutter doctor -v
flutter pub get
flutter run -d edge
# En Chrome, si está instalado
flutter run -d chrome
# En Android, tras conectar un dispositivo o iniciar un emulador
flutter devices
flutter run -d ID_ANDROID
```

Si Flutter Doctor no encuentra Chrome, comprueba su instalación y define `$env:CHROME_EXECUTABLE` con la ruta real a `chrome.exe` en la sesión de PowerShell. Si está ausente, usa Edge o instala Chrome con autorización. Para Android, inicia un emulador desde Android Studio o conecta un teléfono con depuración USB.

Si Gradle indica que falta el NDK `28.2.13676358`, selecciona esa versión en **Tools → SDK Manager → SDK Tools → Show Package Details → NDK (Side by side)** en Android Studio. Después repite `flutter build apk --debug` y ejecuta la app en el emulador. [Instalación del NDK](https://developer.android.com/studio/projects/install-ndk)

La configuración de ejemplo está en `config/defines.example.json`. Cuando se integre Supabase, cópiala a `config/defines.local.json`, coloca la URL y la clave publicable del proyecto y pasa `--dart-define-from-file=config/defines.local.json` a Flutter. La compilación Web expone esos valores al navegador. Conserva las credenciales de servicio y `CLOUDINARY_API_SECRET` en el backend.

```powershell
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

## Verificación de la Tarea 1

| Comprobación | Resultado del 2 de diciembre de 2026 |
| --- | --- |
| `flutter pub get`, `flutter analyze`, `flutter test` | Dependencias resueltas, análisis sin incidencias y una prueba de navegación aprobada. |
| `flutter build web` y apertura en Edge | Compilación generada en `build/web`. Pantalla inicial verificada en Edge con idioma `es-BO`. |
| Chrome y prueba adicional con el lanzador Chromium | Flutter Doctor no encontró Chrome. La prueba adicional usando Edge como binario del lanzador agotó su tiempo en el iframe del runner. |
| Android | Flutter Doctor reconoció el SDK y el emulador Pixel 10 arrancó. La compilación del APK se detuvo por falta del NDK indicado arriba. |

## Documentación

1. [Planificación](docs/01_planificacion.md)
2. [MVP y criterios de aceptación](docs/02_mvp.md)
3. [Roles y propiedad de archivos](docs/03_roles.md)
4. [Arquitectura y dependencias](docs/04_arquitectura.md)
5. [Bases de datos, Drift Web, RLS y Cloudinary](docs/05_base_datos.md)
6. [Contratos de integración y rutas](docs/06_contrato_integracion.md)
7. [Git, GitHub e incorporación del Integrante 2](docs/07_flujo_git.md)
8. [Trello, tarjetas y calendario](docs/08_plan_trello.md)
9. [Matriz docente y evidencias para Teams](docs/09_requisitos_docente.md)

## Primer paso del Integrante 2

Después de aceptar la invitación a GitHub, clona el repositorio, ejecuta la base y revisa los contratos de catálogo, productos, favoritos y ubicación. Usa repositorios de prueba con Riverpod para construir el catálogo. Continúa el tema y las rutas iniciales y acuerda con el Integrante 1 el retorno de `PickupLocation` antes de conectar el selector al formulario.
