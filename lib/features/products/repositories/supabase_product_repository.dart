import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_access.dart';
import '../../../shared/models/pickup_location.dart';
import '../../../shared/models/repository_exception.dart';
import '../../catalog/models/catalog_query.dart';
import '../models/product.dart';
import 'product_repository.dart';
import 'supabase_product_images.dart';

final class SupabaseProductRepository implements ProductRepository {
  const SupabaseProductRepository(this.client);
  final SupabaseClient client;
  static const _columns = '*,product_images(*)';

  static Product _product(Map<String, dynamic> row) {
    final images =
        (row['product_images'] as List)
            .cast<Map<String, dynamic>>()
            .map(productImageFromRow)
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return Product(
      id: row['id'],
      sellerId: row['seller_id'],
      data: ProductDraft(
        categoryId: row['category_id'],
        title: row['title'],
        description: row['description'],
        priceCentavos: ((row['price'] as num) * 100).round(),
        condition: ProductCondition.values.byName(
          row['condition'] == 'new' ? 'newItem' : row['condition'],
        ),
        contactPhone: row['contact_phone'],
        contactPhoneConsent: row['contact_phone_consent'],
        pickupLocation: PickupLocation(
          latitude: (row['latitude'] as num).toDouble(),
          longitude: (row['longitude'] as num).toDouble(),
          name: row['pickup_location_name'],
        ),
      ),
      status: ProductStatus.values.byName(row['status']),
      images: images,
      createdAt: DateTime.parse(row['created_at']).toUtc(),
      updatedAt: DateTime.parse(row['updated_at']).toUtc(),
    );
  }

  static String _price(int cents) =>
      '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';

  static Map<String, dynamic> _fields(ProductDraft draft) {
    if (!draft.contactPhoneConsent ||
        draft.priceCentavos < 1 ||
        draft.priceCentavos > 999999999999) {
      throw const RepositoryException(
        RepositoryErrorCode.validation,
        'Revisa el precio y autoriza el teléfono de contacto.',
      );
    }
    return {
      'category_id': draft.categoryId,
      'title': draft.title.trim(),
      'description': draft.description.trim(),
      'price': _price(draft.priceCentavos),
      'condition': draft.condition.databaseValue,
      'contact_phone': draft.contactPhone.trim(),
      'contact_phone_consent': draft.contactPhoneConsent,
      'latitude': draft.pickupLocation.latitude,
      'longitude': draft.pickupLocation.longitude,
      'pickup_location_name': draft.pickupLocation.name.trim(),
    };
  }

  static void _validatePage(int offset, int limit) {
    if (offset < 0 || limit < 1 || limit > 100) {
      throw const RepositoryException(
        RepositoryErrorCode.validation,
        'La página solicitada no es válida.',
      );
    }
  }

  @override
  Future<List<Product>> listAvailable(CatalogQuery query) =>
      withSession(client, (_) async {
        _validatePage(query.offset, query.limit);
        final min = query.minPriceCentavos;
        final max = query.maxPriceCentavos;
        if ((min != null && min < 0) || (max != null && max < (min ?? 0))) {
          throw const RepositoryException(
            RepositoryErrorCode.validation,
            'Revisa el intervalo de precios.',
          );
        }
        var request = client.rpc(
          'search_available_products',
          params: {'search_term': query.search.trim()},
        );
        if (query.categoryId case final category?) {
          request = request.eq('category_id', category);
        }
        if (query.condition case final condition?) {
          request = request.eq('condition', condition.databaseValue);
        }
        if (min != null) request = request.gte('price', _price(min));
        if (max != null) request = request.lte('price', _price(max));
        final rows = await request
            .select(_columns)
            .order(
              query.sort == CatalogSort.newest ? 'created_at' : 'price',
              ascending: query.sort == CatalogSort.priceAscending,
            )
            .order('id', ascending: true)
            .range(query.offset, query.offset + query.limit - 1);
        return rows.map(_product).toList(growable: false);
      });

  @override
  Future<List<Product>> listAvailableByIds(List<String> ids) =>
      withSession(client, (_) async {
        if (ids.isEmpty) return const <Product>[];
        _validatePage(0, ids.length);
        final rows = await client
            .from('products')
            .select(_columns)
            .eq('status', 'available')
            .eq('contact_phone_consent', true)
            .inFilter('id', ids);
        return rows.map(_product).toList(growable: false);
      });

  @override
  Future<Product?> getById(String productId) => withSession(client, (_) async {
    final row = await client
        .from('products')
        .select(_columns)
        .eq('id', productId)
        .maybeSingle();
    return row == null ? null : _product(row);
  });

  @override
  Future<List<Product>> listMine({int offset = 0, int limit = 20}) =>
      withSession(client, (id) async {
        _validatePage(offset, limit);
        final rows = await client
            .from('products')
            .select(_columns)
            .eq('seller_id', id)
            .order('created_at')
            .order('id', ascending: true)
            .range(offset, offset + limit - 1);
        return rows.map(_product).toList(growable: false);
      });

  @override
  Future<Product> create(ProductDraft draft) =>
      withSession(client, (owner) async {
        final table = client.from('products');
        final requestId = draft.clientRequestId;
        final fields = _fields(draft);
        if (requestId == null) {
          return _product(await table.insert(fields).select(_columns).single());
        }
        final inserted = await table
            .upsert(
              {...fields, 'client_request_id': requestId},
              onConflict: 'seller_id,client_request_id',
              ignoreDuplicates: true,
            )
            .select(_columns);
        if (inserted.isNotEmpty) return _product(inserted.single);
        final row = await table
            .select('id')
            .eq('seller_id', owner)
            .eq('client_request_id', requestId)
            .single();
        return update(row['id'], draft);
      });

  @override
  Future<Product> update(String productId, ProductDraft draft) => withSession(
    client,
    (id) async => _product(
      await client
          .from('products')
          .update(_fields(draft))
          .eq('id', productId)
          .eq('seller_id', id)
          .select(_columns)
          .single(),
    ),
  );

  @override
  Future<Product> setStatus(String productId, ProductStatus status) =>
      withSession(
        client,
        (_) async => _product(
          await client
              .rpc(
                'set_my_product_status',
                params: {'product_id': productId, 'next_status': status.name},
              )
              .select(_columns)
              .single(),
        ),
      );

  @override
  Future<void> delete(String productId) => withSession(client, (_) async {
    await client.rpc('delete_my_product', params: {'product_id': productId});
  });
}
