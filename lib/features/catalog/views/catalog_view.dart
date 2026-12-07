import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/market_controls.dart';
import '../../../shared/widgets/market_feedback.dart';
import '../../../shared/widgets/market_layout.dart';
import '../../products/models/product.dart';
import '../viewmodels/catalog_view_model.dart';
import '../widgets/catalog_labels.dart';
import '../widgets/product_card.dart';

class CatalogView extends ConsumerStatefulWidget {
  const CatalogView({super.key});

  @override
  ConsumerState<CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends ConsumerState<CatalogView> {
  late final _search = TextEditingController(
    text: ref.read(catalogViewModelProvider).search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = ref.read(catalogViewModelProvider.notifier);
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= AppLayout.desktop;
        final results = _CatalogResults(
          onReset: () {
            _search.clear();
            viewModel.reset();
          },
        );
        return MarketPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Catálogo', style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppSpace.xSmall),
              const DemoNotice(),
              const SizedBox(height: AppSpace.large),
              MarketSearchField(
                controller: _search,
                onChanged: viewModel.search,
              ),
              const SizedBox(height: AppSpace.large),
              if (desktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      width: AppLayout.filterWidth,
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpace.regular),
                          child: _FilterPanel(),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.large),
                    Expanded(child: results),
                  ],
                )
              else ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: MarketButton(
                    label: 'Filtros',
                    icon: Icons.tune,
                    outlined: true,
                    onPressed: () => _openFilters(context),
                  ),
                ),
                const SizedBox(height: AppSpace.regular),
                const _CategoryFilters(),
                const SizedBox(height: AppSpace.large),
                results,
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _openFilters(BuildContext context) {
    FocusScope.of(context).unfocus();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.large,
            0,
            AppSpace.large,
            AppSpace.large,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const _FilterPanel(),
              const SizedBox(height: AppSpace.large),
              MarketButton(
                label: 'Ver resultados',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogResults extends ConsumerWidget {
  const _CatalogResults({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(catalogResultsProvider);
    final theme = Theme.of(context);
    return results.when(
      loading: () => const MarketLoading(),
      error: (error, stackTrace) => MarketFeedback(
        icon: Icons.error_outline,
        title: 'No pudimos cargar el catálogo',
        message: 'Reintenta para volver a consultar los productos.',
        actions: [
          MarketButton(
            label: 'Reintentar',
            onPressed: () => ref.invalidate(catalogResultsProvider),
          ),
        ],
      ),
      data: (products) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Productos recientes', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpace.xSmall),
          Text(
            products.length == 1
                ? '1 producto'
                : '${products.length} productos',
          ),
          const SizedBox(height: AppSpace.regular),
          if (products.isEmpty)
            MarketFeedback(
              icon: Icons.search_off,
              title: 'No encontramos productos',
              message: 'Prueba otra búsqueda o quita los filtros.',
              actions: [
                MarketButton(label: 'Restablecer búsqueda', onPressed: onReset),
              ],
            )
          else
            ProductGrid(
              products: products,
              onProductTap: (product) => context.goNamed(
                AppRoute.product.name,
                pathParameters: {'productId': product.id},
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryFilters extends ConsumerWidget {
  const _CategoryFilters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      catalogViewModelProvider.select((query) => query.categoryId),
    );
    final categories = ref.watch(catalogCategoriesProvider);
    final viewModel = ref.read(catalogViewModelProvider.notifier);
    return Wrap(
      spacing: AppSpace.small,
      runSpacing: AppSpace.xSmall,
      children: [
        CategoryTag(
          label: 'Todas',
          selected: selected == null,
          onSelected: () => viewModel.selectCategory(null),
        ),
        for (final category in categories)
          CategoryTag(
            label: category.name,
            selected: selected == category.id,
            onSelected: () => viewModel.selectCategory(
              selected == category.id ? null : category.id,
            ),
          ),
      ],
    );
  }
}

class _FilterPanel extends ConsumerWidget {
  const _FilterPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final query = ref.watch(catalogViewModelProvider);
    final viewModel = ref.read(catalogViewModelProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Filtros', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpace.regular),
        Text('Categoría', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpace.xSmall),
        const _CategoryFilters(),
        const SizedBox(height: AppSpace.regular),
        Text('Condición', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpace.xSmall),
        Wrap(
          spacing: AppSpace.small,
          runSpacing: AppSpace.xSmall,
          children: [
            for (final condition in ProductCondition.values)
              FilterChip(
                label: Text(condition.label),
                selected: query.condition == condition,
                onSelected: (selected) =>
                    viewModel.selectCondition(selected ? condition : null),
              ),
          ],
        ),
        if (query.condition != null || query.categoryId != null)
          TextButton(
            onPressed: viewModel.clearFilters,
            child: const Text('Limpiar filtros'),
          ),
      ],
    );
  }
}
