import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/repository_providers.dart';
import '../../../shared/models/repository_exception.dart';
import '../../profile/models/profile.dart';
import '../models/auth_user.dart';
import '../repositories/auth_repository.dart';

final accountSessionProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authSessionRepositoryProvider).watchUser(),
);

final currentProfileProvider = FutureProvider.autoDispose
    .family<Profile?, String>(
      (ref, userId) => ref.watch(profileRepositoryProvider).getCurrentProfile(),
    );

enum AccountPage { login, register, recovery, profile }

final accountViewModelProvider = NotifierProvider.autoDispose
    .family<AccountViewModel, AsyncValue<String?>, AccountPage>(
      AccountViewModel.new,
    );

class AccountViewModel extends Notifier<AsyncValue<String?>> {
  AccountViewModel(AccountPage page);
  @override
  AsyncValue<String?> build() => const AsyncData(null);

  Future<void> _run(Future<String?> Function() action) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (ref.mounted) state = result;
  }

  Future<void> login(String email, String password) => _run(() async {
    await ref
        .read(authRepositoryProvider)
        .signIn(email: email, password: password);
    return null;
  });
  Future<void> register(
    String email,
    String password,
    String name,
    String university,
  ) => _run(() async {
    final status = await ref
        .read(authRepositoryProvider)
        .signUp(
          email: email,
          password: password,
          fullName: name,
          university: university,
        );
    return status == SignUpStatus.confirmationRequired
        ? 'Revisa tu correo y abre el enlace para confirmar tu cuenta.'
        : null;
  });
  Future<void> requestReset(String email) => _run(() async {
    await ref.read(authRepositoryProvider).sendPasswordReset(email: email);
    return 'Si el correo corresponde a una cuenta, recibirás un enlace de recuperación.';
  });
  Future<void> changePassword(String password) => _run(() async {
    if (ref.read(accountSessionProvider).asData?.value?.isPasswordRecovery !=
        true) {
      throw const RepositoryException(
        RepositoryErrorCode.unauthenticated,
        'Solicita un enlace de recuperación nuevo.',
      );
    }
    await ref
        .read(authRepositoryProvider)
        .updatePassword(newPassword: password);
    return 'Contraseña actualizada.';
  });
  Future<void> logout() => _run(() async {
    await ref.read(authRepositoryProvider).signOut();
    return null;
  });
  Future<void> saveProfile(
    String userId,
    String name,
    String university,
    Uri? avatar,
  ) => _run(() async {
    await ref
        .read(profileRepositoryProvider)
        .saveCurrentProfile(
          fullName: name,
          university: university,
          avatarUrl: avatar,
        );
    if (ref.mounted) ref.invalidate(currentProfileProvider(userId));
    return 'Perfil guardado.';
  });
}

String accountError(Object? error) => error is RepositoryException
    ? error.message
    : 'No se pudo completar la operación. Inténtalo de nuevo.';
