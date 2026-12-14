import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_access.dart';
import '../../../shared/models/repository_exception.dart';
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

final class SupabaseProductImages implements ImageRepository {
  const SupabaseProductImages(this.client);
  final SupabaseClient client;

  Future<dynamic> _invoke(Map<String, String> query, [Uint8List? bytes]) =>
      withSession(client, (_) async {
        try {
          final result = await client.functions.invoke(
            'product-media',
            queryParameters: query,
            body: bytes,
          );
          return result.data;
        } on FunctionException catch (e) {
          final (code, message) = switch (e.status) {
            401 => (
              RepositoryErrorCode.unauthenticated,
              'Inicia sesión nuevamente.',
            ),
            403 => (
              RepositoryErrorCode.forbidden,
              'Solo el vendedor puede cambiar las fotos.',
            ),
            409 => (
              RepositoryErrorCode.conflict,
              'Hay otra foto o una carga en curso en esa posición. Revisa la publicación.',
            ),
            413 || 422 => (
              RepositoryErrorCode.validation,
              'Usa una foto JPEG, PNG o WebP de hasta 5 MB.',
            ),
            429 => (
              RepositoryErrorCode.unavailable,
              'Espera un minuto antes de reintentar.',
            ),
            _ => (
              RepositoryErrorCode.unavailable,
              'No se completó la operación de imagen. Puedes reintentar.',
            ),
          };
          throw RepositoryException(code, message);
        }
      });

  @override
  Future<ProductImage> upload({
    required String productId,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    required int sortOrder,
  }) async => productImageFromRow(
    await _invoke({
      'action': 'upload',
      'product': productId,
      'slot': '$sortOrder',
    }, bytes),
  );
  @override
  Future<void> delete({
    required String productId,
    required String imageId,
  }) async {
    await _invoke({'action': 'delete', 'product': productId, 'image': imageId});
  }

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
