final class Favorite {
  const Favorite({
    required this.userId,
    required this.productId,
    required this.title,
    required this.priceCentavos,
    this.imageUrl,
    required this.createdAt,
  });

  final String userId;
  final String productId;
  final String title;
  final int priceCentavos;
  final Uri? imageUrl;
  final DateTime createdAt;
}
