import 'package:campus_market/features/products/repositories/product_repository.dart';
import 'package:campus_market/shared/models/pickup_location.dart';
import 'package:campus_market/features/products/models/product.dart';
import 'package:campus_market/features/catalog/models/catalog_query.dart';
import 'package:campus_market/features/catalog/models/category.dart';

/// Deterministic fixtures used only by tests.
class CatalogFixture implements ProductRepository {
  static const _pickup = PickupLocation(
    latitude: -17.395,
    longitude: -66.158,
    name: 'Entrada principal del campus (ejemplo)',
  );

  final categories = const [
    Category(id: 1, name: 'Tecnología', isActive: true),
    Category(id: 2, name: 'Libros', isActive: true),
    Category(id: 3, name: 'Accesorios', isActive: true),
    Category(id: 4, name: 'Material de estudio', isActive: true),
  ];

  final _products = [
    _example(
      'mochila',
      3,
      'Mochila urbana',
      'Mochila con compartimento para portátil y bolsillos laterales.',
      8500,
      ProductCondition.used,
      6,
    ),
    _example(
      'calculadora',
      4,
      'Calculadora científica',
      'Calculadora con funciones de estadística y trigonometría.',
      12000,
      ProductCondition.newItem,
      5,
    ),
    _example(
      'libro',
      2,
      'Libro de cálculo',
      'Texto de cálculo diferencial con ejercicios resueltos.',
      6000,
      ProductCondition.used,
      4,
    ),
    _example(
      'audifonos',
      1,
      'Audífonos inalámbricos',
      'Audífonos con estuche de carga compacto.',
      11000,
      ProductCondition.newItem,
      3,
    ),
    _example(
      'cuadernos',
      4,
      'Juego de cuadernos',
      'Tres cuadernos cuadriculados para apuntes.',
      3500,
      ProductCondition.newItem,
      2,
    ),
    _example(
      'teclado',
      1,
      'Teclado compacto',
      'Teclado USB de tamaño reducido para el escritorio.',
      9500,
      ProductCondition.used,
      1,
    ),
  ];

  @override
  Future<List<Product>> listAvailable(CatalogQuery query) async {
    final search = query.search.trim().toLowerCase();
    final products = _products.where((product) {
      final data = product.data;
      return (data.title.toLowerCase().contains(search) ||
              data.description.toLowerCase().contains(search)) &&
          (query.categoryId == null || query.categoryId == data.categoryId) &&
          (query.condition == null || query.condition == data.condition) &&
          (query.minPriceCentavos == null ||
              data.priceCentavos >= query.minPriceCentavos!) &&
          (query.maxPriceCentavos == null ||
              data.priceCentavos <= query.maxPriceCentavos!);
    }).toList();
    products.sort((a, b) {
      final order = switch (query.sort) {
        CatalogSort.newest => b.createdAt.compareTo(a.createdAt),
        CatalogSort.priceAscending => a.data.priceCentavos.compareTo(
          b.data.priceCentavos,
        ),
        CatalogSort.priceDescending => b.data.priceCentavos.compareTo(
          a.data.priceCentavos,
        ),
      };
      return order == 0 ? a.id.compareTo(b.id) : order;
    });
    return products
        .skip(query.offset)
        .take(query.limit)
        .toList(growable: false);
  }

  @override
  Future<Product?> getById(String id) async {
    return _products.where((product) => product.id == id).firstOrNull;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  static Product _example(
    String id,
    int categoryId,
    String title,
    String description,
    int priceCentavos,
    ProductCondition condition,
    int day,
  ) {
    final date = DateTime.utc(2026, 12, day);
    return Product(
      id: id,
      sellerId: 'demostracion',
      data: ProductDraft(
        categoryId: categoryId,
        title: title,
        description: description,
        priceCentavos: priceCentavos,
        condition: condition,
        contactPhone: '',
        pickupLocation: _pickup,
      ),
      status: ProductStatus.available,
      createdAt: date,
      updatedAt: date,
    );
  }
}
