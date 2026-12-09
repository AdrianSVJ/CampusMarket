import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/repository_providers.dart';
import '../../../core/database/favorites_database.dart' show FavoritesDatabase;
import '../../../shared/models/repository_exception.dart';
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

final _userIdProvider = StreamProvider<String?>(
  (ref) => ref
      .watch(authSessionRepositoryProvider)
      .watchUser()
      .map((user) => user?.id)
      .distinct(),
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
    final id = await _ref.read(_userIdProvider.future);
    if (id == null) {
      throw const RepositoryException(
        RepositoryErrorCode.unauthenticated,
        'Inicia sesión para modificar tus favoritos.',
      );
    }
    return id;
  }

  Future<void> save(Product product) async {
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
}
