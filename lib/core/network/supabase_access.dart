import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../shared/models/repository_exception.dart';

String requireUserId(SupabaseClient client) {
  final session = client.auth.currentSession;
  if (session == null || session.isExpired) {
    throw const RepositoryException(
      RepositoryErrorCode.unauthenticated,
      'Inicia sesión para continuar.',
    );
  }
  return session.user.id;
}

RepositoryException repositoryError(Object error) {
  if (error is RepositoryException) return error;
  if (error is AuthException &&
      error is! AuthRetryableFetchException &&
      error is! AuthSessionMissingException) {
    return switch (error.code) {
      'invalid_credentials' => const RepositoryException(
        RepositoryErrorCode.unauthenticated,
        'El correo o la contraseña son incorrectos.',
      ),
      'email_not_confirmed' => const RepositoryException(
        RepositoryErrorCode.unauthenticated,
        'Confirma tu correo antes de iniciar sesión.',
      ),
      'weak_password' || 'same_password' => const RepositoryException(
        RepositoryErrorCode.validation,
        'Elige una contraseña nueva y más segura.',
      ),
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => const RepositoryException(
        RepositoryErrorCode.unavailable,
        'Espera unos minutos antes de volver a intentarlo.',
      ),
      'session_not_found' ||
      'refresh_token_not_found' ||
      'otp_expired' ||
      'bad_code_verifier' => const RepositoryException(
        RepositoryErrorCode.unauthenticated,
        'La sesión o el enlace caducó. Inicia sesión o solicita un enlace nuevo.',
      ),
      _ => const RepositoryException(
        RepositoryErrorCode.unavailable,
        'No se pudo completar la solicitud de cuenta. Revisa los datos e inténtalo de nuevo.',
      ),
    };
  }
  final code = switch (error) {
    TimeoutException() ||
    http.ClientException() ||
    AuthRetryableFetchException() => RepositoryErrorCode.network,
    AuthSessionMissingException() => RepositoryErrorCode.unauthenticated,
    PostgrestException(:final code) => switch (code) {
      '42501' => RepositoryErrorCode.forbidden,
      'P0002' || 'PGRST116' => RepositoryErrorCode.notFound,
      '23505' || '55000' => RepositoryErrorCode.conflict,
      '22003' ||
      '22P02' ||
      '23502' ||
      '23503' ||
      '23514' => RepositoryErrorCode.validation,
      'PGRST301' || 'PGRST303' => RepositoryErrorCode.unauthenticated,
      _ => RepositoryErrorCode.unavailable,
    },
    _ => RepositoryErrorCode.unexpected,
  };
  return RepositoryException(code, switch (code) {
    RepositoryErrorCode.network => 'Revisa tu conexión e inténtalo de nuevo.',
    RepositoryErrorCode.unauthenticated => 'Inicia sesión para continuar.',
    RepositoryErrorCode.forbidden =>
      'Tu cuenta no tiene permiso para esta operación.',
    RepositoryErrorCode.notFound => 'El recurso solicitado no está disponible.',
    RepositoryErrorCode.conflict =>
      'El estado actual impide completar la operación.',
    RepositoryErrorCode.validation => 'Revisa los datos ingresados.',
    RepositoryErrorCode.unavailable =>
      'El servicio no está disponible. Inténtalo más tarde.',
    RepositoryErrorCode.unexpected => 'No se pudo completar la operación.',
  });
}

Future<T> withSession<T>(
  SupabaseClient client,
  Future<T> Function(String userId) action,
) async {
  try {
    return await action(requireUserId(client));
  } catch (error, stack) {
    Error.throwWithStackTrace(repositoryError(error), stack);
  }
}
