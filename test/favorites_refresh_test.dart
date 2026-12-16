@TestOn('vm')
library;

import 'dart:async';

import 'package:campus_market/core/config/repository_providers.dart';
import 'package:campus_market/core/database/favorites_database.dart'
    show FavoritesDatabase;
import 'package:campus_market/features/auth/models/auth_user.dart';
import 'package:campus_market/features/auth/repositories/auth_repository.dart';
import 'package:campus_market/features/favorites/models/favorite.dart';
import 'package:campus_market/features/favorites/viewmodels/favorites_view_model.dart';
import 'package:campus_market/features/products/models/product.dart';
import 'package:campus_market/features/products/repositories/product_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/catalog_fixture.dart';
import 'support/catalog_overrides.dart';

class _Remote extends Fake implements ProductRepository {
  Product? product;
  Object? error;
  Completer<Product?>? pending;
  final started = Completer<void>();
  final batches = <List<String>>[];
  @override
  Future<List<Product>> listAvailableByIds(List<String> ids) async {
    batches.add(ids);
    if (!started.isCompleted) started.complete();
    if (error != null) throw error!;
    return [?(pending == null ? product : await pending!.future)];
  }
}

class _Session implements AuthSessionReader {
  final changes = StreamController<AuthUser?>.broadcast();
  @override
  Stream<AuthUser?> watchUser() => changes.stream;
}

void main() {
  test(
    'Refresco usa SQLite, actualiza centavos y conserva datos sin conexión',
    () async {
      final db = FavoritesDatabase(NativeDatabase.memory());
      final remote = _Remote()
        ..product = await CatalogFixture().getById('libro');
      final container = ProviderContainer(
        overrides: [
          favoritesDatabaseProvider.overrideWithValue(db),
          authSessionRepositoryProvider.overrideWithValue(
            const FixtureSession(),
          ),
          productRepositoryProvider.overrideWithValue(remote),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });
      container.listen(favoritesProvider, (_, _) {});
      final local = container.read(favoritesRepositoryProvider);
      final date = DateTime.utc(2026);
      await local.save(
        Favorite(
          userId: 'buyer',
          productId: 'libro',
          title: 'Anterior',
          priceCentavos: 1,
          createdAt: date,
        ),
      );
      final vm = container.read(favoritesViewModelProvider);
      expect(await vm.refresh(), 0);
      expect(remote.batches.single, ['libro']);
      var rows = await local.watchByUser('buyer').first;
      expect(rows.single.priceCentavos, 6000);
      expect(rows.single.createdAt, date);
      remote.error = StateError('offline');
      await expectLater(vm.refresh(), throwsStateError);
      expect((await local.watchByUser('buyer').first).length, 1);
      remote.error = null;
      remote.product = null;
      for (var i = 0; i < 40; i++) {
        await local.save(
          Favorite(
            userId: 'buyer',
            productId: 'other-$i',
            title: 'Ejemplo',
            priceCentavos: 1,
            createdAt: date,
          ),
        );
      }
      remote.batches.clear();
      expect(await vm.refresh(), 41);
      expect(remote.batches.map((b) => b.length), [40, 1]);
      expect(await local.watchByUser('buyer').first, isEmpty);
    },
  );
  test('Un refresco tardío no escribe después de cambiar de cuenta', () async {
    final db = FavoritesDatabase(NativeDatabase.memory());
    final session = _Session();
    final remote = _Remote()..pending = Completer<Product?>();
    final container = ProviderContainer(
      overrides: [
        favoritesDatabaseProvider.overrideWithValue(db),
        authSessionRepositoryProvider.overrideWithValue(session),
        productRepositoryProvider.overrideWithValue(remote),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await session.changes.close();
      await db.close();
    });
    container.listen(favoritesProvider, (_, _) {});
    final local = container.read(favoritesRepositoryProvider);
    await local.save(
      Favorite(
        userId: 'a',
        productId: 'libro',
        title: 'Conservar',
        priceCentavos: 100,
        createdAt: DateTime.utc(2026),
      ),
    );
    session.changes.add(const AuthUser(id: 'a', email: ''));
    await Future<void>.delayed(Duration.zero);
    final refresh = container.read(favoritesViewModelProvider).refresh();
    await remote.started.future;
    session.changes.add(const AuthUser(id: 'b', email: ''));
    await Future<void>.delayed(Duration.zero);
    remote.pending!.complete(null);
    await refresh;
    expect((await local.watchByUser('a').first).single.title, 'Conservar');
    expect(await local.watchByUser('b').first, isEmpty);
  });
}
