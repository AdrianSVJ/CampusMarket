import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/repository_providers.dart';
import '../../../core/config/data_revision.dart';
import '../../../shared/models/repository_exception.dart';
import '../../auth/viewmodels/account_view_model.dart';
import '../models/product.dart';

final listingCategoriesProvider = FutureProvider.autoDispose((ref) {
  ref.watch(accountSessionProvider.select((s) => s.asData?.value?.id));
  return ref.watch(categoryRepositoryProvider).listActive();
});
final myListingsProvider = FutureProvider.autoDispose
    .family<List<Product>, int>((ref, offset) {
      ref.watch(accountSessionProvider.select((s) => s.asData?.value?.id));
      return ref.watch(productRepositoryProvider).listMine(offset: offset);
    });
final ownedListingProvider = FutureProvider.autoDispose.family<Product, String>(
  (ref, id) async {
    final owner = ref.watch(
      accountSessionProvider.select((s) => s.asData?.value?.id),
    );
    final product = await ref.watch(productRepositoryProvider).getById(id);
    if (product == null || product.sellerId != owner) {
      throw const RepositoryException(
        RepositoryErrorCode.notFound,
        'No puedes editar esta publicación.',
      );
    }
    return product;
  },
);

class SelectedPhoto {
  const SelectedPhoto(this.bytes, this.name, this.mime);
  final Uint8List bytes;
  final String name;
  final String mime;
  static const maxBytes = 5 * 1024 * 1024;
  static String? mimeFor(Uint8List b) {
    bool starts(List<int> signature, [int offset = 0]) {
      if (b.length < offset + signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (b[offset + i] != signature[i]) return false;
      }
      return true;
    }

    if (starts([255, 216, 255])) return 'image/jpeg';
    if (starts([137, 80, 78, 71, 13, 10, 26, 10])) return 'image/png';
    if (starts('RIFF'.codeUnits) && starts('WEBP'.codeUnits, 8)) {
      return 'image/webp';
    }
    return null;
  }
}

int? priceInCentavos(String input) {
  final match = RegExp(r'^(\d{1,10})(?:[.,](\d{1,2}))?$')
      .firstMatch(input.trim());
  if (match == null) return null;
  final value =
      int.parse(match[1]!) * 100 + int.parse((match[2] ?? '').padRight(2, '0'));
  return value > 0 ? value : null;
}

typedef PublicationKey = ({String owner, String? id});
typedef PublicationState = ({String? progress, Object? error});

extension PublicationActivity on PublicationState {
  bool get isLoading => progress != null;
  bool get hasError => error != null;
}

final publicationViewModelProvider = NotifierProvider.autoDispose
    .family<PublicationViewModel, PublicationState, PublicationKey>(
      PublicationViewModel.new,
    );

class PublicationViewModel extends Notifier<PublicationState> {
  PublicationViewModel(this.key);
  final PublicationKey key;
  final requestId = const Uuid().v4();
  String? _savedId;
  final _uploaded = <int, ({SelectedPhoto file, String id})>{};

  @override
  PublicationState build() => (progress: null, error: null);

  void _checkOwner() {
    if (!ref.mounted ||
        ref.read(accountSessionProvider).asData?.value?.id != key.owner) {
      throw const RepositoryException(
        RepositoryErrorCode.unauthenticated,
        'Inicia sesión para continuar.',
      );
    }
  }

  void _step(String label) {
    _checkOwner();
    state = (progress: label, error: null);
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (state.isLoading) return false;
    final operationRef = ref;
    final result = await AsyncValue.guard(() async {
      _step('Guardando publicación…');
      await action();
    });
    if (operationRef.mounted) {
      operationRef.invalidate(myListingsProvider);
      operationRef.read(productRevisionProvider.notifier).changed();
      state = (progress: null, error: result.error);
    }
    return !result.hasError;
  }

  Future<bool> save(
    ProductDraft draft,
    Map<int, SelectedPhoto> photos,
    Set<String> removed, {
    required bool publish,
  }) => _run(() async {
    final products = ref.read(productRepositoryProvider);
    final images = ref.read(imageRepositoryProvider);
    final id = key.id ?? _savedId;
    if (id == null) {
      final profile = await ref
          .read(profileRepositoryProvider)
          .getCurrentProfile();
      if (profile == null) {
        throw const RepositoryException(
          RepositoryErrorCode.validation,
          'Completa tu perfil antes de publicar.',
        );
      }
      _checkOwner();
    }
    final listing = id == null
        ? await products.create(draft)
        : await products.update(id, draft);
    _savedId = listing.id;
    for (final slot in _uploaded.keys.toList()) {
      final previous = _uploaded[slot]!;
      if (!identical(previous.file, photos[slot])) {
        _step('Retirando foto…');
        await images.delete(productId: listing.id, imageId: previous.id);
        _uploaded.remove(slot);
      }
    }
    for (final imageId in removed) {
      _step('Retirando foto…');
      await images.delete(productId: listing.id, imageId: imageId);
    }
    for (final entry in photos.entries) {
      if (identical(_uploaded[entry.key]?.file, entry.value)) continue;
      _step('Subiendo foto ${entry.key + 1}…');
      final file = entry.value;
      final image = await images.upload(
        productId: listing.id,
        bytes: file.bytes,
        fileName: file.name,
        contentType: file.mime,
        sortOrder: entry.key,
      );
      _uploaded[entry.key] = (file: file, id: image.id);
    }
    if (publish) {
      _step('Publicando…');
      await products.setStatus(listing.id, ProductStatus.available);
    }
    _uploaded.clear();
    if (ref.mounted) ref.invalidate(ownedListingProvider(listing.id));
  });

  Future<bool> changeStatus(ProductStatus status) => _run(() async {
    await ref.read(productRepositoryProvider).setStatus(key.id!, status);
    if (ref.mounted) ref.invalidate(ownedListingProvider(key.id!));
  });

  Future<bool> delete() => _run(() async {
    final products = ref.read(productRepositoryProvider);
    final images = ref.read(imageRepositoryProvider);
    final listing = await products.setStatus(key.id!, ProductStatus.inactive);
    for (final image in listing.images) {
      _step('Eliminando fotos…');
      await images.delete(productId: listing.id, imageId: image.id);
    }
    _step('Eliminando publicación…');
    await products.delete(listing.id);
  });
}
