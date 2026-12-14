import 'package:campus_market/app/app.dart';
import 'package:campus_market/features/map/widgets/meeting_map.dart';

import 'support/test_map_tiles.dart';

import 'package:campus_market/app/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> launch(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [mapTileFactoryProvider.overrideWithValue(TestMapTiles.new)],
      child: const CampusMarketApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Finder destination(String label) =>
    find.widgetWithText(NavigationDestination, label);

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('Navega mediante la barra inferior en un teléfono compacto', (
    tester,
  ) async {
    await launch(tester, const Size(320, 740));
    expect(find.text('CampusMarket', findRichText: true), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tap(tester, destination('Catálogo'));
    expect(find.text('6 productos'), findsOneWidget);
    await tap(tester, destination('Favoritos'));
    expect(
      find.text('Aquí aparecerán las publicaciones que guardes.'),
      findsOneWidget,
    );
    await tap(tester, destination('Perfil'));
    expect(find.text('Inicio de sesión'), findsOneWidget);
    await tap(tester, find.text('Crear cuenta'));
    expect(find.text('Registro'), findsOneWidget);
    await tap(tester, find.text('Ir al inicio de sesión'));
    await tap(tester, find.text('Recuperar contraseña'));
    expect(find.text('Recuperación de contraseña'), findsOneWidget);
    await tap(tester, find.byTooltip('Publicar'));
    expect(find.text('Inicio de sesión'), findsOneWidget);
    await tap(tester, destination('Inicio'));
    expect(find.text('Compraventa universitaria'), findsOneWidget);
  });

  testWidgets('Combina búsqueda y filtros y abre el detalle y el mapa', (
    tester,
  ) async {
    await launch(tester, const Size(390, 844));
    await tap(tester, destination('Catálogo'));
    await tester.enterText(find.byType(TextField), ' CALCULADORA ');
    await tester.pumpAndSettle();
    expect(find.text('1 producto'), findsOneWidget);
    await tap(tester, find.text('Filtros'));
    await tap(tester, find.widgetWithText(FilterChip, 'Usado'));
    await tap(tester, find.text('Ver resultados'));
    expect(find.text('No encontramos productos'), findsOneWidget);
    await tap(tester, find.text('Restablecer búsqueda'));
    expect(find.text('6 productos'), findsOneWidget);
    await tap(tester, find.text('Libros'));
    expect(find.text('1 producto'), findsOneWidget);
    await tap(tester, find.text('Libro de cálculo'));
    expect(find.text('Descripción'), findsOneWidget);
    await tap(tester, find.text('Ver punto de encuentro'));
    expect(find.text('Mapa'), findsOneWidget);
    expect(find.text('Entrada principal del campus (ejemplo)'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Descripción'), findsOneWidget);
    await tap(tester, find.text('Vista de edición'));
    expect(find.text('Inicio de sesión'), findsOneWidget);
  });

  testWidgets('Adapta la navegación y los filtros entre tablet y escritorio', (
    tester,
  ) async {
    await launch(tester, const Size(768, 1024));
    await tap(tester, destination('Catálogo'));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Filtros'), findsOneWidget);

    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.widgetWithText(TextButton, 'Catálogo'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Filtros'), findsNothing);
    expect(find.text('Condición'), findsOneWidget);
    await tap(tester, find.text('Mochila urbana'));
    expect(find.text('Descripción'), findsOneWidget);

    ProviderScope.containerOf(tester.element(find.byType(CampusMarketApp)))
        .read(appRouterProvider)
        .go('/products/desconocido');
    await tester.pumpAndSettle();
    expect(find.text('Producto no disponible'), findsOneWidget);
    await tap(tester, find.text('Ir al catálogo'));
    expect(find.text('Productos recientes'), findsOneWidget);
  });
}
