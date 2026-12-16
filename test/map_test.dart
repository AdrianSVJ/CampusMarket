import 'package:campus_market/app/router/app_router.dart';
import 'package:campus_market/core/config/repository_providers.dart';
import 'package:campus_market/features/auth/models/auth_user.dart';
import 'package:campus_market/features/auth/viewmodels/account_view_model.dart';
import 'package:campus_market/features/catalog/models/catalog_query.dart';
import 'package:campus_market/features/map/views/pickup_location_picker.dart';
import 'package:campus_market/features/map/viewmodels/place_search_view_model.dart';
import 'package:campus_market/features/map/widgets/meeting_map.dart';
import 'package:campus_market/features/products/models/product.dart';
import 'package:campus_market/features/products/repositories/product_repository.dart';
import 'package:campus_market/shared/models/pickup_location.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_map_tiles.dart';

const libraryLocation = PickupLocation(
  latitude: -17.39,
  longitude: -66.16,
  name: 'Biblioteca',
);
Product fixture(String id) => Product(
  id: id,
  sellerId: 'prueba',
  data: const ProductDraft(
    categoryId: 1,
    title: 'Libro de prueba',
    description: 'Ejemplar para la prueba de mapas.',
    priceCentavos: 4500,
    condition: ProductCondition.used,
    contactPhone: '',
    pickupLocation: libraryLocation,
  ),
  status: ProductStatus.available,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

class _Products extends Fake implements ProductRepository {
  List<Product> rows = [];
  bool fail = false;
  final pages = <CatalogQuery>[];
  @override
  Future<List<Product>> listAvailable(CatalogQuery query) async {
    pages.add(query);
    if (fail) throw StateError('fixture');
    return rows.skip(query.offset).take(query.limit).toList();
  }

  @override
  Future<Product?> getById(String productId) async =>
      rows.where((p) => p.id == productId).firstOrNull;
}

void main() {
  test(
    'acepta límites WGS84 y descarta coordenadas no finitas o fuera de rango',
    () {
      expect(validCoordinates(-90, 180), isTrue);
      expect(validCoordinates(90, -180), isTrue);
      for (final (lat, lon) in [
        (90.1, 0.0),
        (0.0, -181.0),
        (double.nan, 0.0),
        (0.0, double.infinity),
      ]) {
        expect(validCoordinates(lat, lon), isFalse);
      }
    },
  );

  testWidgets('el selector valida, edita, confirma y cancela', (tester) async {
    PickupLocation? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mapTileFactoryProvider.overrideWithValue(TestMapTiles.new)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => result = await showPickupLocationPicker(
                  context,
                  initial: result,
                ),
                child: const Text('Elegir'),
              ),
            ),
          ),
        ),
      ),
    );
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Elegir'));
    await tap(find.text('Confirmar ubicación'));
    expect(find.text('Falta seleccionar el punto en el mapa.'), findsOneWidget);
    expect(
      find.text('Escribe un nombre de 2 a 120 caracteres.'),
      findsOneWidget,
    );
    await tap(find.byTooltip('Acercar'));
    final map = find.byType(FlutterMap);
    final position = tester.getCenter(map) - const Offset(25, 15);
    await tester.tapAt(position);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    final marker = tester
        .widget<MarkerLayer>(find.byType(MarkerLayer))
        .markers
        .single
        .point;
    await tester.enterText(
      find.byType(TextFormField),
      '  Biblioteca central  ',
    );
    await tap(find.text('Confirmar ubicación'));
    expect(result?.name, 'Biblioteca central');
    expect(result?.latitude, marker.latitude);
    expect(result?.longitude, marker.longitude);
    await tap(find.text('Elegir'));
    expect(
      tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers.single.point,
      marker,
    );
    await tap(find.byTooltip('Cancelar'));
    expect(result, isNull);
  });

  testWidgets(
    'el mapa general usa el repositorio, reintenta y abre el detalle por ID',
    (tester) async {
      final repository = _Products()..fail = true;
      final router = createAppRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mapTileFactoryProvider.overrideWithValue(TestMapTiles.new),
            placeResultsProvider.overrideWith(
              (ref, query) async => [
                (location: libraryLocation, address: 'Cochabamba'),
              ],
            ),
            productRepositoryProvider.overrideWithValue(repository),
            accountSessionProvider.overrideWith(
              (ref) => Stream.value(const AuthUser(id: 'cuenta', email: '')),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      router.go('/map');
      await tester.pumpAndSettle();
      expect(find.text('Mapa de productos no disponible'), findsOneWidget);
      repository.fail = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Sin puntos de encuentro'), findsOneWidget);
      await tester.tap(find.text('Buscar lugar o dirección'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Lugar o dirección'),
        'Biblioteca',
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cochabamba'));
      await tester.pumpAndSettle();
      expect(find.text('Biblioteca'), findsOneWidget);
      expect(find.text('Ver detalles'), findsNothing);
      router.go('/');
      await tester.pumpAndSettle();
      repository.rows = [fixture('a'), fixture('b')];
      router.go('/map');
      await tester.pumpAndSettle();
      expect(repository.pages.last.offset, 0);
      final marker = tester
          .widget<MarkerLayer>(find.byType(MarkerLayer))
          .markers
          .single;
      expect(marker.point, const LatLng(-17.39, -66.16));
      await tester.tap(find.byTooltip('2 publicaciones en este punto'));
      await tester.pumpAndSettle();
      final details = find.text('Ver detalles').last;
      await tester.ensureVisible(details);
      await tester.tap(details);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/products/b');
      expect(find.text('Ejemplar para la prueba de mapas.'), findsOneWidget);
    },
  );
}
