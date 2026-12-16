import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/models/repository_exception.dart';
import '../repositories/place_search_repository.dart';
import '../viewmodels/place_search_view_model.dart';

class PlaceSearchDialog extends ConsumerStatefulWidget {
  const PlaceSearchDialog({required this.center, super.key});
  final LatLng center;

  @override
  ConsumerState<PlaceSearchDialog> createState() => _PlaceSearchDialogState();
}

class _PlaceSearchDialogState extends ConsumerState<PlaceSearchDialog> {
  final input = TextEditingController();
  Timer? timer;
  PlaceQuery? query;

  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  void submit(String value) {
    timer?.cancel();
    final text = value.trim();
    if (text.runes.length < 3) return;
    setState(
      () => query = (
        text: text,
        latitude: widget.center.latitude,
        longitude: widget.center.longitude,
      ),
    );
  }

  void edit(String value) {
    timer?.cancel();
    setState(() => query = null);
    if (value.trim().runes.length >= 3) {
      timer = Timer(const Duration(milliseconds: 550), () => submit(value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = query;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      scrollable: true,
      title: const Text('Buscar ubicación'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              autofocus: true,
              controller: input,
              textInputAction: TextInputAction.search,
              onChanged: edit,
              onSubmitted: submit,
              decoration: const InputDecoration(
                labelText: 'Lugar o dirección',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            if (current == null && input.text.trim().runes.length < 3)
              const Text(
                'Escribe al menos 3 caracteres. Puedes incluir la ciudad.',
              ),
            if (current != null)
              ref
                  .watch(placeResultsProvider(current))
                  .when(
                    loading: () => const LinearProgressIndicator(
                      semanticsLabel: 'Buscando lugares',
                    ),
                    error: (error, _) => Column(
                      children: [
                        Text(
                          error is RepositoryException
                              ? error.message
                              : 'No se pudo buscar. Comprueba tu conexión.',
                        ),
                        TextButton(
                          onPressed: () =>
                              ref.invalidate(placeResultsProvider(current)),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                    data: (places) => places.isEmpty
                        ? const Text(
                            'Sin coincidencias. Prueba con otro nombre o añade la ciudad.',
                          )
                        : Column(
                            children: [
                              for (final place in places)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.place_outlined),
                                  title: Text(place.location.name),
                                  subtitle: place.address.isEmpty
                                      ? null
                                      : Text(place.address),
                                  onTap: () =>
                                      Navigator.pop(context, place.location),
                                ),
                            ],
                          ),
                  ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }
}
