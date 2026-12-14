# CampusMarket

CampusMarket es una aplicación de compraventa universitaria para Android y Web. Busca facilitar la búsqueda de productos nuevos y usados y el acuerdo de un punto público de entrega entre estudiantes.

## Funcionalidades

- **Disponibles:** inicio y catálogo responsive con búsqueda, filtros y detalles con datos de demostración.
- Con Supabase configurado puedes registrarte, iniciar sesión, recuperar tu contraseña y editar tu perfil universitario.
- Con el servicio de imágenes configurado puedes publicar con hasta tres fotos, editar tus anuncios, marcarlos como vendidos y eliminarlos.
- El mapa muestra los puntos de encuentro y permite elegir o modificar la ubicación de entrega de tus publicaciones.
- En desarrollo quedan la pantalla de favoritos y el contacto por WhatsApp.

## Tecnologías

Flutter y Dart con MVVM, Material 3, Riverpod y GoRouter. El diseño del MVP integra Supabase Auth y PostgreSQL, SQLite con Drift, Cloudinary y OpenStreetMap con `flutter_map`.

## Integrantes

- Jonathan Adrian Sanchez Velasco ([AdrianSVJ](https://github.com/AdrianSVJ)).
- Ayelen Jadiye Cori Canaviri ([Jadiye132](https://github.com/Jadiye132)).

[Repositorio en GitHub](https://github.com/AdrianSVJ/CampusMarket) · Enlace a Trello pendiente · Enlace de la aplicación Web pendiente

## Ejecución

Desde la raíz del repositorio:

```bat
flutter pub get
flutter run -d edge
```

La [guía de instalación](docs/instalacion.md) explica cómo clonar el repositorio, ejecutar en Android o Chrome y generar las compilaciones.
