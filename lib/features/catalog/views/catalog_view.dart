import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/market_controls.dart';
import '../../../shared/widgets/market_feedback.dart';
import '../../../shared/widgets/market_layout.dart';
import '../../products/models/product.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../products/viewmodels/publication_view_model.dart'
    show priceInCentavos;
import '../models/catalog_query.dart';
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
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primaryContainer,
                      theme.colorScheme.surfaceContainerLow,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppLayout.radius),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.regular),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Catálogo',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                context.pushNamed(AppRoute.map.name),
                            icon: const Icon(Icons.map_outlined),
                            label: const Text('Ver mapa'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.medium),
                      MarketSearchField(
                        controller: _search,
                        onChanged: viewModel.search,
                      ),
                    ],
                  ),
                ),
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
    final prices = GlobalKey<_PriceFiltersState>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.large,
            0,
            AppSpace.large,
            AppSpace.large + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _FilterPanel(priceKey: prices),
              const SizedBox(height: AppSpace.large),
              MarketButton(
                label: 'Ver resultados',
                onPressed: () {
                  if (prices.currentState?.apply() == true) {
                    Navigator.pop(context);
                  }
                },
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
        message: accountError(error),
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
          Text('Resultados', style: theme.textTheme.titleLarge),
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
              onProductTap: (product) => context.pushNamed(
                AppRoute.product.name,
                pathParameters: {'productId': product.id},
              ),
            ),
          const SizedBox(height: AppSpace.regular),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => ref.invalidate(catalogResultsProvider),
                child: const Text('Actualizar'),
              ),
              if (ref.watch(catalogViewModelProvider).offset > 0)
                TextButton(
                  onPressed: () => ref
                      .read(catalogViewModelProvider.notifier)
                      .page(ref.read(catalogViewModelProvider).offset - 20),
                  child: const Text('Anterior'),
                ),
              if (products.length == 20)
                TextButton(
                  onPressed: () => ref
                      .read(catalogViewModelProvider.notifier)
                      .page(ref.read(catalogViewModelProvider).offset + 20),
                  child: const Text('Siguiente'),
                ),
            ],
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
    if (categories.isLoading) return const LinearProgressIndicator();
    if (categories.hasError) {
      return TextButton(
        onPressed: () => ref.invalidate(catalogCategoriesProvider),
        child: const Text('Reintentar categorías'),
      );
    }
    return Wrap(
      spacing: AppSpace.small,
      runSpacing: AppSpace.xSmall,
      children: [
        CategoryTag(
          label: 'Todas',
          selected: selected == null,
          onSelected: () => viewModel.selectCategory(null),
        ),
        for (final category in categories.asData?.value ?? [])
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
  const _FilterPanel({this.priceKey});
  final GlobalKey<_PriceFiltersState>? priceKey;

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
        const SizedBox(height: AppSpace.regular),
        _PriceFilters(
          key:
              priceKey ??
              ValueKey('${query.minPriceCentavos}:${query.maxPriceCentavos}'),
          showApply: priceKey == null,
        ),
        const SizedBox(height: AppSpace.regular),
        DropdownButtonFormField<CatalogSort>(
          key: ValueKey(query.sort),
          isExpanded: true,
          initialValue: query.sort,
          decoration: const InputDecoration(labelText: 'Ordenar por'),
          items: const [
            DropdownMenuItem(
              value: CatalogSort.newest,
              child: Text('Más recientes'),
            ),
            DropdownMenuItem(
              value: CatalogSort.priceAscending,
              child: Text('Menor precio'),
            ),
            DropdownMenuItem(
              value: CatalogSort.priceDescending,
              child: Text('Mayor precio'),
            ),
          ],
          onChanged: (value) {
            if (value != null) viewModel.selectSort(value);
          },
        ),
        TextButton(
          onPressed: () {
            priceKey?.currentState?.clear();
            viewModel.clearFilters();
          },
          child: const Text('Limpiar filtros'),
        ),
      ],
    );
  }
}

class _PriceFilters extends ConsumerStatefulWidget {
  const _PriceFilters({super.key, required this.showApply});
  final bool showApply;
  @override
  ConsumerState<_PriceFilters> createState() => _PriceFiltersState();
}

class _PriceFiltersState extends ConsumerState<_PriceFilters> {
  final form = GlobalKey<FormState>();
  late final min = TextEditingController(
    text: _text(ref.read(catalogViewModelProvider).minPriceCentavos),
  );
  late final max = TextEditingController(
    text: _text(ref.read(catalogViewModelProvider).maxPriceCentavos),
  );
  static String _text(int? cents) =>
      cents == null ? '' : (cents / 100).toStringAsFixed(2);
  int? _parse(String text) =>
      RegExp(r'^0(?:[.,]0{1,2})?$').hasMatch(text.trim())
      ? 0
      : priceInCentavos(text);
  String? _validate(String? value) =>
      value!.trim().isNotEmpty && _parse(value) == null
      ? 'Usa un precio válido con hasta 2 decimales.'
      : null;
  void clear() {
    form.currentState?.reset();
    min.clear();
    max.clear();
  }

  bool apply() {
    if (!form.currentState!.validate()) return false;
    ref
        .read(catalogViewModelProvider.notifier)
        .setPrices(_parse(min.text), _parse(max.text));
    return true;
  }

  @override
  void dispose() {
    min.dispose();
    max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: Column(
      spacing: 12,
      children: [
        TextFormField(
          controller: min,
          decoration: const InputDecoration(labelText: 'Precio mínimo (Bs)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: _validate,
        ),
        TextFormField(
          controller: max,
          decoration: const InputDecoration(labelText: 'Precio máximo (Bs)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            final error = _validate(value);
            if (error != null) return error;
            if (_parse(max.text) != null &&
                _parse(max.text)! < (_parse(min.text) ?? 0)) {
              return 'El máximo debe ser mayor o igual al mínimo.';
            }
            return null;
          },
        ),
        if (widget.showApply)
          OutlinedButton(
            onPressed: apply,
            child: const Text('Aplicar precios'),
          ),
      ],
    ),
  );
}
