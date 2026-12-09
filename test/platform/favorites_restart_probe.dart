import 'package:campus_market/core/database/favorites_database.dart'
    show FavoritesDatabase;
import 'package:campus_market/features/favorites/models/favorite.dart';
import 'package:campus_market/features/favorites/repositories/drift_favorites_repository.dart';
import 'package:flutter/widgets.dart';

// Launch twice in the same app sandbox or browser origin. Only this fixture's
// account and product are touched. The second launch verifies and removes it.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = FavoritesDatabase();
  final repository = DriftFavoritesRepository(database);
  const account = '00000000-0000-4000-8000-000000000091';
  const product = '00000000-0000-4000-8000-000000000092';
  final created = DateTime.utc(2026, 12, 7, 0, 0, 0, 123);
  late String message;
  try {
    final favorites = await repository.watchByUser(account).first;
    if (favorites.isEmpty) {
      await repository.save(
        Favorite(
          userId: account,
          productId: product,
          title: 'Libro de prueba',
          priceCentavos: 1250,
          createdAt: created,
        ),
      );
      message = 'Favorito de prueba guardado. Reinicia o recarga.';
    } else {
      final row = favorites.single;
      if (row.productId != product ||
          row.createdAt != created ||
          row.priceCentavos != 1250 ||
          row.title != 'Libro de prueba') {
        throw StateError('La instantánea recuperada es diferente.');
      }
      await repository.remove(userId: account, productId: product);
      message = 'Persistencia verificada. Favorito de prueba eliminado.';
    }
  } catch (error) {
    message = 'Falló la prueba de persistencia. $error';
  } finally {
    await database.close();
  }
  debugPrint(message);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text(message)),
    ),
  );
}
