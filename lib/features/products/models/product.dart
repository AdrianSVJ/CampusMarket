import '../../../shared/models/pickup_location.dart';
import 'product_image.dart';

enum ProductCondition {
  newItem('new'),
  used('used');

  const ProductCondition(this.databaseValue);

  final String databaseValue;
}

enum ProductStatus { available, sold, inactive }

final class Product {
  Product({
    required this.id,
    required this.sellerId,
    required this.data,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    Iterable<ProductImage> images = const [],
  }) : images = List.unmodifiable(images);

  final String id;
  final String sellerId;
  final ProductDraft data;
  final ProductStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ProductImage> images;
}

final class ProductDraft {
  const ProductDraft({
    required this.categoryId,
    required this.title,
    required this.description,
    required this.priceCentavos,
    required this.condition,
    required this.contactPhone,
    this.contactPhoneConsent = false,
    this.clientRequestId,
    required this.pickupLocation,
  });

  final int categoryId;
  final String title;
  final String description;
  final int priceCentavos;
  final ProductCondition condition;
  final String contactPhone;
  final bool contactPhoneConsent;
  final String? clientRequestId;
  final PickupLocation pickupLocation;
}
