import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/models/repository_exception.dart';
import '../../../shared/widgets/market_feedback.dart';
import '../../../shared/widgets/market_layout.dart';
import '../../catalog/viewmodels/catalog_view_model.dart';
import '../../catalog/widgets/catalog_labels.dart';
import '../../products/models/product.dart';
import '../viewmodels/product_map_view_model.dart';
import '../widgets/meeting_map.dart';

class ProductMapView extends ConsumerStatefulWidget {
  const ProductMapView({this.productId, super.key});
  final String? productId;

  @override
  ConsumerState<ProductMapView> createState() => _ProductMapViewState();
}

class _ProductMapViewState extends ConsumerState<ProductMapView> {
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final id = widget.productId;
    final result = id == null
        ? ref.watch(availableMapProductsProvider(page))
        : ref.watch(mapProductProvider(id)).whenData((p) => [?p]);
    return MarketPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            id == null ? 'Mapa de productos' : 'Mapa',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          result.when(
            loading: () => const MarketLoading(),
            error: (e, _) => MarketFeedback(
              icon: Icons.map_outlined,
              title: 'Mapa de productos no disponible',
              message: e is RepositoryException
                  ? e.message
                  : 'No se pudieron cargar los puntos de encuentro.',
              actions: [
                OutlinedButton(
                  onPressed: () {
                    if (id == null) {
                      ref.invalidate(availableMapProductsProvider(page));
                    } else {
                      ref.invalidate(productDetailProvider(id));
                    }
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
            data: (products) {
              final groups = <LatLng, List<Product>>{};
              for (final p in products) {
                final point = pointOf(p.data.pickupLocation);
                if (point != null && p.status == ProductStatus.available) {
                  (groups[point] ??= []).add(p);
                }
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (groups.isNotEmpty || id == null)
                    _ProductMarkers(
                      key: ValueKey((page, id)),
                      groups: groups,
                      single: id != null,
                    ),
                  if (groups.isEmpty)
                    MarketFeedback(
                      icon: Icons.location_off_outlined,
                      title: id == null
                          ? 'Sin puntos de encuentro'
                          : 'Punto no disponible',
                      message: id == null
                          ? 'No hay publicaciones con ubicación en esta página.'
                          : 'Esta publicación ya no tiene un punto de encuentro disponible.',
                    ),
                  if (id == null &&
                      (page > 0 || products.length == mapPageSize))
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          onPressed: page == 0
                              ? null
                              : () => setState(() => page--),
                          child: const Text('Anterior'),
                        ),
                        TextButton(
                          onPressed: products.length < mapPageSize
                              ? null
                              : () => setState(() => page++),
                          child: const Text('Siguiente'),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProductMarkers extends StatefulWidget {
  const _ProductMarkers({
    required this.groups,
    required this.single,
    super.key,
  });
  final Map<LatLng, List<Product>> groups;
  final bool single;
  @override
  State<_ProductMarkers> createState() => _ProductMarkersState();
}

class _ProductMarkersState extends State<_ProductMarkers> {
  LatLng? selected;
  @override
  Widget build(BuildContext context) {
    final groups = widget.groups;
    final points = groups.keys.toList();
    final active = widget.single ? points.first : selected;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: (MediaQuery.sizeOf(context).height * .56).clamp(300, 560),
          child: MeetingMap(
            center: points.firstOrNull ?? defaultMapCenter,
            searchable: !widget.single,
            onPlaceSelected: (_) => setState(() => selected = null),
            fit: points.length < 2
                ? null
                : CameraFit.coordinates(
                    coordinates: points,
                    padding: const EdgeInsets.all(52),
                    maxZoom: 16,
                  ),
            markers: [
              for (final entry in groups.entries)
                Marker(
                  point: entry.key,
                  width: 48,
                  height: 48,
                  alignment: Alignment.topCenter,
                  child: IconButton.filledTonal(
                    tooltip: entry.value.length == 1
                        ? entry.value.first.data.title
                        : '${entry.value.length} publicaciones en este punto',
                    icon: Icon(
                      Icons.location_on,
                      color: entry.key == active
                          ? colors.primary
                          : colors.onSurface,
                    ),
                    onPressed: () => setState(() => selected = entry.key),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (groups.isNotEmpty &&
            (active == null || !groups.containsKey(active)))
          const Text('Selecciona un marcador para ver las publicaciones.')
        else if (groups.containsKey(active))
          for (final p in groups[active]!)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.images.isNotEmpty)
                      Image.network(
                        p.images.first.secureUrl.toString(),
                        height: 100,
                        width: 140,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.broken_image_outlined),
                      ),
                    Text(
                      p.data.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(formatPrice(p.data.priceCentavos)),
                    Text(p.data.pickupLocation.name),
                    TextButton(
                      onPressed: () {
                        final params = {'productId': p.id};
                        if (widget.single) {
                          context.goNamed(
                            AppRoute.product.name,
                            pathParameters: params,
                          );
                        } else {
                          context.pushNamed(
                            AppRoute.product.name,
                            pathParameters: params,
                          );
                        }
                      },
                      child: const Text('Ver detalles'),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
