# Pruebas del proyecto

```powershell
flutter analyze
flutter test
```

## Evidencia de la Tarea 1

El 2 de diciembre de 2026 se resolvieron las dependencias, el análisis terminó sin incidencias y la prueba de widgets pasó. Esta prueba comprueba la navegación de Inicio a Catálogo, Favoritos y Perfil y el regreso desde cada pantalla. La compilación Web se generó con `flutter build web` y la pantalla inicial se verificó en Edge con la configuración regional `es-BO`. La ejecución de la aplicación en Android y la comprobación en Chrome quedaron pendientes. [Prueba automatizada](../test/widget_test.dart)

## Casos funcionales previstos

| Caso | Pasos | Resultado esperado | Estado |
| --- | --- | --- | --- |
| Sesión y propiedad | Iniciar sesión con dos cuentas e intentar editar una publicación ajena. | El propietario puede editar. La operación se deniega a la otra cuenta. | Pendiente |
| Publicación, foto y ubicación | Crear un producto con una foto y un punto de encuentro. Abrir el detalle desde otra cuenta. | El detalle carga la foto guardada y muestra el marcador con atribución. | Pendiente |
| Persistencia de favoritos | Guardar un producto, reabrir la app con la misma cuenta y después cambiar de cuenta. | El favorito sigue disponible para la primera cuenta y queda separado de la segunda. | Pendiente |

Para la entrega registra los pasos, la plataforma y los resultados observados. [Requisitos y evidencias](09_requisitos_docente.md)
