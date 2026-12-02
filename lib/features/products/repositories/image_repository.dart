import 'dart:typed_data';

import '../models/product_image.dart';

abstract interface class ImageRepository {
  Future<ProductImage> upload({
    required String productId,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
    required int sortOrder,
  });

  Future<void> delete({required String productId, required String imageId});
}
