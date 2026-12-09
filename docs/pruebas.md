# Pruebas del proyecto

```bat
flutter analyze
flutter test
```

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

## Casos funcionales previstos

| Caso | Pasos | Resultado esperado | Estado |
| --- | --- | --- | --- |
| Sesión y propiedad | Iniciar sesión con dos cuentas e intentar editar una publicación ajena. | El propietario puede editar. La operación se deniega a la otra cuenta. | Pendiente |
| Publicación, foto y ubicación | Crear un producto con una foto y un punto de encuentro. Abrir el detalle desde otra cuenta. | El detalle carga la foto guardada y muestra el marcador con atribución. | Pendiente |
| Persistencia de favoritos | Guardar un producto, reabrir la app con la misma cuenta y después cambiar de cuenta. | El favorito sigue disponible para la primera cuenta y queda separado de la segunda. | Pendiente |

Para la entrega registra los pasos, la plataforma y los resultados observados. [Requisitos y evidencias](09_requisitos_docente.md)
