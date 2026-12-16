import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../repositories/place_search_repository.dart';

final placeResultsProvider = FutureProvider.autoDispose
    .family<List<PlaceMatch>, PlaceQuery>((ref, query) {
      final client = http.Client();
      ref.onDispose(client.close);
      return PlaceSearchRepository(client).search(query);
    }, retry: (_, _) => null);
