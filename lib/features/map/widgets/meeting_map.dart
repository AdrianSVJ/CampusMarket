import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/models/pickup_location.dart';
import '../views/place_search_dialog.dart';

const defaultMapCenter = LatLng(-17.39, -66.16);

LatLng? pointOf(PickupLocation? location) =>
    location != null && validCoordinates(location.latitude, location.longitude)
    ? LatLng(location.latitude, location.longitude)
    : null;

// Each TileLayer owns its provider and closes it when disposed.
final mapTileFactoryProvider = Provider<TileProvider Function()>(
  (ref) =>
      () => NetworkTileProvider(),
);

class MeetingMap extends ConsumerStatefulWidget {
  const MeetingMap({
    required this.center,
    required this.markers,
    this.fit,
    this.onPick,
    this.searchable = false,
    this.onPlaceSelected,
    super.key,
  });
  final LatLng center;
  final List<Marker> markers;
  final CameraFit? fit;
  final ValueChanged<LatLng>? onPick;
  final bool searchable;
  final ValueChanged<PickupLocation>? onPlaceSelected;

  @override
  ConsumerState<MeetingMap> createState() => _MeetingMapState();
}

class _MeetingMapState extends ConsumerState<MeetingMap> {
  final controller = MapController();
  late TileProvider tiles = ref.read(mapTileFactoryProvider)();
  bool tileError = false;
  PickupLocation? searchedPlace;

  Future<void> search() async {
    final place = await showDialog<PickupLocation>(
      context: context,
      builder: (_) => PlaceSearchDialog(center: controller.camera.center),
    );
    if (!mounted || place == null) return;
    controller.move(LatLng(place.latitude, place.longitude), 16);
    if (widget.onPick == null) setState(() => searchedPlace = place);
    widget.onPlaceSelected?.call(place);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void zoom(double delta) {
    final camera = controller.camera;
    controller.move(camera.center, (camera.zoom + delta).clamp(2, 19));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final activeTiles = tiles;
    final map = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: FlutterMap(
        mapController: controller,
        options: MapOptions(
          initialCenter: widget.center,
          initialZoom: 15,
          initialCameraFit: widget.fit,
          minZoom: 2,
          maxZoom: 19,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
          onTap: widget.onPick == null
              ? null
              : (_, point) => widget.onPick!(point),
        ),
        children: [
          TileLayer(
            key: ObjectKey(activeTiles),
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.campusmarket.campus_market',
            tileProvider: activeTiles,
            maxNativeZoom: 19,
            panBuffer: 0,
            errorTileCallback: (_, _, _) {
              if (mounted && !tileError && activeTiles == tiles) {
                setState(() => tileError = true);
              }
            },
          ),
          MarkerLayer(
            markers: [
              if (searchedPlace case final place?)
                Marker(
                  point: LatLng(place.latitude, place.longitude),
                  child: Icon(
                    Icons.trip_origin,
                    semanticLabel: place.name,
                    color: colors.secondary,
                  ),
                ),
              ...widget.markers,
            ],
          ),
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Material(
                color: colors.surface,
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Acercar',
                      icon: const Icon(Icons.add),
                      onPressed: () => zoom(1),
                    ),
                    IconButton(
                      tooltip: 'Alejar',
                      icon: const Icon(Icons.remove),
                      onPressed: () => zoom(-1),
                    ),
                    if (widget.onPick != null)
                      IconButton(
                        tooltip: 'Seleccionar el centro',
                        icon: const Icon(Icons.center_focus_strong),
                        onPressed: () =>
                            widget.onPick!(controller.camera.center),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (tileError)
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 42),
                child: FilledButton.tonalIcon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Recargar mapa'),
                  onPressed: () => setState(() {
                    tileError = false;
                    tiles = ref.read(mapTileFactoryProvider)();
                  }),
                ),
              ),
            ),
          SimpleAttributionLayer(
            backgroundColor: colors.surface,
            foregroundColor: colors.onSurface,
            builder: (context) => InkWell(
              onTap: () async {
                final opened = await launchUrl(
                  Uri.https('www.openstreetmap.org', '/copyright'),
                );
                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'No se pudo abrir la licencia de OpenStreetMap.',
                      ),
                    ),
                  );
                }
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('© Colaboradores de OpenStreetMap'),
              ),
            ),
          ),
        ],
      ),
    );
    if (!widget.searchable) return map;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            backgroundColor: colors.surface,
            foregroundColor: colors.onSurface,
            side: BorderSide(color: colors.outlineVariant),
          ),
          onPressed: search,
          icon: Icon(Icons.search, color: colors.primary),
          label: Text(
            searchedPlace?.name ?? 'Buscar lugar o dirección',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: map),
      ],
    );
  }
}
