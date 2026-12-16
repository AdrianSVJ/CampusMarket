import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/models/pickup_location.dart';
import '../widgets/meeting_map.dart';

Future<PickupLocation?> showPickupLocationPicker(
  BuildContext context, {
  PickupLocation? initial,
}) => Navigator.of(context).push<PickupLocation>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => PickupLocationPicker(initial: initial),
  ),
);

/// A form can read the confirmed location through onSaved.
class PickupLocationField extends FormField<PickupLocation> {
  PickupLocationField({
    super.initialValue,
    super.onSaved,
    super.validator,
    super.key,
  }) : super(
         builder: (field) => Column(
           mainAxisSize: MainAxisSize.min,
           children: [
             if (field.value case final location?) Text(location.name),
             OutlinedButton.icon(
               icon: const Icon(Icons.add_location_alt_outlined),
               label: Text(
                 field.value == null
                     ? 'Elegir punto de encuentro'
                     : 'Cambiar punto de encuentro',
               ),
               onPressed: () async {
                 final result = await showPickupLocationPicker(
                   field.context,
                   initial: field.value,
                 );
                 if (field.mounted && result != null) field.didChange(result);
               },
             ),
             if (field.errorText case final message?)
               Text(
                 message,
                 style: TextStyle(
                   color: Theme.of(field.context).colorScheme.error,
                 ),
               ),
           ],
         ),
       );
}

class PickupLocationPicker extends StatefulWidget {
  const PickupLocationPicker({this.initial, super.key});
  final PickupLocation? initial;

  @override
  State<PickupLocationPicker> createState() => _PickupLocationPickerState();
}

class _PickupLocationPickerState extends State<PickupLocationPicker> {
  late LatLng? point = pointOf(widget.initial);
  late final center = point ?? defaultMapCenter;
  late final name = TextEditingController(text: widget.initial?.name);
  final form = GlobalKey<FormState>();
  bool missingPoint = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  void confirm() {
    final selected = point;
    final validName = form.currentState!.validate();
    if (selected == null) setState(() => missingPoint = true);
    if (!validName || selected == null) return;
    Navigator.pop(
      context,
      PickupLocation(
        latitude: selected.latitude,
        longitude: selected.longitude,
        name: name.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Punto de encuentro'),
      leading: IconButton(
        tooltip: 'Cancelar',
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.pop(context),
      ),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Busca un lugar público o toca el mapa para marcarlo.',
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: (MediaQuery.sizeOf(context).height * .47).clamp(
                  260,
                  520,
                ),
                child: MeetingMap(
                  center: center,
                  searchable: true,
                  onPlaceSelected: (place) => setState(() {
                    point = pointOf(place);
                    missingPoint = false;
                    name.text = String.fromCharCodes(
                      place.name.runes.take(120),
                    );
                  }),
                  markers: [
                    if (point case final selected?)
                      Marker(
                        point: selected,
                        alignment: Alignment.topCenter,
                        child: Icon(
                          Icons.location_on,
                          size: 32,
                          color: Theme.of(context).colorScheme.primary,
                          semanticLabel: 'Punto seleccionado',
                        ),
                      ),
                  ],
                  onPick: (p) {
                    if (validCoordinates(p.latitude, p.longitude)) {
                      setState(() {
                        point = p;
                        missingPoint = false;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                point == null
                    ? (missingPoint
                          ? 'Falta seleccionar el punto en el mapa.'
                          : 'Toca el mapa para colocar el marcador.')
                    : '${point!.latitude.toStringAsFixed(5)}, ${point!.longitude.toStringAsFixed(5)}',
              ),
              const SizedBox(height: 16),
              Form(
                key: form,
                child: TextFormField(
                  controller: name,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del lugar',
                  ),
                  validator: (value) {
                    final length = (value ?? '').trim().runes.length;
                    return length < 2 || length > 120
                        ? 'Escribe un nombre de 2 a 120 caracteres.'
                        : null;
                  },
                ),
              ),
              FilledButton(
                onPressed: confirm,
                child: const Text('Confirmar ubicación'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
