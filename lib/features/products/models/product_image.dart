final class ProductImage {
  const ProductImage({
    required this.id,
    required this.productId,
    required this.cloudinaryPublicId,
    required this.secureUrl,
    required this.sortOrder,
    required this.createdAt,
  });

  final String id;
  final String productId;
  final String cloudinaryPublicId;
  final Uri secureUrl;
  final int sortOrder;
  final DateTime createdAt;
}
