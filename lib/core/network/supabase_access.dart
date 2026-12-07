import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../shared/models/repository_exception.dart';

String requireUserId(SupabaseClient client) {
  final id = client.auth.currentSession?.user.id;
  if (id == null) {
    throw const RepositoryException(
      RepositoryErrorCode.unauthenticated,
      'Inicia sesión para continuar.',
    );
  }
  return id;
}

RepositoryException repositoryError(Object error) {
  if (error is RepositoryException) return error;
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
