import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/repositories/auth_repository.dart';
import '../../features/auth/models/auth_user.dart' as domain;
import '../../features/auth/repositories/supabase_auth_repository.dart';
import '../../features/catalog/repositories/category_repository.dart';
import '../../features/catalog/repositories/supabase_category_repository.dart';
import '../../features/products/repositories/image_repository.dart';
import '../../features/products/repositories/product_repository.dart';
import '../../features/products/repositories/supabase_product_images.dart';
import '../../features/products/repositories/supabase_product_repository.dart';
import '../../features/profile/repositories/profile_repository.dart';
import '../../features/profile/repositories/supabase_profile_repository.dart';
import '../../shared/models/repository_exception.dart';
import 'app_config.dart';

final configuredSupabaseProvider = Provider<SupabaseClient?>((ref) => null);
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  final client = ref.watch(configuredSupabaseProvider);
  if (client == null) {
    throw const RepositoryException(
      RepositoryErrorCode.unavailable,
      'Configura Supabase para acceder a los datos en línea.',
    );
  }
  return client;
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(
    ref.watch(supabaseClientProvider),
    redirectUrl: AppConfig.authRedirectUrl,
  ),
);
final authSessionRepositoryProvider = Provider<AuthSessionReader>(
  (ref) => ref.watch(configuredSupabaseProvider) == null
      ? const _GuestSession()
      : ref.watch(authRepositoryProvider),
);

class _GuestSession implements AuthSessionReader {
  const _GuestSession();
  @override
  Stream<domain.AuthUser?> watchUser() => Stream.value(null);
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
);
final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => SupabaseCategoryRepository(ref.watch(supabaseClientProvider)),
);
final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => SupabaseProductRepository(ref.watch(supabaseClientProvider)),
);
final imageRepositoryProvider = Provider<ImageRepository>(
  (ref) => SupabaseProductImages(ref.watch(supabaseClientProvider)),
);
final productImageReaderProvider = Provider<ProductImageReader>(
  (ref) => ref.watch(imageRepositoryProvider),
);
