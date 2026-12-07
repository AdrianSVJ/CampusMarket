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

## Casos funcionales previstos

| Caso | Pasos | Resultado esperado | Estado |
| --- | --- | --- | --- |
| Sesión y propiedad | Iniciar sesión con dos cuentas e intentar editar una publicación ajena. | El propietario puede editar. La operación se deniega a la otra cuenta. | Pendiente |
| Publicación, foto y ubicación | Crear un producto con una foto y un punto de encuentro. Abrir el detalle desde otra cuenta. | El detalle carga la foto guardada y muestra el marcador con atribución. | Pendiente |
| Persistencia de favoritos | Guardar un producto, reabrir la app con la misma cuenta y después cambiar de cuenta. | El favorito sigue disponible para la primera cuenta y queda separado de la segunda. | Pendiente |

Para la entrega registra los pasos, la plataforma y los resultados observados. [Requisitos y evidencias](09_requisitos_docente.md)
