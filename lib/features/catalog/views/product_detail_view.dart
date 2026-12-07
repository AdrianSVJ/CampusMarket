import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/market_controls.dart';
import '../../../shared/widgets/market_feedback.dart';
import '../../../shared/widgets/market_layout.dart';
import '../../../shared/widgets/section_scaffold.dart';
import '../viewmodels/catalog_view_model.dart';
import '../widgets/catalog_labels.dart';
import '../widgets/product_card.dart';

class ProductDetailView extends ConsumerWidget {
  const ProductDetailView({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(previewProductProvider(productId));
    if (product == null) {
      return MarketPage(
        child: MarketFeedback(
          icon: Icons.inventory_2_outlined,
          title: 'Producto no disponible',
          message: 'Esta publicación no está en el catálogo de demostración.',
          actions: [
            MarketButton(
              label: 'Ir al catálogo',
              onPressed: () => context.goNamed(AppRoute.catalog.name),
            ),
          ],
        ),
      );
    }
    final theme = Theme.of(context);
    final category = ref
        .watch(catalogCategoriesProvider)
        .where((category) => category.id == product.data.categoryId)
        .firstOrNull;
    final parameters = {'productId': productId};
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DemoNotice(),
        const SizedBox(height: AppSpace.regular),
        Text(product.data.title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppSpace.small),
        Text(
          formatPrice(product.data.priceCentavos),
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: AppSpace.medium),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpace.small,
          runSpacing: AppSpace.small,
          children: [
            ConditionTag(product.data.condition),
            if (category != null) Text(category.name),
          ],
        ),
        const SizedBox(height: AppSpace.large),
        Text('Descripción', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpace.xSmall),
        Text(product.data.description, style: theme.textTheme.bodyLarge),
        const SizedBox(height: AppSpace.large),
        Wrap(
          spacing: AppSpace.small,
          runSpacing: AppSpace.small,
          children: [
            MarketButton(
              label: 'Ver punto de encuentro',
              icon: Icons.place_outlined,
              onPressed: () => context.goNamed(
                AppRoute.productMap.name,
                pathParameters: parameters,
              ),
            ),
            MarketButton(
              label: 'Vista de edición',
              outlined: true,
              onPressed: () => context.goNamed(
                AppRoute.editProduct.name,
                pathParameters: parameters,
              ),
            ),
          ],
        ),
      ],
    );
    final illustration = ProductIllustration(product: product);
    return MarketPage(
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 720) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: illustration),
                const SizedBox(width: AppSpace.xLarge),
                Expanded(child: info),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              illustration,
              const SizedBox(height: AppSpace.large),
              info,
            ],
          );
        },
      ),
    );
  }
}

class ProductMapPreview extends ConsumerWidget {
  const ProductMapPreview({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(previewProductProvider(productId));
    return SectionScaffold(
      title: 'Mapa',
      icon: Icons.place_outlined,
      message: product == null
          ? 'El punto de encuentro de esta publicación no está disponible.'
          : product.data.pickupLocation.name,
      actions: [
        MarketButton(
          label: 'Ver catálogo',
          outlined: true,
          onPressed: () => context.goNamed(AppRoute.catalog.name),
        ),
      ],
    );
  }
}
