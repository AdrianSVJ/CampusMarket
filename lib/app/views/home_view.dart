import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../features/catalog/viewmodels/catalog_view_model.dart';
import '../../features/auth/viewmodels/account_view_model.dart';
import '../../features/catalog/widgets/product_card.dart';
import '../../shared/widgets/market_controls.dart';
import '../../shared/widgets/market_feedback.dart';
import '../../shared/widgets/market_layout.dart';
import '../router/app_routes.dart';
import 'welcome_view.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(accountSessionProvider);
    if (session.isLoading) {
      return const MarketPage(child: MarketLoading());
    }
    if (session.asData?.value == null) return const WelcomeView();
    final theme = Theme.of(context);
    final recent = ref.watch(recentProductsProvider);
    return MarketPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _HomeHero(),
          const SizedBox(height: AppSpace.section),
          Text('Productos recientes', style: theme.textTheme.headlineMedium),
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
                : ProductGrid(
                    products: products,
                    onProductTap: (product) => context.pushNamed(
                      AppRoute.product.name,
                      pathParameters: {'productId': product.id},
                    ),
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
    final photo = Image.asset(
      'assets/images/campus-still-life.jpg',
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 700;
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Compraventa universitaria',
              style:
                  (wide
                          ? theme.textTheme.displayMedium
                          : theme.textTheme.headlineMedium)
                      ?.copyWith(color: colors.onPrimaryContainer),
            ),
            const SizedBox(height: AppSpace.medium),
            Text(
              'Compra y vende libros, tecnología y más con estudiantes de tu comunidad.',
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
                  label: 'Mapa de productos',
                  icon: Icons.map_outlined,
                  outlined: true,
                  onPressed: () => context.pushNamed(AppRoute.map.name),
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
        final intro = Padding(
          padding: EdgeInsets.all(wide ? AppSpace.section : AppSpace.large),
          child: content,
        );
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: ColoredBox(
            color: colors.primaryContainer,
            child: wide
                ? Stack(
                    children: [
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FractionallySizedBox(
                            widthFactor: .44,
                            heightFactor: 1,
                            child: photo,
                          ),
                        ),
                      ),
                      FractionallySizedBox(widthFactor: .56, child: intro),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: (constraints.maxWidth * .42).clamp(120, 200),
                        child: photo,
                      ),
                      intro,
                    ],
                  ),
          ),
        );
      },
    );
  }
}
