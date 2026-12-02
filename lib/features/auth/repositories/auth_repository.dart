import '../models/auth_user.dart';

enum SignUpStatus { signedIn, confirmationRequired }

abstract interface class AuthRepository {
  Stream<AuthUser?> watchUser();

  Future<SignUpStatus> signUp({
    required String email,
    required String password,
    required String fullName,
    required String university,
  });

  Future<AuthUser> signIn({required String email, required String password});

  Future<void> signOut();

  Future<void> sendPasswordReset({required String email});

  Future<void> updatePassword({required String newPassword});
}
