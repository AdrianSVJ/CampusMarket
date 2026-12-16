import '../../catalog/models/catalog_query.dart';
import '../models/product.dart';

abstract interface class ProductRepository {
  Future<List<Product>> listAvailable(CatalogQuery query);
  Future<List<Product>> listAvailableByIds(List<String> ids);
  Future<Product?> getById(String productId);
  Future<List<Product>> listMine({int offset = 0, int limit = 20});
  Future<Product> create(ProductDraft draft);
  Future<Product> update(String productId, ProductDraft draft);
  Future<Product> setStatus(String productId, ProductStatus status);
  Future<void> delete(String productId);
}
