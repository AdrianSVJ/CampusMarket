# CampusMarket

## Reglas del proyecto

- Trabaja en la raíz existente. Mantén una sola aplicación Flutter, con nombre técnico `campus_market`, para Android y Web.
- Conserva el archivo `Proyecto_Final_Flutter.docx`. Revisa la etapa autorizada antes de implementar funciones.
- Usa nombres técnicos en inglés y textos de interfaz en español. Mantén Material 3, Riverpod y GoRouter.
- Organiza por funcionalidad. La View presenta datos y eventos, el ViewModel coordina estado y acciones, y el Repository define el acceso a datos. Introduce cada capa cuando tenga una responsabilidad concreta.
- Mantén los contratos Dart independientes de SDK externos. Usa Supabase Auth y PostgreSQL para la nube, Drift para favoritos locales, Cloudinary para imágenes y OpenStreetMap para puntos de encuentro.
- Conserva el código compartido compatible con Web. Evita `dart:io` y rutas de archivos del dispositivo en ese código.
- Protege operaciones con RLS y valida propiedad en el backend antes de usar credenciales privilegiadas. Mantén secretos fuera del repositorio, de Flutter y de los artefactos Web.
- Registra los resultados observados de las verificaciones. Obtén autorización antes de hacer commits, push, merges, instalaciones de sistema o cambios de configuración global.

## Responsabilidades

- Integrante 1 mantiene configuración, arquitectura compartida, contratos, Supabase, perfil, publicaciones, Cloudinary y despliegue.
- Integrante 2 mantiene router y tema tras la integración inicial, catálogo y sus pantallas, favoritos y Drift, OSM, WhatsApp e interfaz responsive.
- Ambos coordinan cambios a interfaces, revisan PR, integran, prueban, documentan y defienden el trabajo. Consulta [Roles](docs/03_roles.md) y [Contratos](docs/06_contrato_integracion.md).
