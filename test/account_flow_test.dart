import 'dart:convert';

import 'package:campus_market/app/app.dart';
import 'package:campus_market/app/router/app_router.dart';
import 'package:campus_market/core/config/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _VerifierStorage extends GotrueAsyncStorage {
  final values = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => values[key];
  @override
  Future<void> setItem({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    values.remove(key);
  }
}

void main() {
  const email = 'prueba@example.invalid';
  const callback = 'com.campusmarket.campusmarket://auth-callback';
  final user = {
    'id': 'account-id',
    'email': email,
    'aud': 'authenticated',
    'created_at': '2026-01-01T00:00:00Z',
    'user_metadata': {'full_name': 'Ana Pérez', 'university': 'Univalle'},
  };
  String segment(Map<String, dynamic> data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
  final payload = segment({
    'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
  });
  final session = {
    'access_token': '${segment({'alg': 'HS256'})}.$payload.fixture',
    'refresh_token': 'fixture',
    'token_type': 'bearer',
    'user': user,
  };
  Map<String, dynamic>? profile;
  var password = 'ejemplo123';
  late SupabaseClient client;
  setUp(() {
    client = SupabaseClient(
      'https://example.invalid',
      'test',
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: _VerifierStorage(),
      ),
      httpClient: MockClient((request) async {
        Object? result;
        int status = 200;
        final body = request.body.isEmpty
            ? <String, dynamic>{}
            : jsonDecode(request.body) as Map<String, dynamic>;
        switch ((request.method, request.url.path)) {
          case ('POST', '/auth/v1/signup'):
            expect(body['data'], user['user_metadata']);
            expect(request.url.queryParameters['redirect_to'], callback);
            expect(body['code_challenge_method'], 's256');
            result = user;
          case ('POST', '/auth/v1/recover'):
            expect(body['email'], email);
            expect(request.url.queryParameters['redirect_to'], callback);
            expect(body['code_challenge'], isNotEmpty);
            result = {};
          case ('POST', '/auth/v1/token'):
            if (request.url.queryParameters['grant_type'] == 'pkce') {
              expect(body['code_verifier'], isNotEmpty);
              result = session;
            } else if (body['password'] == password) {
              result = session;
            } else {
              status = 400;
              result = {
                'code': 'invalid_credentials',
                'message': 'Invalid login credentials',
              };
            }
          case ('POST', '/auth/v1/logout'):
            result = {};
          case ('PUT', '/auth/v1/user'):
            password = body['password'];
            result = user;
          case ('GET', '/rest/v1/profiles'):
            result = [?profile];
          case ('POST', '/rest/v1/profiles'):
            expect(
              request.headers['Prefer'],
              contains('resolution=ignore-duplicates'),
            );
            expect(body['id'], user['id']);
            profile = {
              ...body,
              'created_at': user['created_at'],
              'updated_at': user['created_at'],
              'avatar_url': null,
            };
            status = 201;
          case ('POST', '/rest/v1/rpc/save_my_profile'):
            profile = {
              ...profile!,
              'full_name': body['display_name'],
              'university': body['school'],
            };
            result = profile;
          default:
            fail('Solicitud inesperada: ${request.method} ${request.url.path}');
        }
        return http.Response(
          result == null ? '' : jsonEncode(result),
          status,
          request: request,
          headers: {
            'content-type': 'application/json; charset=utf-8',
            'x-supabase-api-version': '2024-01-01',
          },
        );
      }),
    );
    addTearDown(client.dispose);
  });
  testWidgets(
    'Registro, confirmación PKCE, acceso, perfil, cierre y recuperación',
    (tester) async {
      await client.auth.signOut();
      final container = ProviderContainer(
        overrides: [configuredSupabaseProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const CampusMarketApp(),
        ),
      );
      await tester.pumpAndSettle();
      final router = container.read(appRouterProvider);
      Future<void> go(String path) async {
        router.go(path);
        await tester.pumpAndSettle();
      }

      Future<void> tap(String label) async {
        final target = find.text(label).last;
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> fill(int field, String value) =>
          tester.enterText(find.byType(TextFormField).at(field), value);
      await go('/profile');
      await tap('Iniciar sesión');
      expect(find.text('Escribe un correo válido.'), findsOneWidget);
      await tap('Crear cuenta');
      await fill(0, email);
      await fill(1, password);
      await fill(2, 'Ana Pérez');
      await fill(3, 'Univalle');
      await tap('Registrar cuenta');
      expect(find.textContaining('Revisa tu correo'), findsOneWidget);
      expect(client.auth.currentSession, isNull);
      await client.auth.getSessionFromUrl(
        Uri.parse('$callback?code=confirmation'),
      );
      await tester.pumpAndSettle();
      expect(find.text(email), findsOneWidget);
      expect(profile?['full_name'], 'Ana Pérez');
      await tap('Cerrar sesión');
      await fill(0, email);
      await fill(1, 'incorrecta');
      await tap('Iniciar sesión');
      expect(
        find.text('El correo o la contraseña son incorrectos.'),
        findsOneWidget,
      );
      await fill(1, password);
      await tap('Iniciar sesión');
      await fill(0, 'Ana Flores');
      await fill(1, 'Campus Sur');
      await tap('Guardar perfil');
      expect(profile?['full_name'], 'Ana Flores');
      expect(profile?['university'], 'Campus Sur');
      await tap('Cerrar sesión');
      await tap('Recuperar contraseña');
      await fill(0, email);
      await tap('Enviar enlace');
      expect(find.textContaining('recibirás un enlace'), findsOneWidget);
      await client.auth.getSessionFromUrl(Uri.parse('$callback?code=recovery'));
      await tester.pumpAndSettle();
      await go('/catalog');
      expect(router.state.uri.path, '/reset-password');
      await fill(0, 'actualizada123');
      await tap('Guardar contraseña');
      expect(password, 'actualizada123');
      expect(find.text(email), findsOneWidget);
      await tap('Cerrar sesión');
      expect(client.auth.currentSession, isNull);
      expect(router.state.uri.path, '/login');
      await client.auth.setInitialSession(jsonEncode(session));
      await tester.pumpAndSettle();
      expect(find.text('Ana Flores'), findsOneWidget);
      final expired = {
        ...session,
        'access_token':
            '${segment({'alg': 'HS256'})}.${segment({'exp': 1})}.fixture',
      };
      await client.auth.setInitialSession(jsonEncode(expired));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/login');
      expect(find.text('Ana Flores'), findsNothing);
    },
  );
}
