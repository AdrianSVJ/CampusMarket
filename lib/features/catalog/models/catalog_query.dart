import '../../products/models/product.dart';

enum CatalogSort { newest, priceAscending, priceDescending }

final class CatalogQuery {
  const CatalogQuery({
    this.search = '',
    this.categoryId,
    this.condition,
    this.minPriceCentavos,
    this.maxPriceCentavos,
    this.sort = CatalogSort.newest,
    this.offset = 0,
    this.limit = 20,
  });

  final String search;
  final int? categoryId;
  final ProductCondition? condition;
  final int? minPriceCentavos;
  final int? maxPriceCentavos;
  final CatalogSort sort;
  final int offset;
  final int limit;
}
