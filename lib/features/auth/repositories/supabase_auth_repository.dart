import 'package:supabase_flutter/supabase_flutter.dart' as sdk;

import '../../../core/network/supabase_access.dart';
import '../../../shared/models/repository_exception.dart';
import '../models/auth_user.dart';
import 'auth_repository.dart';
import 'supabase_auth_session_reader.dart';

final class SupabaseAuthRepository extends SupabaseAuthSessionReader
    implements AuthRepository {
  const SupabaseAuthRepository(super.client, {required this.redirectUrl});
  final String redirectUrl;

  Future<T> _request<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } catch (error, stack) {
      Error.throwWithStackTrace(repositoryError(error), stack);
    }
  }

  @override
  Future<SignUpStatus> signUp({
    required String email,
    required String password,
    required String fullName,
    required String university,
  }) => _request(() async {
    final result = await client.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: redirectUrl,
      data: {'full_name': fullName.trim(), 'university': university.trim()},
    );
    return result.session == null
        ? SignUpStatus.confirmationRequired
        : SignUpStatus.signedIn;
  });

  @override
  Future<AuthUser> signIn({required String email, required String password}) =>
      _request(() async {
        final result = await client.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        );
        final user = result.session?.user;
        if (user == null) {
          throw const RepositoryException(
            RepositoryErrorCode.unauthenticated,
            'No se pudo iniciar sesión.',
          );
        }
        return AuthUser(id: user.id, email: user.email ?? '');
      });

  @override
  Future<void> signOut() => _request(() => client.auth.signOut());

  @override
  Future<void> sendPasswordReset({required String email}) => _request(
    () => client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: redirectUrl,
    ),
  );

  @override
  Future<void> updatePassword({required String newPassword}) =>
      _request(() async {
        await client.auth.updateUser(sdk.UserAttributes(password: newPassword));
      });
}
