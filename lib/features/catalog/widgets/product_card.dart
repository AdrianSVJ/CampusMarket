import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../products/models/product.dart';
import 'catalog_labels.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.onPressed,
    super.key,
  });

  final Product product;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onPressed,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.small,
                AppSpace.small,
                AppSpace.small,
                0,
              ),
              child: ProductIllustration(product: product),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConditionTag(product.data.condition),
                  const SizedBox(height: AppSpace.small),
                  Text(product.data.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpace.xSmall),
                  Text(
                    formatPrice(product.data.priceCentavos),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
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
