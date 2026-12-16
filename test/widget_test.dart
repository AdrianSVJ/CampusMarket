import 'package:campus_market/app/app.dart';
import 'package:campus_market/features/map/widgets/meeting_map.dart';

import 'support/test_map_tiles.dart';

import 'package:campus_market/app/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:campus_market/core/config/repository_providers.dart';
import 'package:campus_market/features/favorites/viewmodels/favorites_view_model.dart';
import 'package:campus_market/features/favorites/models/favorite.dart';

import 'support/catalog_fixture.dart';
import 'support/catalog_overrides.dart';

Future<void> launch(
  WidgetTester tester,
  Size size, {
  bool signedIn = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mapTileFactoryProvider.overrideWithValue(TestMapTiles.new),
        if (signedIn)
          authSessionRepositoryProvider.overrideWithValue(
            const FixtureSession(),
          ),
        productRepositoryProvider.overrideWithValue(CatalogFixture()),
        categoryRepositoryProvider.overrideWithValue(FixtureCategories()),
        profileRepositoryProvider.overrideWithValue(FixtureProfiles()),
        favoritesProvider.overrideWithValue(const AsyncData(<Favorite>[])),
      ],
      child: MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: !signedIn),
        child: const CampusMarketApp(),
      ),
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
  for (final width in [360.0, 390.0, 768.0, 1024.0, 1440.0, 1920.0]) {
    testWidgets('Catálogo sin desbordamientos a $width px', (tester) async {
      await launch(tester, Size(width, 900));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(CampusMarketApp)),
      );
      container.read(appRouterProvider).go('/catalog');
      await tester.pumpAndSettle();
      expect(find.text('6 productos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Navega mediante la barra inferior en un teléfono compacto', (
    tester,
  ) async {
    await launch(tester, const Size(320, 740), signedIn: false);
    expect(find.text('CampusMarket', findRichText: true), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tap(tester, destination('Catálogo'));
    expect(find.text('Inicio de sesión'), findsOneWidget);
    await tap(tester, destination('Favoritos'));
    expect(find.text('Inicio de sesión'), findsOneWidget);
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
    expect(find.text('Crear mi cuenta'), findsOneWidget);
  });

  testWidgets(
    'El modal valida el intervalo y aplica precios al ver resultados',
    (tester) async {
      await launch(tester, const Size(360, 780));
      await tap(tester, destination('Catálogo'));
      await tap(tester, find.text('Filtros'));
      await tester.enterText(find.byType(TextFormField).first, '85');
      await tester.enterText(find.byType(TextFormField).at(1), '60');
      await tap(tester, find.text('Ver resultados'));
      expect(
        find.text('El máximo debe ser mayor o igual al mínimo.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextFormField).at(1), '85,00');
      await tap(tester, find.text('Ver resultados'));
      expect(find.text('1 producto'), findsOneWidget);
      expect(find.text('Mochila urbana'), findsOneWidget);
    },
  );

  testWidgets('Combina búsqueda y filtros y abre el detalle y el mapa', (
    tester,
  ) async {
    await launch(tester, const Size(390, 844));
    await tap(tester, destination('Catálogo'));
    await tester.enterText(find.byType(TextField), ' CALCULADORA ');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('1 producto'), findsOneWidget);
    await tap(tester, find.text('Filtros'));
    await tap(tester, find.widgetWithText(FilterChip, 'Usado'));
    await tap(tester, find.text('Ver resultados'));
    expect(find.text('No encontramos productos'), findsOneWidget);
    await tap(tester, find.text('Restablecer búsqueda'));
    expect(find.text('6 productos'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilterChip, 'Libros'));
    expect(find.text('1 producto'), findsOneWidget);
    await tap(tester, find.text('Libro de cálculo'));
    expect(find.text('Descripción'), findsOneWidget);
    await tap(tester, find.text('Ver punto de encuentro'));
    expect(find.text('Mapa'), findsOneWidget);
    expect(find.text('Entrada principal del campus (ejemplo)'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(find.text('Descripción'), findsOneWidget);
    expect(find.text('Editar publicación'), findsNothing);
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
    expect(find.text('Resultados'), findsOneWidget);
  });
}
