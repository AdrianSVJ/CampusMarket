import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthChangeEvent;

import '../../../core/network/supabase_access.dart';
import '../models/auth_user.dart';
import 'auth_repository.dart';

base class SupabaseAuthSessionReader implements AuthSessionReader {
  const SupabaseAuthSessionReader(this.client);
  final SupabaseClient client;

  @override
  Stream<AuthUser?> watchUser() {
    String? recoveryUserId;
    return client.auth.onAuthStateChange
        .map((event) {
          final session = event.session;
          final user = session == null || session.isExpired
              ? null
              : session.user;
          if (event.event == AuthChangeEvent.passwordRecovery) {
            recoveryUserId = user?.id;
          } else if (user == null ||
              event.event == AuthChangeEvent.signedIn ||
              event.event == AuthChangeEvent.userUpdated ||
              recoveryUserId != user.id) {
            recoveryUserId = null;
          }
          return user == null
              ? null
              : AuthUser(
                  id: user.id,
                  email: user.email ?? '',
                  isPasswordRecovery: recoveryUserId == user.id,
                );
        })
        .handleError((Object error) => throw repositoryError(error));
  }
}
