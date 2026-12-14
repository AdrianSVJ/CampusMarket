import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:campus_market/core/config/repository_providers.dart';
import 'package:campus_market/features/auth/models/auth_user.dart';
import 'package:campus_market/features/auth/viewmodels/account_view_model.dart';
import 'package:campus_market/features/products/models/product.dart';
import 'package:campus_market/features/products/models/product_image.dart';
import 'package:campus_market/features/products/repositories/image_repository.dart';
import 'package:campus_market/features/products/repositories/product_repository.dart';
import 'package:campus_market/features/products/viewmodels/publication_view_model.dart';
import 'package:campus_market/features/products/views/my_listings_view.dart';
import 'package:campus_market/features/profile/models/profile.dart';
import 'package:campus_market/features/profile/repositories/profile_repository.dart';
import 'package:campus_market/shared/models/pickup_location.dart';
import 'package:campus_market/shared/models/repository_exception.dart';

const draft = ProductDraft(
  categoryId: 1,
  title: 'Libro QA',
  description: 'Descripción QA',
  priceCentavos: 101,
  condition: ProductCondition.used,
  contactPhone: '+59170000000',
  contactPhoneConsent: true,
  pickupLocation: PickupLocation(latitude: 0, longitude: 0, name: 'Campus'),
);
final date = DateTime.utc(2026);

class _Products implements ProductRepository {
  int creates = 0, updates = 0;
  bool deleted = false;
  ProductStatus status = ProductStatus.inactive;
  Product get row => Product(
    id: 'product',
    sellerId: 'owner',
    data: draft,
    status: status,
    createdAt: date,
    updatedAt: date,
  );
  @override
  Future<List<Product>> listMine({int offset = 0, int limit = 20}) async =>
      deleted ? [] : [row];
  @override
  Future<void> delete(String productId) async {
    deleted = true;
  }

  @override
  Future<Product> create(ProductDraft draft) async {
    creates++;
    return row;
  }

  @override
  Future<Product> update(String id, ProductDraft draft) async {
    updates++;
    return row;
  }

  @override
  Future<Product> setStatus(String id, ProductStatus status) async {
    this.status = status;
    return row;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profiles implements ProfileRepository {
  @override
  Future<Profile?> getCurrentProfile() async => Profile(
    id: 'owner',
    fullName: 'Prueba',
    university: 'Universidad',
    createdAt: date,
    updatedAt: date,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Images implements ImageRepository {
  final slots = <int>[];
  bool interrupt = true;
  @override
  Future<ProductImage> upload({
    required String productId,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    required int sortOrder,
  }) async {
    slots.add(sortOrder);
    if (sortOrder == 1 && interrupt) {
      interrupt = false;
      throw const RepositoryException(
        RepositoryErrorCode.network,
        'Sin conexión.',
      );
    }
    return ProductImage(
      id: 'image-$sortOrder',
      productId: productId,
      cloudinaryPublicId: 'id-$sortOrder',
      secureUrl: Uri.https('example.invalid', '/photo.jpg'),
      sortOrder: sortOrder,
      createdAt: date,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('El vendedor marca vendido y confirma antes de eliminar', (
    tester,
  ) async {
    final products = _Products()..status = ProductStatus.available;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountSessionProvider.overrideWith(
            (ref) => Stream.value(
              const AuthUser(id: 'owner', email: 'prueba@example.invalid'),
            ),
          ),
          productRepositoryProvider.overrideWithValue(products),
          imageRepositoryProvider.overrideWithValue(_Images()),
        ],
        child: const MaterialApp(home: Scaffold(body: MyListingsView())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marcar vendido'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Vendido'), findsOneWidget);
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(products.deleted, false);
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Todavía no tienes publicaciones.'), findsOneWidget);
    expect(products.deleted, true);
  });
  test('Precios exactos en Bs y formatos de imagen', () {
    expect(priceInCentavos('0,01'), 1);
    expect(priceInCentavos('9999999999.99'), 999999999999);
    for (final value in ['', '-1', '0', '1.999', '1e6', '10000000000']) {
      expect(priceInCentavos(value), isNull);
    }
    expect(
      SelectedPhoto.mimeFor(Uint8List.fromList([255, 216, 255, 224])),
      'image/jpeg',
    );
    expect(
      SelectedPhoto.mimeFor(
        Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
      ),
      'image/png',
    );
    expect(
      SelectedPhoto.mimeFor(Uint8List.fromList('RIFFxxxxWEBP'.codeUnits)),
      'image/webp',
    );
    expect(
      SelectedPhoto.mimeFor(Uint8List.fromList('GIF89a'.codeUnits)),
      isNull,
    );
  });
  test(
    'Un fallo en la segunda foto conserva el borrador y la primera foto',
    () async {
      final products = _Products(), images = _Images();
      final container = ProviderContainer(
        overrides: [
          accountSessionProvider.overrideWith(
            (ref) => Stream.value(
              const AuthUser(id: 'owner', email: 'prueba@example.invalid'),
            ),
          ),
          profileRepositoryProvider.overrideWithValue(_Profiles()),
          productRepositoryProvider.overrideWithValue(products),
          imageRepositoryProvider.overrideWithValue(images),
        ],
      );
      addTearDown(container.dispose);
      container.listen(accountSessionProvider, (_, _) {});
      await container.read(accountSessionProvider.future);
      final provider = publicationViewModelProvider((owner: 'owner', id: null));
      container.listen(provider, (_, _) {});
      final vm = container.read(provider.notifier);
      final photo = SelectedPhoto(Uint8List(8), 'foto.jpg', 'image/jpeg');
      final photos = {0: photo, 1: photo};
      final first = vm.save(draft, photos, {}, publish: true);
      expect(await vm.save(draft, photos, {}, publish: true), false);
      expect(await first, false);
      expect(container.read(provider).hasError, true);
      expect(products.status, ProductStatus.inactive);
      expect(await vm.save(draft, photos, {}, publish: true), true);
      expect(products.creates, 1);
      expect(products.updates, 1);
      expect(images.slots, [0, 1, 1]);
      expect(products.status, ProductStatus.available);
    },
  );
}
