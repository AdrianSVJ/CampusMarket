import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/widgets/market_feedback.dart';
import '../../../shared/widgets/market_layout.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../contact/models/whatsapp_contact.dart';
import '../../contact/views/contact_button.dart';
import '../../favorites/widgets/favorite_button.dart';

import 'package:flutter_map/flutter_map.dart' show Marker;

import '../../map/widgets/meeting_map.dart';
import '../../products/models/product.dart';
import '../viewmodels/catalog_view_model.dart';
import '../widgets/catalog_labels.dart';
import '../widgets/product_card.dart';

class ProductDetailView extends ConsumerWidget {
  const ProductDetailView({required this.productId, super.key});
  final String productId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = productDetailProvider(productId);
    final result = ref.watch(provider);
    // Never retain protected data while the account or publication is reloaded.
    if (result.isLoading) return const MarketLoading();
    if (result.hasError) {
      return MarketPage(
        child: MarketFeedback(
          icon: Icons.error_outline,
          title: 'No se pudo abrir el producto',
          message: accountError(result.error),
          actions: [
            OutlinedButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    final product = result.asData?.value;
    if (product == null) {
      return MarketPage(
        child: MarketFeedback(
          icon: Icons.inventory_2_outlined,
          title: 'Producto no disponible',
          message: 'La publicación se vendió, se retiró o ya no existe.',
          actions: [
            TextButton(
              onPressed: () => context.goNamed(AppRoute.catalog.name),
              child: const Text('Ir al catálogo'),
            ),
          ],
        ),
      );
    }
    final theme = Theme.of(context);
    final seller = ref.watch(productSellerProvider(productId));
    final category = ref.watch(
      productCategoryProvider(product.data.categoryId),
    );
    final own =
        ref.watch(accountSessionProvider).asData?.value?.id == product.sellerId;
    final available = product.status == ProductStatus.available;
    final point = pointOf(product.data.pickupLocation);
    final contact = WhatsAppContact.forProduct(product);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Text(product.data.title, style: theme.textTheme.headlineMedium),
        Text(
          formatPrice(product.data.priceCentavos),
          style: theme.textTheme.headlineSmall,
        ),
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ConditionTag(product.data.condition),
            Text(category.asData?.value?.name ?? 'Categoría no disponible'),
            Text(switch (product.status) {
              ProductStatus.available => 'Disponible',
              ProductStatus.sold => 'Vendido',
              ProductStatus.inactive => 'Inactivo',
            }),
            if (available) FavoriteButton(product: product),
          ],
        ),
        Text('Descripción', style: theme.textTheme.titleMedium),
        Text(product.data.description),
        Text('Vendedor', style: theme.textTheme.titleMedium),
        seller.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => TextButton(
            onPressed: () => ref.invalidate(productSellerProvider(productId)),
            child: const Text('Reintentar información del vendedor'),
          ),
          data: (s) => Text(
            s == null
                ? 'Información no disponible.'
                : '${s.fullName}\n${s.university}',
          ),
        ),
        Text('Punto público: ${product.data.pickupLocation.name}'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (contact != null && !own) ContactButton(contact: contact),
            if (available)
              OutlinedButton.icon(
                onPressed: () => context.pushNamed(
                  AppRoute.productMap.name,
                  pathParameters: {'productId': productId},
                ),
                icon: const Icon(Icons.place_outlined),
                label: const Text('Ver punto de encuentro'),
              ),
            if (own)
              OutlinedButton(
                onPressed: () => context.pushNamed(
                  AppRoute.editProduct.name,
                  pathParameters: {'productId': productId},
                ),
                child: const Text('Editar publicación'),
              ),
            TextButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('Actualizar'),
            ),
          ],
        ),
        if (!available)
          const Text('Esta publicación no está disponible para contactar.'),
      ],
    );
    return MarketPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, size) => size.maxWidth >= 720
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _Gallery(product)),
                      const SizedBox(width: 24),
                      Expanded(child: info),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Gallery(product),
                      const SizedBox(height: 24),
                      info,
                    ],
                  ),
          ),
          if (available && point != null) ...[
            const SizedBox(height: 24),
            SizedBox(
              height: 265,
              child: MeetingMap(
                key: ValueKey(point),
                center: point,
                markers: [
                  Marker(
                    point: point,
                    alignment: Alignment.topCenter,
                    width: 42,
                    height: 42,
                    child: Icon(
                      Icons.location_on,
                      size: 42,
                      color: theme.colorScheme.primary,
                      semanticLabel: product.data.pickupLocation.name,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery(this.product);
  final Product product;
  @override
  Widget build(BuildContext context) {
    if (product.images.isEmpty) return ProductIllustration(product: product);
    return Column(
      spacing: 12,
      children: [
        for (final image in product.images)
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                image.secureUrl.toString(),
                fit: BoxFit.contain,
                semanticLabel:
                    '${product.data.title}, foto ${image.sortOrder + 1}',
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : const Center(child: CircularProgressIndicator()),
                errorBuilder: (_, _, _) =>
                    const Center(child: Text('Fotografía no disponible')),
              ),
            ),
          ),
      ],
    );
  }
}
