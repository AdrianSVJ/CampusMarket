import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/catalog_view_model.dart';

import '../../../core/theme/app_theme.dart';
import '../../products/models/product.dart';
import '../../favorites/widgets/favorite_button.dart';
import 'catalog_labels.dart';

class ProductCard extends ConsumerWidget {
  const ProductCard({
    required this.product,
    required this.onPressed,
    super.key,
  });

  final Product product;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref
        .watch(catalogCategoriesProvider)
        .asData
        ?.value
        .where((c) => c.id == product.data.categoryId)
        .firstOrNull;
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onPressed,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ProductIllustration(product: product),
                Positioned(
                  right: 6,
                  top: 6,
                  child: Material(
                    color: theme.colorScheme.surface,
                    shape: const CircleBorder(),
                    child: FavoriteButton(product: product),
                  ),
                ),
                Positioned(
                  left: AppSpace.small,
                  bottom: AppSpace.small,
                  child: ConditionTag(product.data.condition),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category != null)
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  Text(
                    product.data.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpace.xSmall),
                  Text(
                    formatPrice(product.data.priceCentavos),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductIllustration extends StatelessWidget {
  const ProductIllustration({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (product.images.isNotEmpty) {
      return AspectRatio(
        aspectRatio: 1.65,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpace.medium),
          child: Image.network(
            product.images.first.secureUrl.toString(),
            fit: BoxFit.cover,
            semanticLabel: product.data.title,
            loadingBuilder: (_, child, progress) => progress == null
                ? child
                : const Center(child: CircularProgressIndicator()),
            errorBuilder: (_, _, _) =>
                const Center(child: Icon(Icons.broken_image_outlined)),
          ),
        ),
      );
    }
    final (icon, background, foreground) = switch (product.data.categoryId) {
      1 => (
        Icons.devices_other_outlined,
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      2 => (
        Icons.menu_book_outlined,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      3 => (
        Icons.backpack_outlined,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      _ => (
        Icons.calculate_outlined,
        colors.surfaceContainerHigh,
        colors.onSurfaceVariant,
      ),
    };

    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 1.65,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppSpace.medium),
          ),
          child: Icon(icon, size: 44, color: foreground),
        ),
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    required this.products,
    required this.onProductTap,
    super.key,
  });

  final List<Product> products;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const gap = AppSpace.medium;
        final columns = switch (width) {
          >= 790 => 4,
          >= 520 => 3,
          >= 314 => 2,
          _ => 1,
        };
        final cardWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final product in products)
              SizedBox(
                width: cardWidth,
                child: ProductCard(
                  product: product,
                  onPressed: () => onProductTap(product),
                ),
              ),
          ],
        );
      },
    );
  }
}
