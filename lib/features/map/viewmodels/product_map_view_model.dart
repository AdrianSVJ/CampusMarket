import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/repository_providers.dart';
import '../../../shared/models/repository_exception.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../catalog/models/catalog_query.dart';
import '../../catalog/viewmodels/catalog_view_model.dart';
import '../../products/models/product.dart';

const mapPageSize = 50;

final availableMapProductsProvider = FutureProvider.autoDispose
    .family<List<Product>, int>((ref, page) async {
      final user = ref.watch(accountSessionProvider).requireValue;
      if (user == null) {
        throw const RepositoryException(
          RepositoryErrorCode.unauthenticated,
          'Inicia sesión con Supabase configurado para ver las publicaciones disponibles.',
        );
      }
      return ref
          .watch(productRepositoryProvider)
          .listAvailable(
            CatalogQuery(offset: page * mapPageSize, limit: mapPageSize),
          );
    }, retry: (_, _) => null);

// Keep the existing catalog examples reachable by their local identifiers.
final mapProductProvider = FutureProvider.autoDispose.family<Product?, String>((
  ref,
  id,
) async {
  final example = ref.watch(previewProductProvider(id));
  if (example != null) return example;
  if (ref.watch(accountSessionProvider).requireValue == null) return null;
  final product = await ref.watch(productRepositoryProvider).getById(id);
  return product?.status == ProductStatus.available ? product : null;
}, retry: (_, _) => null);
