import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../features/catalog/viewmodels/catalog_view_model.dart';
import '../../features/catalog/widgets/catalog_labels.dart';
import '../../features/catalog/widgets/product_card.dart';
import '../../shared/widgets/market_controls.dart';
import '../../shared/widgets/market_feedback.dart';
import '../../shared/widgets/market_layout.dart';
import '../router/app_routes.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final recent = ref.watch(recentProductsProvider);
    return MarketPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _HomeHero(),
          const SizedBox(height: AppSpace.section),
          Text('Productos recientes', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpace.xSmall),
          const DemoNotice(),
          const SizedBox(height: AppSpace.regular),
          recent.when(
            loading: () => const MarketLoading(),
            error: (error, stackTrace) => MarketFeedback(
              icon: Icons.error_outline,
              title: 'No pudimos mostrar los productos',
              message: 'Vuelve a intentar cargar la selección.',
              actions: [
                MarketButton(
                  label: 'Reintentar',
                  onPressed: () => ref.invalidate(recentProductsProvider),
                ),
              ],
            ),
            data: (products) => products.isEmpty
                ? const MarketFeedback(
                    icon: Icons.inventory_2_outlined,
                    title: 'Aún no hay productos',
                    message: 'Los productos recientes aparecerán aquí.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductGrid(
                        products: products,
                        onProductTap: (product) => context.goNamed(
                          AppRoute.product.name,
                          pathParameters: {'productId': product.id},
                        ),
                      ),
                      const SizedBox(height: AppSpace.large),
                      MarketButton(
                        label: 'Ver mapa de ejemplo',
                        icon: Icons.place_outlined,
                        outlined: true,
                        onPressed: () => context.goNamed(
                          AppRoute.productMap.name,
                          pathParameters: {'productId': products.first.id},
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 700;
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Compraventa universitaria',
              style: wide
                  ? theme.textTheme.displayMedium
                  : theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpace.medium),
            Text(
              'Encuentra productos nuevos y usados entre estudiantes de tu comunidad.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpace.large),
            Wrap(
              spacing: AppSpace.small,
              runSpacing: AppSpace.small,
              children: [
                MarketButton(
                  label: 'Explorar catálogo',
                  icon: Icons.arrow_forward,
                  onPressed: () => context.goNamed(AppRoute.catalog.name),
                ),
                MarketButton(
                  label: 'Mis favoritos',
                  icon: Icons.favorite_border,
                  outlined: true,
                  onPressed: () => context.goNamed(AppRoute.favorites.name),
                ),
              ],
            ),
          ],
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppLayout.radius),
          ),
          child: Padding(
            padding: EdgeInsets.all(wide ? AppSpace.section : AppSpace.large),
            child: wide
                ? Row(
                    children: [
                      Expanded(flex: 3, child: content),
                      Expanded(
                        child: ExcludeSemantics(
                          child: Icon(
                            Icons.storefront_outlined,
                            size: 104,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ],
                  )
                : content,
          ),
        );
      },
    );
  }
}
