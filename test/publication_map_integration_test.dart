import 'package:campus_market/app/router/app_router.dart';
import 'package:campus_market/core/config/repository_providers.dart';
import 'package:campus_market/features/auth/models/auth_user.dart';
import 'package:campus_market/features/auth/viewmodels/account_view_model.dart';
import 'package:campus_market/features/catalog/models/category.dart';
import 'package:campus_market/features/map/views/pickup_location_picker.dart';
import 'package:campus_market/features/map/widgets/meeting_map.dart';
import 'package:campus_market/features/products/models/product.dart';
import 'package:campus_market/features/products/models/product_image.dart';
import 'package:campus_market/features/products/repositories/product_repository.dart';
import 'package:campus_market/features/products/repositories/image_repository.dart';
import 'package:campus_market/features/products/viewmodels/publication_view_model.dart';
import 'package:campus_market/shared/models/pickup_location.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_map_tiles.dart';

class _Images extends Fake implements ImageRepository {}

class _Products extends Fake implements ProductRepository {
  ProductDraft draft = const ProductDraft(
    categoryId: 1,
    title: 'Libro de prueba',
    description: 'Descripción del libro de prueba',
    priceCentavos: 1200,
    condition: ProductCondition.used,
    contactPhone: '+59170000000',
    contactPhoneConsent: true,
    pickupLocation: PickupLocation(
      latitude: -17.4,
      longitude: -66.2,
      name: 'Biblioteca',
    ),
  );
  int updates = 0;
  Product get product => Product(
    id: 'book',
    sellerId: 'owner',
    data: draft,
    status: ProductStatus.available,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
    images: [
      ProductImage(
        id: 'photo',
        productId: 'book',
        cloudinaryPublicId: 'photo',
        secureUrl: Uri.https('example.invalid', '/photo.jpg'),
        sortOrder: 0,
        createdAt: DateTime.utc(2026),
      ),
    ],
  );
  @override
  Future<Product?> getById(String id) async => product;
  @override
  Future<Product> update(String id, ProductDraft value) async {
    draft = value;
    updates++;
    return product;
  }

  @override
  Future<Product> setStatus(String id, ProductStatus status) async => product;
  @override
  Future<List<Product>> listMine({int offset = 0, int limit = 20}) async => [
    product,
  ];
}

void main() {
  testWidgets(
    'el editor inyecta OSM, conserva al cancelar y guarda el punto confirmado',
    (tester) async {
      final products = _Products();
      final router = createAppRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            accountSessionProvider.overrideWith(
              (ref) => Stream.value(const AuthUser(id: 'owner', email: '')),
            ),
            listingCategoriesProvider.overrideWith(
              (ref) async => [
                const Category(id: 1, name: 'Libros', isActive: true),
              ],
            ),
            productRepositoryProvider.overrideWithValue(products),
            imageRepositoryProvider.overrideWithValue(_Images()),
            mapTileFactoryProvider.overrideWithValue(TestMapTiles.new),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      Future<void> tap(Finder finder) async {
        if (finder.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            finder,
            180,
            scrollable: find
                .descendant(
                  of: find.byType(ListView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
        }
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      Finder field(String label) => find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == label,
      );
      String value(String label) =>
          tester.widget<TextField>(field(label)).controller!.text;
      router.go('/products/new');
      await tester.pumpAndSettle();
      await tap(find.text('Elegir en el mapa'));
      expect(find.byType(PickupLocationPicker), findsOneWidget);
      await tap(find.byTooltip('Seleccionar el centro'));
      await tester.enterText(field('Nombre del lugar'), 'Entrada pública');
      await tap(find.text('Confirmar ubicación'));
      expect(value('Lugar público'), 'Entrada pública');
      expect(double.tryParse(value('Latitud')), isNotNull);
      router.go('/products/book/edit');
      await tester.pumpAndSettle();
      await tap(find.text('Elegir en el mapa'));
      final before = tester
          .widget<MarkerLayer>(find.byType(MarkerLayer))
          .markers
          .single
          .point;
      expect(before.latitude, -17.4);
      expect(before.longitude, -66.2);
      expect(value('Nombre del lugar'), 'Biblioteca');
      await tester.enterText(field('Nombre del lugar'), 'Descartar');
      await tap(find.byTooltip('Cancelar'));
      expect(value('Lugar público'), 'Biblioteca');
      expect(value('Latitud'), '-17.4');
      await tap(find.text('Elegir en el mapa'));
      await tester.tapAt(
        tester.getCenter(find.byType(FlutterMap)) - const Offset(35, 20),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      final selected = tester
          .widget<MarkerLayer>(find.byType(MarkerLayer))
          .markers
          .single
          .point;
      await tester.enterText(field('Nombre del lugar'), 'Plaza pública');
      await tap(find.text('Confirmar ubicación'));
      await tap(find.text('Guardar cambios'));
      expect(products.updates, 1);
      expect(products.draft.pickupLocation.name, 'Plaza pública');
      expect(products.draft.pickupLocation.latitude, selected.latitude);
      expect(products.draft.pickupLocation.longitude, selected.longitude);
      router.go('/products/book/edit');
      await tester.pumpAndSettle();
      await tap(find.text('Elegir en el mapa'));
      expect(value('Nombre del lugar'), 'Plaza pública');
      expect(
        tester
            .widget<MarkerLayer>(find.byType(MarkerLayer))
            .markers
            .single
            .point,
        selected,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
