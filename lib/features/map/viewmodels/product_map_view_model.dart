import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/repository_providers.dart';
import '../../../core/config/data_revision.dart';
import '../../../shared/models/repository_exception.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../catalog/models/catalog_query.dart';
import '../../catalog/viewmodels/catalog_view_model.dart';
import '../../products/models/product.dart';

const mapPageSize = 50;

final availableMapProductsProvider = FutureProvider.autoDispose
    .family<List<Product>, int>((ref, page) async {
      ref.watch(productRevisionProvider);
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

final mapProductProvider = FutureProvider.autoDispose.family<Product?, String>((
  ref,
  id,
) async {
  final product = await ref.watch(productDetailProvider(id).future);
  return product?.status == ProductStatus.available ? product : null;
}, retry: (_, _) => null);
