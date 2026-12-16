import 'package:drift/drift.dart' show Value, BooleanExpressionOperators;

import '../../../core/database/favorites_database.dart' as db;
import '../../../shared/models/repository_exception.dart';
import '../models/favorite.dart';
import 'favorites_repository.dart';

final class DriftFavoritesRepository implements FavoritesRepository {
  const DriftFavoritesRepository(this.database);

  final db.FavoritesDatabase database;

  @override
  Stream<List<Favorite>> watchByUser(String userId) => database
      .favoritesByUser(userId)
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            Favorite(
              userId: row.userId,
              productId: row.productId,
              title: row.title,
              priceCentavos: row.price,
              imageUrl: row.imageUrl == null ? null : Uri.parse(row.imageUrl!),
              createdAt: DateTime.fromMicrosecondsSinceEpoch(
                row.createdAt,
                isUtc: true,
              ),
            ),
        ],
      )
      .handleError((Object error) => throw _storageError(error));

  void _validate(Favorite favorite) {
    final image = favorite.imageUrl;
    if (favorite.userId.trim().isEmpty ||
        favorite.productId.trim().isEmpty ||
        favorite.title.trim().isEmpty ||
        favorite.priceCentavos < 1 ||
        favorite.priceCentavos > 999999999999 ||
        (image != null &&
            (image.scheme != 'https' ||
                image.host.isEmpty ||
                image.userInfo.isNotEmpty))) {
      throw const RepositoryException(
        RepositoryErrorCode.validation,
        'Revisa los datos del producto antes de guardarlo en favoritos.',
      );
    }
  }

  @override
  Future<void> refreshExisting(Favorite favorite) async {
    _validate(favorite);
    try {
      // A concurrent removal must win over a late network response.
      await (database.update(database.favorites)..where(
            (row) =>
                row.userId.equals(favorite.userId) &
                row.productId.equals(favorite.productId) &
                row.createdAt.equals(favorite.createdAt.microsecondsSinceEpoch),
          ))
          .write(
            db.FavoritesCompanion(
              title: Value(favorite.title),
              price: Value(favorite.priceCentavos),
              imageUrl: Value(favorite.imageUrl?.toString()),
            ),
          );
    } catch (error) {
      throw _storageError(error);
    }
  }

  @override
  Future<void> save(Favorite favorite) async {
    _validate(favorite);
    try {
      await database.saveFavorite(
        favorite.userId,
        favorite.productId,
        favorite.title,
        favorite.priceCentavos,
        favorite.imageUrl?.toString(),
        favorite.createdAt.microsecondsSinceEpoch,
      );
    } catch (error) {
      throw _storageError(error);
    }
  }

  @override
  Future<void> remove({
    required String userId,
    required String productId,
  }) async {
    try {
      await database.removeFavorite(userId, productId);
    } catch (error) {
      throw _storageError(error);
    }
  }

  RepositoryException _storageError(Object error) =>
      error is RepositoryException
      ? error
      : const RepositoryException(
          RepositoryErrorCode.unavailable,
          'No se pudo acceder a los favoritos guardados en este dispositivo.',
        );
}
