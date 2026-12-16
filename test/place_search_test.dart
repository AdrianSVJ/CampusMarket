import 'dart:async';
import 'dart:convert';

import 'package:campus_market/features/map/repositories/place_search_repository.dart';
import 'package:campus_market/features/map/viewmodels/place_search_view_model.dart';
import 'package:campus_market/features/map/views/pickup_location_picker.dart';
import 'package:campus_market/features/map/widgets/meeting_map.dart';
import 'package:campus_market/shared/models/pickup_location.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_map_tiles.dart';

void main() {
  test(
    'Photon conserva acentos, invierte lon/lat y omite geometrías inválidas',
    () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['q'], 'San Simón');
        expect(request.url.queryParameters['lat'], '-17.39');
        final data = {
          'features': [
            {
              'geometry': {
                'coordinates': [-66.15, -17.4],
              },
              'properties': {'name': 'San Simón', 'city': 'Cochabamba'},
            },
            {
              'geometry': {
                'coordinates': [-66, 120],
              },
              'properties': {'name': 'Inválido'},
            },
          ],
        };
        return http.Response.bytes(utf8.encode(jsonEncode(data)), 200);
      });
      addTearDown(client.close);
      final places = await PlaceSearchRepository(client)
          .search((text: 'San Simón', latitude: -17.39, longitude: -66.16));
      expect(places.single.location.latitude, -17.4);
      expect(places.single.location.longitude, -66.15);
      expect(places.single.location.name, 'San Simón');
      expect(places.single.address, 'Cochabamba');
    },
  );

  testWidgets(
    'la búsqueda descarta respuestas tardías, reintenta y centra el punto elegido',
    (tester) async {
      final pending = Completer<List<PlaceMatch>>();
      const campus = PickupLocation(
        latitude: -17.33,
        longitude: -66.22,
        name: 'Univalle',
      );
      var attempts = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mapTileFactoryProvider.overrideWithValue(TestMapTiles.new),
            placeResultsProvider.overrideWith((ref, query) async {
              if (query.text == 'Primero') return pending.future;
              if (query.text == 'Vacío') return [];
              if (++attempts == 1) throw Exception();
              return [(location: campus, address: 'Tiquipaya, Bolivia')];
            }),
          ],
          child: const MaterialApp(home: PickupLocationPicker()),
        ),
      );
      await tester.tap(find.text('Buscar lugar o dirección'));
      await tester.pumpAndSettle();
      final input = find.widgetWithText(TextField, 'Lugar o dirección');
      Future<void> type(String value) async {
        await tester.enterText(input, value);
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();
      }

      await type('Primero');
      await type('Vacío');
      pending.complete([(location: campus, address: 'Respuesta antigua')]);
      await tester.pumpAndSettle();
      expect(find.textContaining('Sin coincidencias'), findsOneWidget);
      expect(find.text('Respuesta antigua'), findsNothing);
      await type('Univalle');
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiquipaya, Bolivia'));
      await tester.pumpAndSettle();
      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(map.mapController!.camera.center, const LatLng(-17.33, -66.22));
      expect(
        tester
            .widget<MarkerLayer>(find.byType(MarkerLayer))
            .markers
            .single
            .point,
        map.mapController!.camera.center,
      );
      expect(find.widgetWithText(TextFormField, 'Univalle'), findsOneWidget);
    },
  );
}
