import 'dart:convert';

import 'package:campus_market/core/config/app_config.dart';
import 'package:campus_market/features/auth/repositories/supabase_auth_repository.dart';
import 'package:campus_market/features/catalog/models/catalog_query.dart';
import 'package:campus_market/features/products/models/product.dart';
import 'package:campus_market/features/products/repositories/supabase_product_repository.dart';
import 'package:campus_market/shared/models/repository_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('El repositorio exige sesión antes de consultar el catálogo', () async {
    final client = SupabaseClient('https://example.invalid', 'test');
    addTearDown(client.dispose);
    final repository = SupabaseProductRepository(client);
    await expectLater(
      repository.listAvailable(const CatalogQuery()),
      throwsA(
        isA<RepositoryException>().having(
          (e) => e.code,
          'code',
          RepositoryErrorCode.unauthenticated,
        ),
      ),
    );
  });

  test(
    'El SDK transmite el texto literal, ambos precios, orden y página',
    () async {
      late http.Request sent;
      final client = SupabaseClient(
        'https://example.invalid',
        'test',
        httpClient: MockClient((request) async {
          sent = request;
          return http.Response(
            jsonEncode([
              {
                'id': 'listing',
                'seller_id': 'seller',
                'category_id': 3,
                'title': 'Libro',
                'description': 'Libro de cálculo',
                'price': 123.45,
                'condition': 'new',
                'status': 'available',
                'contact_phone': '+59170000000',
                'contact_phone_consent': true,
                'latitude': -17,
                'longitude': -66.1,
                'pickup_location_name': 'Campus',
                'created_at': '2026-12-01T00:00:00Z',
                'updated_at': '2026-12-01T00:00:00Z',
                'product_images': [],
              },
            ]),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      // A local session fixture exercises the actual PostgREST request builder.
      String segment(Map<String, dynamic> data) =>
          base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
      final payload = segment({
        'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      });
      await client.auth.recoverSession(
        jsonEncode({
          'access_token': '${segment({'alg': 'HS256'})}.$payload.fixture',
          'refresh_token': 'fixture',
          'token_type': 'bearer',
          'user': {
            'id': 'test-user',
            'aud': 'authenticated',
            'created_at': '2026-01-01T00:00:00Z',
          },
        }),
      );
      final repository = SupabaseProductRepository(client);
      final rows = await repository.listAvailable(
        const CatalogQuery(
          search: '  10%, (a_b)*  ',
          categoryId: 3,
          condition: ProductCondition.newItem,
          minPriceCentavos: 1,
          maxPriceCentavos: 12345,
          sort: CatalogSort.priceAscending,
          offset: 4,
          limit: 2,
        ),
      );
      expect(rows.single.data.priceCentavos, 12345);
      expect(rows.single.data.condition, ProductCondition.newItem);
      expect(rows.single.data.pickupLocation.latitude, -17.0);
      expect(sent.url.path, endsWith('/rpc/search_available_products'));
      expect(jsonDecode(sent.body), {'search_term': '10%, (a_b)*'});
      final params = sent.url.queryParameters;
      expect(params['category_id'], 'eq.3');
      expect(params['condition'], 'eq.new');
      expect(sent.url.queryParametersAll['price'], ['gte.0.01', 'lte.123.45']);
      expect(params['order'], 'price.asc.nullslast,id.asc.nullslast');
      expect(params['limit'], '2');
      expect(params['offset'], '4');
      expect(params['select'], '*,product_images(*)');
    },
  );

  // Esta prueba de integración usa el transporte HTTPS del SDK. Inicializar
  // el binding de widgets en este archivo sustituiría HttpClient en la VM.
  test(
    'Auth alojado rechaza credenciales de una cuenta inexistente',
    () async {
      final client = SupabaseClient(
        AppConfig.supabaseUrl,
        AppConfig.supabasePublishableKey,
      );
      addTearDown(client.dispose);
      final repo = SupabaseAuthRepository(
        client,
        redirectUrl: 'http://localhost:7357/',
      );
      await expectLater(
        repo.signIn(
          email: 'campusmarket-negative@example.invalid',
          password: 'fixture-invalid',
        ),
        throwsA(
          isA<RepositoryException>().having(
            (e) => e.message,
            'mensaje',
            'El correo o la contraseña son incorrectos.',
          ),
        ),
      );
      expect(client.auth.currentSession, isNull);
    },
    skip: const bool.hasEnvironment('SUPABASE_URL')
        ? false
        : 'Requiere config/defines.local.json.',
  );

  test(
    'El proyecto Supabase configurado rechaza la lectura anónima de categorías',
    () async {
      expect(AppConfig.hasSupabase, isTrue);
      final client = SupabaseClient(
        AppConfig.supabaseUrl,
        AppConfig.supabasePublishableKey,
      );
      addTearDown(client.dispose);
      await expectLater(
        client.from('categories').select('id').limit(1),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'SQLSTATE', '42501'),
        ),
      );
    },
    skip: const bool.hasEnvironment('SUPABASE_URL')
        ? false
        : 'Requiere config/defines.local.json.',
  );
}
