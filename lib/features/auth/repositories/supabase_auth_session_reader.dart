import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import '../../../core/network/supabase_access.dart';
import '../models/auth_user.dart';
import 'auth_repository.dart';

final class SupabaseAuthSessionReader implements AuthSessionReader {
  const SupabaseAuthSessionReader(this.client);
  final SupabaseClient client;

  @override
  Stream<AuthUser?> watchUser() => client.auth.onAuthStateChange
      .map((event) {
        final user = event.session?.user;
        return user == null
            ? null
            : AuthUser(id: user.id, email: user.email ?? '');
      })
      .handleError((Object error) => throw repositoryError(error));
}
