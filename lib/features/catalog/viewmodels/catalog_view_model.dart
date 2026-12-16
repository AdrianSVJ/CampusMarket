import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/data_revision.dart';
import '../../../core/config/repository_providers.dart';
import '../../../shared/models/repository_exception.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../products/models/product.dart';
import '../models/catalog_query.dart';

final catalogCategoriesProvider = FutureProvider.autoDispose((ref) {
  ref.watch(accountSessionProvider);
  return ref.watch(categoryRepositoryProvider).listActive();
}, retry: (_, _) => null);

final recentProductsProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(productRevisionProvider);
  final user = ref.watch(accountSessionProvider).asData?.value;
  if (user == null) return <Product>[];
  return ref
      .watch(productRepositoryProvider)
      .listAvailable(const CatalogQuery(limit: 4));
}, retry: (_, _) => null);

final productDetailProvider = FutureProvider.autoDispose
    .family<Product?, String>((ref, id) async {
      ref.watch(productRevisionProvider);
      final user = ref.watch(accountSessionProvider).asData?.value;
      if (user == null) return null;
      return ref.watch(productRepositoryProvider).getById(id);
    }, retry: (_, _) => null);

final productSellerProvider = FutureProvider.autoDispose.family((
  ref,
  String id,
) {
  ref.watch(accountSessionProvider);
  ref.watch(productRevisionProvider);
  return ref.watch(profileRepositoryProvider).getSellerForProduct(id);
}, retry: (_, _) => null);
final productCategoryProvider = FutureProvider.autoDispose.family((
  ref,
  int id,
) {
  ref.watch(accountSessionProvider);
  return ref.watch(categoryRepositoryProvider).getById(id);
}, retry: (_, _) => null);
final catalogViewModelProvider =
    NotifierProvider<CatalogViewModel, CatalogQuery>(CatalogViewModel.new);
final catalogResultsProvider = FutureProvider.autoDispose((ref) async {
  final query = ref.watch(catalogViewModelProvider);
  ref.watch(productRevisionProvider);
  final user = ref.watch(accountSessionProvider).asData?.value;
  if (user == null) {
    throw const RepositoryException(
      RepositoryErrorCode.unauthenticated,
      'Inicia sesión para explorar las publicaciones.',
    );
  }
  return ref.watch(productRepositoryProvider).listAvailable(query);
}, retry: (_, _) => null);

class CatalogViewModel extends Notifier<CatalogQuery> {
  Timer? _debounce;
  @override
  CatalogQuery build() {
    ref.watch(accountSessionProvider.select((s) => s.asData?.value?.id));
    ref.onDispose(() => _debounce?.cancel());
    return const CatalogQuery();
  }

  void search(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      state = state.copyWith(search: value.trim(), offset: 0);
    });
  }

  void selectCategory(int? value) =>
      state = state.copyWith(categoryId: () => value, offset: 0);
  void selectCondition(ProductCondition? value) =>
      state = state.copyWith(condition: () => value, offset: 0);
  void selectSort(CatalogSort value) =>
      state = state.copyWith(sort: value, offset: 0);
  void setPrices(int? min, int? max) {
    if (min == state.minPriceCentavos && max == state.maxPriceCentavos) return;
    if ((min != null && min < 0) || (max != null && max < (min ?? 0))) {
      throw const RepositoryException(
        RepositoryErrorCode.validation,
        'El precio mínimo no debe superar el máximo.',
      );
    }
    state = state.copyWith(
      minPriceCentavos: () => min,
      maxPriceCentavos: () => max,
      offset: 0,
    );
  }

  void page(int offset) {
    if (offset >= 0) state = state.copyWith(offset: offset);
  }

  void clearFilters() => state = CatalogQuery(search: state.search);
  void reset() {
    _debounce?.cancel();
    state = const CatalogQuery();
  }
}
