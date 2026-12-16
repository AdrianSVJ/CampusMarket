import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/widgets/market_layout.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../catalog/widgets/catalog_labels.dart';
import '../viewmodels/favorites_view_model.dart';

class FavoritesView extends ConsumerStatefulWidget {
  const FavoritesView({super.key});
  @override
  ConsumerState<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends ConsumerState<FavoritesView> {
  bool busy = false;
  String? message;
  @override
  void initState() {
    super.initState();
    Future.microtask(refresh);
  }

  Future<void> refresh() async {
    if (!mounted || busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final removed = await ref.read(favoritesViewModelProvider).refresh();
      if (mounted) {
        setState(
          () => message = removed == 0
              ? 'Favoritos actualizados.'
              : 'Se retiraron $removed publicaciones no disponibles.',
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => message =
              '${accountError(error)} Conservamos las instantáneas locales.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = ref.watch(favoritesProvider);
    return MarketPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Favoritos', style: Theme.of(context).textTheme.headlineMedium),
          const Text(
            'Guardados en este dispositivo. Actualiza para comprobar su disponibilidad.',
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: busy ? null : refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar favoritos'),
            ),
          ),
          if (busy) const LinearProgressIndicator(),
          if (message != null) Text(message!),
          if (rows.isLoading)
            const LinearProgressIndicator()
          else if (rows.hasError)
            Text(accountError(rows.error))
          else if (rows.asData!.value.isEmpty)
            const Text('Todavía no has guardado favoritos.')
          else
            for (final favorite in rows.asData!.value)
              Card(
                child: ListTile(
                  leading: favorite.imageUrl == null
                      ? const Icon(Icons.image_outlined)
                      : Image.network(
                          favorite.imageUrl.toString(),
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image_outlined),
                        ),
                  title: Text(favorite.title),
                  subtitle: Text(formatPrice(favorite.priceCentavos)),
                  onTap: () => context.pushNamed(
                    AppRoute.product.name,
                    pathParameters: {'productId': favorite.productId},
                  ),
                  trailing: IconButton(
                    tooltip: 'Quitar de favoritos',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: busy
                        ? null
                        : () async {
                            try {
                              await ref
                                  .read(favoritesViewModelProvider)
                                  .remove(favorite.productId);
                            } catch (e) {
                              if (mounted) {
                                setState(() => message = accountError(e));
                              }
                            }
                          },
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
