import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../products/models/product.dart';
import '../models/catalog_query.dart';
import '../repositories/catalog_preview_repository.dart';

final _previewRepositoryProvider = Provider(
  (ref) => CatalogPreviewRepository(),
);

final catalogCategoriesProvider = Provider(
  (ref) => ref.watch(_previewRepositoryProvider).categories,
);

final recentProductsProvider = FutureProvider.autoDispose(
  (ref) =>
      ref.watch(_previewRepositoryProvider).list(const CatalogQuery(limit: 4)),
);

final previewProductProvider = Provider.autoDispose.family(
  (ref, String productId) =>
      ref.watch(_previewRepositoryProvider).find(productId),
);

final catalogViewModelProvider =
    NotifierProvider<CatalogViewModel, CatalogQuery>(CatalogViewModel.new);

final catalogResultsProvider = FutureProvider.autoDispose((ref) {
  final query = ref.watch(catalogViewModelProvider);
  return ref.watch(_previewRepositoryProvider).list(query);
});

class CatalogViewModel extends Notifier<CatalogQuery> {
  @override
  CatalogQuery build() => const CatalogQuery();

  void search(String value) {
    state = CatalogQuery(
      search: value,
      categoryId: state.categoryId,
      condition: state.condition,
    );
  }

  void selectCategory(int? value) {
    state = CatalogQuery(
      search: state.search,
      categoryId: value,
      condition: state.condition,
    );
  }

  void selectCondition(ProductCondition? value) {
    state = CatalogQuery(
      search: state.search,
      categoryId: state.categoryId,
      condition: value,
    );
  }

  void clearFilters() => state = CatalogQuery(search: state.search);

  void reset() => state = const CatalogQuery();
}
