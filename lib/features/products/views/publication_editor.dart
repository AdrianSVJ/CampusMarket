import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../contact/models/whatsapp_contact.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/models/pickup_location.dart';
import '../../../shared/widgets/market_layout.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../../catalog/models/category.dart';
import '../../catalog/widgets/catalog_labels.dart';
import '../models/product.dart';
import '../viewmodels/publication_view_model.dart';

typedef PickupSelector = Future<PickupLocation?> Function(
  BuildContext,
  PickupLocation?,
);
final pickupSelectorProvider = Provider<PickupSelector?>((ref) => null);

class PublicationEditor extends ConsumerWidget {
  const PublicationEditor({this.id, super.key});
  final String? id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = ref.watch(accountSessionProvider).asData?.value?.id;
    if (owner == null) return const SizedBox.shrink();
    final categories = ref.watch(listingCategoriesProvider);
    final AsyncValue<Product?> listing = id == null
        ? const AsyncData<Product?>(null)
        : ref.watch(ownedListingProvider(id!));
    final error = categories.error ?? listing.error;
    if (error != null) {
      return MarketPage(
        child: Column(
          children: [
            Text(accountError(error)),
            TextButton(
              onPressed: () {
                ref.invalidate(listingCategoriesProvider);
                if (id != null) ref.invalidate(ownedListingProvider(id!));
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    if (categories.isLoading || listing.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return _Editor(
      key: ValueKey((owner, id)),
      owner: owner,
      listing: listing.value,
      categories: categories.requireValue,
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({
    required this.owner,
    required this.listing,
    required this.categories,
    super.key,
  });
  final String owner;
  final Product? listing;
  final List<Category> categories;
  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final form = GlobalKey<FormState>();
  final added = <int, SelectedPhoto>{};
  final removed = <String>{};
  late final ProductDraft? initial = widget.listing?.data;
  late String title = initial?.title ?? '',
      description = initial?.description ?? '',
      phone = initial?.contactPhone ?? '';
  late String price = initial == null
      ? ''
      : (initial!.priceCentavos / 100).toStringAsFixed(2);
  late int? category = initial?.categoryId;
  late ProductCondition condition = initial?.condition ?? ProductCondition.used;
  late bool consent = initial?.contactPhoneConsent ?? false;
  late final place = TextEditingController(text: initial?.pickupLocation.name);
  late final latitude = TextEditingController(
    text: initial?.pickupLocation.latitude.toString(),
  );
  late final longitude = TextEditingController(
    text: initial?.pickupLocation.longitude.toString(),
  );
  bool picking = false;
  String? notice;
  PublicationKey get editorKey => (owner: widget.owner, id: widget.listing?.id);

  @override
  void dispose() {
    place.dispose();
    latitude.dispose();
    longitude.dispose();
    super.dispose();
  }

  Future<void> pick(int slot) async {
    if (picking) return;
    setState(() {
      picking = true;
      notice = null;
    });
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      if (await file.length() > SelectedPhoto.maxBytes) {
        throw const FormatException('El máximo por foto es 5 MB.');
      }
      final bytes = await file.readAsBytes();
      final mime = SelectedPhoto.mimeFor(bytes);
      if (bytes.length > SelectedPhoto.maxBytes || mime == null) {
        throw const FormatException(
          'Selecciona una foto JPEG, PNG o WebP de hasta 5 MB.',
        );
      }
      if (mounted) {
        setState(() => added[slot] = SelectedPhoto(bytes, file.name, mime));
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => notice = e is FormatException
              ? e.message
              : 'No se pudo leer la foto.',
        );
      }
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  double? coordinate(String value, int limit) {
    final n = double.tryParse(value.trim().replaceAll(',', '.'));
    return n != null && n.isFinite && n.abs() <= limit ? n : null;
  }

  String? length(String? value, int min, int max) {
    final n = (value ?? '').trim().length;
    return n < min || n > max ? 'Escribe entre $min y $max caracteres.' : null;
  }

  PickupLocation? get location {
    final lat = coordinate(latitude.text, 90),
        lon = coordinate(longitude.text, 180);
    return lat == null || lon == null
        ? null
        : PickupLocation(
            latitude: lat,
            longitude: lon,
            name: place.text.trim(),
          );
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    final count =
        (widget.listing?.images.where((i) => !removed.contains(i.id)).length ??
            0) +
        added.length;
    if (!consent || count < 1 || count > 3) {
      setState(
        () => notice = !consent
            ? 'Autoriza el teléfono de contacto.'
            : 'Incluye entre una y tres fotos.',
      );
      return;
    }
    setState(() => notice = null);
    final vm = ref.read(publicationViewModelProvider(editorKey).notifier);
    final draft = ProductDraft(
      categoryId: category!,
      title: title.trim(),
      description: description.trim(),
      priceCentavos: priceInCentavos(price)!,
      condition: condition,
      contactPhone: normalizePhone(phone)!,
      contactPhoneConsent: consent,
      pickupLocation: location!,
      clientRequestId: vm.requestId,
    );
    final publish =
        widget.listing == null ||
        widget.listing!.status == ProductStatus.available;
    if (await vm.save(
          draft,
          Map.of(added),
          Set.of(removed),
          publish: publish,
        ) &&
        mounted) {
      context.goNamed(AppRoute.myProducts.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = publicationViewModelProvider(editorKey);
    final action = ref.watch(provider);
    final existing =
        widget.listing?.images.where((i) => !removed.contains(i.id)).toList() ??
        [];
    final slots = {...existing.map((i) => i.sortOrder), ...added.keys};
    final next = [0, 1, 2].where((s) => !slots.contains(s)).firstOrNull;
    final select = ref.watch(pickupSelectorProvider);
    return MarketPage(
      child: AbsorbPointer(
        absorbing: action.isLoading,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                Text(
                  widget.listing == null
                      ? 'Publicar producto'
                      : 'Editar producto',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                TextFormField(
                  initialValue: title,
                  decoration: const InputDecoration(labelText: 'Título'),
                  onChanged: (v) => title = v,
                  validator: (v) => length(v, 3, 100),
                ),
                TextFormField(
                  initialValue: description,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                  onChanged: (v) => description = v,
                  validator: (v) => length(v, 10, 2000),
                ),
                TextFormField(
                  initialValue: price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Precio en bolivianos',
                  ),
                  onChanged: (v) => price = v,
                  validator: (v) => priceInCentavos(v ?? '') == null
                      ? 'Ingresa un precio positivo con hasta dos decimales.'
                      : null,
                ),
                DropdownButtonFormField<int>(
                  initialValue: category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: [
                    for (final c in widget.categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                    if (category != null &&
                        !widget.categories.any((c) => c.id == category))
                      DropdownMenuItem(
                        value: category,
                        child: const Text('Categoría archivada'),
                      ),
                  ],
                  onChanged: (v) => setState(() => category = v),
                  validator: (v) => widget.categories.any((c) => c.id == v)
                      ? null
                      : 'Selecciona una categoría activa.',
                ),
                DropdownButtonFormField<ProductCondition>(
                  initialValue: condition,
                  decoration: const InputDecoration(labelText: 'Condición'),
                  items: [
                    for (final c in ProductCondition.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (v) => setState(() => condition = v!),
                ),
                TextFormField(
                  initialValue: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'WhatsApp (Bolivia o prefijo internacional)',
                  ),
                  onChanged: (v) => setState(() {
                    phone = v;
                    consent = false;
                  }),
                  validator: (v) => normalizePhone(v ?? '') != null ? null : 'Usa el formato internacional, por ejemplo +59170000000.',
                ),
                Material(
                  child: CheckboxListTile(
                    value: consent,
                    onChanged: (v) => setState(() => consent = v == true),
                    title: const Text(
                      'Autorizo mostrar este teléfono a compradores con sesión.',
                    ),
                  ),
                ),
                Text(
                  'Punto de encuentro público',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (select != null)
                  OutlinedButton(
                    onPressed: () async {
                      final picked = await select(context, location);
                      if (mounted && picked != null) {
                        place.text = picked.name;
                        latitude.text = picked.latitude.toString();
                        longitude.text = picked.longitude.toString();
                      }
                    },
                    child: const Text('Elegir en el mapa'),
                  ),
                TextFormField(
                  controller: place,
                  decoration: const InputDecoration(
                    labelText: 'Lugar público',
                    hintText: 'Entrada principal del campus',
                  ),
                  validator: (v) => length(v, 2, 120),
                ),
                for (final field in [
                  (latitude, 'Latitud', 90),
                  (longitude, 'Longitud', 180),
                ])
                  TextFormField(
                    controller: field.$1,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: InputDecoration(labelText: field.$2),
                    validator: (v) => coordinate(v ?? '', field.$3) == null
                        ? 'Usa un valor entre -${field.$3} y ${field.$3}.'
                        : null,
                  ),
                Text(
                  'Fotos (${existing.length + added.length}/3)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final image in existing)
                      _photo(
                        Image.network(
                          image.secureUrl.toString(),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image),
                        ),
                        () => setState(() => removed.add(image.id)),
                      ),
                    for (final entry in added.entries)
                      _photo(
                        Image.memory(
                          entry.value.bytes,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image),
                        ),
                        () => setState(() => added.remove(entry.key)),
                      ),
                  ],
                ),
                if (next != null && existing.length + added.length < 3)
                  OutlinedButton.icon(
                    onPressed: picking || action.isLoading
                        ? null
                        : () => pick(next),
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text('Seleccionar foto'),
                  ),
                if (notice != null || action.hasError)
                  Text(
                    notice ?? accountError(action.error),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (action.isLoading) ...[
                  const LinearProgressIndicator(),
                  Text(action.progress!),
                ],
                FilledButton(
                  onPressed: action.isLoading || picking ? null : save,
                  child: Text(
                    widget.listing == null ? 'Publicar' : 'Guardar cambios',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo(Widget image, VoidCallback remove) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: 100, height: 80, child: image),
      TextButton(
        onPressed: ref.read(publicationViewModelProvider(editorKey)).isLoading
            ? null
            : remove,
        child: const Text('Quitar'),
      ),
    ],
  );
}
