import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/widgets/market_layout.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../catalog/widgets/catalog_labels.dart';
import '../models/product.dart';
import '../viewmodels/publication_view_model.dart';

class MyListingsView extends ConsumerStatefulWidget {
  const MyListingsView({super.key});
  @override
  ConsumerState<MyListingsView> createState() => _MyListingsViewState();
}

class _MyListingsViewState extends ConsumerState<MyListingsView> {
  int offset = 0;
  @override
  Widget build(BuildContext context) {
    final page = myListingsProvider(offset);
    final listings = ref.watch(page);
    return MarketPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Mis publicaciones',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () => context.goNamed(AppRoute.publish.name),
              icon: const Icon(Icons.add),
              label: const Text('Nueva publicación'),
            ),
          ),
          ...listings.when(
            data: (rows) => <Widget>[
              if (rows.isEmpty)
                Text(
                  offset == 0
                      ? 'Todavía no tienes publicaciones.'
                      : 'No hay más publicaciones.',
                ),
              for (final product in rows)
                _ListingCard(product: product, key: ValueKey(product.id)),
              Wrap(
                spacing: 8,
                children: [
                  if (offset > 0)
                    TextButton(
                      onPressed: () => setState(() => offset -= 20),
                      child: const Text('Anterior'),
                    ),
                  if (rows.length == 20)
                    TextButton(
                      onPressed: () => setState(() => offset += 20),
                      child: const Text('Siguiente'),
                    ),
                ],
              ),
            ],
            error: (e, _) => [
              Text(accountError(e)),
              TextButton(
                onPressed: () => ref.invalidate(page),
                child: const Text('Reintentar'),
              ),
            ],
            loading: () => [const LinearProgressIndicator()],
          ),
        ],
      ),
    );
  }
}

class _ListingCard extends ConsumerWidget {
  const _ListingCard({super.key, required this.product});
  final Product product;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = publicationViewModelProvider((
      owner: product.sellerId,
      id: product.id,
    ));
    final state = ref.watch(provider);
    final vm = ref.read(provider.notifier);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            if (product.images.isNotEmpty)
              Image.network(
                product.images.first.secureUrl.toString(),
                width: 104,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
              ),
            Text(
              product.data.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${formatPrice(product.data.priceCentavos)} · ${switch (product.status) {
                ProductStatus.available => "Disponible",
                ProductStatus.sold => "Vendido",
                ProductStatus.inactive => "Inactivo",
              }}',
            ),
            Text(product.data.pickupLocation.name),
            if (state.isLoading) const LinearProgressIndicator(),
            if (state.hasError) Text(accountError(state.error)),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: state.isLoading
                      ? null
                      : () => context.goNamed(
                          AppRoute.editProduct.name,
                          pathParameters: {'productId': product.id},
                        ),
                  child: const Text('Editar'),
                ),
                if (product.status == ProductStatus.available)
                  TextButton(
                    onPressed: state.isLoading
                        ? null
                        : () => vm.changeStatus(ProductStatus.inactive),
                    child: const Text('Desactivar'),
                  ),
                if (product.status == ProductStatus.available)
                  TextButton(
                    onPressed: state.isLoading
                        ? null
                        : () => vm.changeStatus(ProductStatus.sold),
                    child: const Text('Marcar vendido'),
                  ),
                if (product.status == ProductStatus.inactive &&
                    product.images.isNotEmpty)
                  TextButton(
                    onPressed: state.isLoading
                        ? null
                        : () => vm.changeStatus(ProductStatus.available),
                    child: const Text('Publicar'),
                  ),
                TextButton(
                  onPressed: state.isLoading
                      ? null
                      : () async {
                          final yes = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('¿Eliminar publicación?'),
                              content: Text(
                                'Se eliminarán «${product.data.title}» y sus fotos.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancelar'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Eliminar'),
                                ),
                              ],
                            ),
                          );
                          if (yes == true && context.mounted) await vm.delete();
                        },
                  child: const Text('Eliminar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
