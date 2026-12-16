@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';

import 'package:campus_market/core/database/favorites_database.dart'
    show FavoritesDatabase;
import 'package:campus_market/features/favorites/models/favorite.dart';
import 'package:campus_market/features/favorites/repositories/drift_favorites_repository.dart';
import 'package:campus_market/shared/models/repository_exception.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const userA = '00000000-0000-4000-8000-000000000001';
const userB = '00000000-0000-4000-8000-000000000002';
const productId = '00000000-0000-4000-8000-000000000003';
final firstSave = DateTime.utc(2026, 12, 7, 9, 0, 0, 10);

Favorite snapshot({
  String user = userA,
  String product = productId,
  String title = 'Libro',
  DateTime? at,
  int price = 1250,
  Uri? image,
}) => Favorite(
  userId: user,
  productId: product,
  title: title,
  priceCentavos: price,
  createdAt: at ?? firstSave,
  imageUrl: image,
);

void main() {
  group('Operaciones locales', () {
    late FavoritesDatabase db;
    late DriftFavoritesRepository repository;
    setUp(() {
      db = FavoritesDatabase(NativeDatabase.memory());
      repository = DriftFavoritesRepository(db);
    });
    tearDown(() => db.close());

    test('observa inserción, refresco y eliminación sin duplicar ni cambiar la fecha', () async {
      final changes = StreamIterator(repository.watchByUser(userA));
      addTearDown(changes.cancel);
      await changes.moveNext();
      expect(changes.current, isEmpty);
      await repository.save(
        snapshot(image: Uri.https('example.org', '/foto.jpg')),
      );
      await changes.moveNext();
      expect(changes.current.single.imageUrl?.path, '/foto.jpg');
      await repository.save(
        snapshot(
          at: firstSave.add(const Duration(days: 1)),
          title: 'Álgebra',
          price: 1400,
        ),
      );
      await changes.moveNext();
      final saved = changes.current.single;
      expect(saved.createdAt, firstSave);
      expect(saved.title, 'Álgebra');
      expect(saved.priceCentavos, 1400);
      expect(saved.imageUrl, isNull);
      await repository.remove(userId: userA, productId: productId);
      await changes.moveNext();
      expect(changes.current, isEmpty);
      await repository.remove(userId: userA, productId: productId);
    });

    test('un refresco tardío no restaura un favorito eliminado ni cambia uno nuevo', () async {
      await repository.save(snapshot());
      await repository.remove(userId: userA, productId: productId);
      await repository.refreshExisting(snapshot(price: 2600));
      expect(await repository.watchByUser(userA).first, isEmpty);
      await repository.save(
        snapshot(at: firstSave.add(const Duration(seconds: 1))),
      );
      await repository.refreshExisting(snapshot(price: 2600));
      expect(
        (await repository.watchByUser(userA).first).single.priceCentavos,
        1250,
      );
    });

    test('aísla usuarios y ordena por fecha y producto', () async {
      await Future.wait([
        repository.save(snapshot()),
        repository.save(snapshot()),
        repository.save(snapshot(user: userB)),
        repository.save(
          snapshot(product: '00000000-0000-4000-8000-000000000004'),
        ),
        repository.save(
          snapshot(
            product: '00000000-0000-4000-8000-000000000005',
            at: firstSave.add(const Duration(microseconds: 1)),
          ),
        ),
      ]);
      final a = await repository.watchByUser(userA).first;
      expect(a.map((f) => f.productId.substring(35)), ['5', '3', '4']);
      await repository.remove(userId: userA, productId: productId);
      expect(
        (await repository.watchByUser(userB).first).single.productId,
        productId,
      );
      expect(await repository.watchByUser(userA).first, hasLength(2));
    });

    test('rechaza instantáneas inválidas sin escribir', () async {
      for (final invalid in [
        snapshot(price: 0),
        snapshot(image: Uri.parse('http://example.org/foto')),
      ]) {
        await expectLater(
          repository.save(invalid),
          throwsA(isA<RepositoryException>()),
        );
      }
      expect(await repository.watchByUser(userA).first, isEmpty);
    });
  });

  test('reabre el mismo archivo SQLite y recupera la instantánea', () async {
    final directory = await Directory.systemTemp.createTemp(
      'campus_favorites_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/favorites.sqlite');
    final writer = FavoritesDatabase(NativeDatabase(file));
    try {
      await DriftFavoritesRepository(writer).save(snapshot());
    } finally {
      await writer.close();
    }
    final reader = FavoritesDatabase(NativeDatabase(file));
    addTearDown(reader.close);
    expect(
      await reader
          .customSelect('PRAGMA user_version')
          .getSingle()
          .then((row) => row.read<int>('user_version')),
      1,
    );
    final saved = (await DriftFavoritesRepository(
      reader,
    ).watchByUser(userA).first).single;
    expect(
      [saved.productId, saved.title, saved.priceCentavos, saved.createdAt],
      [productId, 'Libro', 1250, firstSave],
    );
  });
}
