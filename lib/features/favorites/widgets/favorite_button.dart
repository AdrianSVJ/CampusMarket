import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/viewmodels/account_view_model.dart';
import '../../products/models/product.dart';
import '../viewmodels/favorites_view_model.dart';

class FavoriteButton extends ConsumerStatefulWidget {
  const FavoriteButton({required this.product, super.key});
  final Product product;
  @override
  ConsumerState<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends ConsumerState<FavoriteButton> {
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final favorites = ref.watch(favoritesProvider);
    final saved =
        favorites.asData?.value.any((f) => f.productId == widget.product.id) ??
        false;
    return IconButton(
      tooltip: saved ? 'Quitar de favoritos' : 'Guardar favorito',
      icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
      onPressed: busy || favorites.isLoading
          ? null
          : () async {
              setState(() => busy = true);
              try {
                final vm = ref.read(favoritesViewModelProvider);
                if (saved) {
                  await vm.remove(widget.product.id);
                } else {
                  await vm.save(widget.product);
                }
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(accountError(error))));
                }
              } finally {
                if (mounted) setState(() => busy = false);
              }
            },
    );
  }
}
