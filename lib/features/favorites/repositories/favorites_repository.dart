import '../models/favorite.dart';

abstract interface class FavoritesRepository {
  Stream<List<Favorite>> watchByUser(String userId);
  Future<void> save(Favorite favorite);
  Future<void> refreshExisting(Favorite favorite);
  Future<void> remove({required String userId, required String productId});
}
