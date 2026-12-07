import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/repositories/auth_repository.dart';
import '../../features/auth/repositories/supabase_auth_session_reader.dart';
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

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  if (!AppConfig.hasSupabase) {
    throw const RepositoryException(
      RepositoryErrorCode.unavailable,
      'Configura Supabase para acceder a los datos en línea.',
    );
  }
  return Supabase.instance.client;
});

final authSessionRepositoryProvider = Provider<AuthSessionReader>(
  (ref) => SupabaseAuthSessionReader(ref.watch(supabaseClientProvider)),
);
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
);
final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => SupabaseCategoryRepository(ref.watch(supabaseClientProvider)),
);
final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => SupabaseProductRepository(ref.watch(supabaseClientProvider)),
);
final productImageReaderProvider = Provider<ProductImageReader>(
  (ref) => SupabaseProductImages(ref.watch(supabaseClientProvider)),
);
