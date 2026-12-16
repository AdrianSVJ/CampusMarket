import 'package:campus_market/features/catalog/models/catalog_query.dart';
import 'package:campus_market/features/catalog/viewmodels/catalog_view_model.dart';
import 'package:campus_market/features/contact/models/whatsapp_contact.dart';
import 'package:campus_market/features/products/models/product.dart';
import 'package:campus_market/shared/models/pickup_location.dart';
import 'package:campus_market/shared/models/repository_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Debounce conserva filtros, reinicia página y cancela al restablecer',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final vm = container.read(catalogViewModelProvider.notifier);
      vm.selectCategory(2);
      vm.selectCondition(ProductCondition.used);
      vm.setPrices(100, 10000);
      vm.selectSort(CatalogSort.priceDescending);
      vm.page(20);
      vm.search('lib');
      await tester.pump(const Duration(milliseconds: 200));
      vm.search('libro');
      await tester.pump(const Duration(milliseconds: 200));
      expect(container.read(catalogViewModelProvider).search, '');
      await tester.pump(const Duration(milliseconds: 151));
      final query = container.read(catalogViewModelProvider);
      expect(query.search, 'libro');
      expect(query.offset, 0);
      expect(query.categoryId, 2);
      expect(query.condition, ProductCondition.used);
      expect(query.minPriceCentavos, 100);
      expect(query.maxPriceCentavos, 10000);
      expect(query.sort, CatalogSort.priceDescending);
      expect(() => vm.setPrices(500, 200), throwsA(isA<RepositoryException>()));
      expect(container.read(catalogViewModelProvider), same(query));
      vm.search('pendiente');
      vm.reset();
      await tester.pump(const Duration(milliseconds: 400));
      expect(container.read(catalogViewModelProvider).search, '');
      expect(container.read(catalogViewModelProvider).minPriceCentavos, isNull);
    },
  );
  test('WhatsApp normaliza, codifica texto y exige consentimiento y disponibilidad', () {
    expect(normalizePhone('7000 0000'), '+59170000000');
    expect(normalizePhone('+591 (7000)-0000'), '+59170000000');
    expect(normalizePhone('0059170000000'), '+59170000000');
    expect(normalizePhone('59170000000'), '+59170000000');
    for (final bad in [
      '',
      '123',
      '+012345678',
      '+591abcd7000',
      '+59170000',
      '+591700000000',
      'https://evil.invalid',
      '12345678',
    ]) {
      expect(normalizePhone(bad), isNull);
    }
    Product product({
      bool consent = true,
      ProductStatus status = ProductStatus.available,
    }) => Product(
      id: 'id',
      sellerId: 'owner',
      status: status,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      data: ProductDraft(
        categoryId: 1,
        title: 'Cálculo & álgebra?',
        description: 'Libro de estudio',
        priceCentavos: 199,
        condition: ProductCondition.used,
        contactPhone: '70000000',
        contactPhoneConsent: consent,
        pickupLocation: const PickupLocation(
          latitude: 0,
          longitude: 0,
          name: 'Campus',
        ),
      ),
    );
    final contact = WhatsAppContact.forProduct(product())!;
    expect(contact.uri.host, 'wa.me');
    expect(contact.uri.path, '/59170000000');
    expect(contact.uri.queryParameters['text'], contact.message);
    expect(contact.message, contains('Cálculo & álgebra?'));
    expect(WhatsAppContact.forProduct(product(consent: false)), isNull);
    expect(
      WhatsAppContact.forProduct(product(status: ProductStatus.sold)),
      isNull,
    );
  });
}
