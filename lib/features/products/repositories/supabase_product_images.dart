import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_access.dart';
import '../models/product_image.dart';
import 'image_repository.dart';

ProductImage productImageFromRow(Map<String, dynamic> row) => ProductImage(
  id: row['id'],
  productId: row['product_id'],
  cloudinaryPublicId: row['cloudinary_public_id'],
  secureUrl: Uri.parse(row['secure_url']),
  sortOrder: row['sort_order'],
  createdAt: DateTime.parse(row['created_at']).toUtc(),
);

final class SupabaseProductImages implements ProductImageReader {
  const SupabaseProductImages(this.client);
  final SupabaseClient client;

  @override
  Future<List<ProductImage>> listForProduct(String productId) =>
      withSession(client, (_) async {
        final rows = await client
            .from('product_images')
            .select()
            .eq('product_id', productId)
            .order('sort_order', ascending: true);
        return rows.map(productImageFromRow).toList(growable: false);
      });
}
