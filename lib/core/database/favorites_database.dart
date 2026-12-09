import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../shared/models/repository_exception.dart';

part 'favorites_database.g.dart';

@DriftDatabase(include: {'favorites.drift'})
class FavoritesDatabase extends _$FavoritesDatabase {
  FavoritesDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'campus_market_favorites',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
                onResult: (result) {
                  if (result.chosenImplementation.storageApi == null) {
                    unawaited(result.resolvedExecutor.close());
                    throw const RepositoryException(
                      RepositoryErrorCode.unavailable,
                      'Habilita el almacenamiento del navegador para guardar favoritos.',
                    );
                  }
                },
              ),
            ),
      );

  @override
  int get schemaVersion => 1;
}
