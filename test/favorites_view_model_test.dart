@TestOn('vm')
library;

import 'dart:async';

import 'package:campus_market/core/config/repository_providers.dart';
import 'package:campus_market/core/database/favorites_database.dart'
    show FavoritesDatabase;
import 'package:campus_market/features/auth/models/auth_user.dart';
import 'package:campus_market/features/auth/repositories/auth_repository.dart';
import 'package:campus_market/features/favorites/viewmodels/favorites_view_model.dart';
import 'package:campus_market/features/products/models/product.dart';
import 'package:campus_market/shared/models/pickup_location.dart';
import 'package:campus_market/shared/models/repository_exception.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestSession implements AuthSessionReader {
  final changes = StreamController<AuthUser?>();
  @override
  Stream<AuthUser?> watchUser() => changes.stream;
}

void main() {
  test(
    'el ViewModel cambia de cuenta y deja de permitir acciones al salir',
    () async {
      final session = _TestSession();
      final db = FavoritesDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          favoritesDatabaseProvider.overrideWithValue(db),
          authSessionRepositoryProvider.overrideWithValue(session),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await session.changes.close();
        await db.close();
      });
      final states = StreamController<List<String>>();
      container.listen(favoritesProvider, (_, state) {
        if (state.asData case final data?) {
          states.add(data.value.map((item) => item.userId).toList());
        }
      });
      final data = StreamIterator(states.stream);
      addTearDown(() async {
        await data.cancel();
        await states.close();
      });
      final viewModel = container.read(favoritesViewModelProvider);
      final product = Product(
        id: 'producto',
        sellerId: 'vendedor',
        data: const ProductDraft(
          categoryId: 1,
          title: 'Libro',
          description: '',
          priceCentavos: 1500,
          condition: ProductCondition.used,
          contactPhone: '',
          pickupLocation: PickupLocation(
            latitude: 0,
            longitude: 0,
            name: 'Entrada',
          ),
        ),
        status: ProductStatus.available,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      );
      session.changes.add(const AuthUser(id: 'a', email: ''));
      await data.moveNext();
      expect(data.current, isEmpty);
      await viewModel.save(product);
      await data.moveNext();
      expect(data.current, ['a']);
      session.changes.add(const AuthUser(id: 'b', email: ''));
      await data.moveNext();
      expect(data.current, isEmpty);
      await viewModel.save(product);
      await data.moveNext();
      expect(data.current, ['b']);
      await viewModel.remove(product.id);
      await data.moveNext();
      expect(data.current, isEmpty);
      session.changes.add(const AuthUser(id: 'a', email: ''));
      await data.moveNext();
      expect(data.current, ['a']);
      session.changes.add(null);
      await data.moveNext();
      expect(data.current, isEmpty);
      await expectLater(
        viewModel.save(product),
        throwsA(
          isA<RepositoryException>().having(
            (e) => e.code,
            'código',
            RepositoryErrorCode.unauthenticated,
          ),
        ),
      );
    },
  );
}
