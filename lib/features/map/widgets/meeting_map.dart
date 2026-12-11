import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/models/pickup_location.dart';

bool validCoordinates(double latitude, double longitude) =>
    latitude.isFinite &&
    latitude.abs() <= 90 &&
    longitude.isFinite &&
    longitude.abs() <= 180;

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
    super.key,
  });
  final LatLng center;
  final List<Marker> markers;
  final CameraFit? fit;
  final ValueChanged<LatLng>? onPick;

  @override
  ConsumerState<MeetingMap> createState() => _MeetingMapState();
}

class _MeetingMapState extends ConsumerState<MeetingMap> {
  final controller = MapController();
  late TileProvider tiles = ref.read(mapTileFactoryProvider)();
  bool tileError = false;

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
    return ClipRRect(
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
          MarkerLayer(markers: widget.markers),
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
  }
}
