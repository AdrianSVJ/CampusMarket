import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../shared/models/pickup_location.dart';
import '../../../shared/models/repository_exception.dart';

typedef PlaceMatch = ({PickupLocation location, String address});
typedef PlaceQuery = ({String text, double latitude, double longitude});

class PlaceSearchRepository {
  const PlaceSearchRepository(this.client);

  final http.Client client;

  Future<List<PlaceMatch>> search(PlaceQuery query) async {
    final uri = Uri.https('photon.komoot.io', '/api/', {
      'q': query.text,
      'lat': query.latitude.toString(),
      'lon': query.longitude.toString(),
      'limit': '5',
    });
    final response = await client.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode == 429) {
      throw const RepositoryException(
        RepositoryErrorCode.unavailable,
        'Hay muchas búsquedas en curso. Espera un momento y vuelve a intentar.',
      );
    }
    if (response.statusCode != 200) {
      throw const RepositoryException(
        RepositoryErrorCode.network,
        'El buscador no está disponible. Vuelve a intentar.',
      );
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data case {'features': final List features}) {
      return [for (final feature in features) ?_readPlace(feature)];
    }
    throw const FormatException('Invalid place search response');
  }

  PlaceMatch? _readPlace(Object? feature) {
    if (feature case {
      'geometry': {'coordinates': [final num lon, final num lat, ...]},
      'properties': final Map properties,
    }) {
      if (!validCoordinates(lat.toDouble(), lon.toDouble())) return null;
      String field(String key) => switch (properties[key]) {
        final String value => value.trim(),
        _ => '',
      };
      final street = [
        field('street'),
        field('housenumber'),
      ].where((s) => s.isNotEmpty).join(' ');
      final parts = {
        field('name'),
        street,
        field('district'),
        field('city'),
        field('state'),
        field('country'),
      }.where((s) => s.isNotEmpty).toList();
      if (parts.isEmpty) return null;
      return (
        location: PickupLocation(
          latitude: lat.toDouble(),
          longitude: lon.toDouble(),
          name: parts.first,
        ),
        address: parts.skip(1).join(', '),
      );
    }
    return null;
  }
}
