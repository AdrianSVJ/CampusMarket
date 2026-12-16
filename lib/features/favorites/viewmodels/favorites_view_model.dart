import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/repository_providers.dart';
import '../../../core/database/favorites_database.dart' show FavoritesDatabase;
import '../../../shared/models/repository_exception.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../products/models/product.dart';
import '../models/favorite.dart';
import '../repositories/drift_favorites_repository.dart';
import '../repositories/favorites_repository.dart';

final favoritesDatabaseProvider = Provider<FavoritesDatabase>((ref) {
  final database = FavoritesDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => DriftFavoritesRepository(ref.watch(favoritesDatabaseProvider)),
);

final _userIdProvider = Provider(
  (ref) => ref.watch(accountSessionProvider).whenData((user) => user?.id),
);

final _favoritesByUserProvider = StreamProvider.autoDispose
    .family<List<Favorite>, String>(
      (ref, userId) =>
          ref.watch(favoritesRepositoryProvider).watchByUser(userId),
    );

// A new account gets its own stream and its own initial loading state.
final favoritesProvider = Provider.autoDispose<AsyncValue<List<Favorite>>>((
  ref,
) {
  return switch (ref.watch(_userIdProvider)) {
    AsyncData(value: final String id) => ref.watch(
      _favoritesByUserProvider(id),
    ),
    AsyncData() => const AsyncData([]),
    AsyncError(:final error, :final stackTrace) => AsyncError(
      error,
      stackTrace,
    ),
    _ => const AsyncLoading(),
  };
});

final favoritesViewModelProvider = Provider<FavoritesViewModel>(
  FavoritesViewModel.new,
);

final class FavoritesViewModel {
  FavoritesViewModel(this._ref);
  final Ref _ref;

  Future<String> _currentUserId() async {
    final id = (await _ref.read(accountSessionProvider.future))?.id;
    if (id == null) {
      throw const RepositoryException(
        RepositoryErrorCode.unauthenticated,
        'Inicia sesión para modificar tus favoritos.',
      );
    }
    return id;
  }

  Future<void> save(Product product) async {
    if (product.status != ProductStatus.available) {
      throw const RepositoryException(
        RepositoryErrorCode.validation,
        'La publicación ya no está disponible.',
      );
    }
    final favorite = Favorite(
      userId: await _currentUserId(),
      productId: product.id,
      title: product.data.title,
      priceCentavos: product.data.priceCentavos,
      imageUrl: product.images.firstOrNull?.secureUrl,
      createdAt: DateTime.now().toUtc(),
    );
    await _ref.read(favoritesRepositoryProvider).save(favorite);
  }

  Future<void> remove(String productId) async {
    final userId = await _currentUserId();
    await _ref
        .read(favoritesRepositoryProvider)
        .remove(userId: userId, productId: productId);
  }

  /// Refreshes snapshots only after successful remote reads. Offline rows survive.
  Future<int> refresh() async {
    final userId = await _currentUserId();
    final local = _ref.read(favoritesRepositoryProvider);
    final remote = _ref.read(productRepositoryProvider);
    final rows = await local.watchByUser(userId).first;
    var removed = 0;
    for (var start = 0; start < rows.length; start += 40) {
      if (!_ref.mounted || _ref.read(_userIdProvider).asData?.value != userId) {
        return removed;
      }
      final batch = rows.skip(start).take(40);
      final products = await remote.listAvailableByIds([
        for (final row in batch) row.productId,
      ]);
      final byId = {for (final p in products) p.id: p};
      for (final favorite in batch) {
        if (!_ref.mounted ||
            _ref.read(_userIdProvider).asData?.value != userId) {
          return removed;
        }
        final product = byId[favorite.productId];
        if (product == null || product.status != ProductStatus.available) {
          await local.remove(userId: userId, productId: favorite.productId);
          removed++;
        } else {
          if (product.data.title == favorite.title &&
              product.data.priceCentavos == favorite.priceCentavos &&
              product.images.firstOrNull?.secureUrl == favorite.imageUrl) {
            continue;
          }
          await local.refreshExisting(
            Favorite(
              userId: userId,
              productId: product.id,
              title: product.data.title,
              priceCentavos: product.data.priceCentavos,
              imageUrl: product.images.firstOrNull?.secureUrl,
              createdAt: favorite.createdAt,
            ),
          );
        }
      }
    }
    return removed;
  }
}
