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

  CatalogQuery copyWith({
    String? search,
    int? Function()? categoryId,
    ProductCondition? Function()? condition,
    int? Function()? minPriceCentavos,
    int? Function()? maxPriceCentavos,
    CatalogSort? sort,
    int? offset,
  }) => CatalogQuery(
    search: search ?? this.search,
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    condition: condition == null ? this.condition : condition(),
    minPriceCentavos: minPriceCentavos == null
        ? this.minPriceCentavos
        : minPriceCentavos(),
    maxPriceCentavos: maxPriceCentavos == null
        ? this.maxPriceCentavos
        : maxPriceCentavos(),
    sort: sort ?? this.sort,
    offset: offset ?? this.offset,
    limit: limit,
  );
}
