import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/mock/mock_locations.dart';

/// Place autocomplete (OpenStreetMap Nominatim, Philippines-biased).
class PlaceSearchService {
  PlaceSearchService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _userAgent = 'RYDAR/1.0 (ride-comparison-demo)';

  static final _localPlaces = [
    ...MockLocations.recentDestinations,
    MockLocations.savedHome,
    MockLocations.savedWork,
    const LocationPoint(
      name: 'Ayala Malls Manila Bay',
      address: 'Diosdado Macapagal Blvd, Pasay',
      latitude: 14.5312,
      longitude: 120.9831,
    ),
    const LocationPoint(
      name: 'One Ayala',
      address: 'Ayala Avenue, Makati',
      latitude: 14.5494,
      longitude: 121.0278,
    ),
    const LocationPoint(
      name: 'Ayala Center Cebu',
      address: 'Cebu Business Park, Cebu City',
      latitude: 10.3173,
      longitude: 123.9058,
    ),
    const LocationPoint(
      name: 'Ayala Malls Vertis North',
      address: 'North Avenue, Quezon City',
      latitude: 14.6542,
      longitude: 121.0355,
    ),
    const LocationPoint(
      name: 'Ayala Malls The 30th',
      address: 'Meralco Ave, Pasig',
      latitude: 14.5798,
      longitude: 121.0635,
    ),
    const LocationPoint(
      name: 'Greenbelt 5, Makati',
      address: 'Legazpi Street, Makati',
      latitude: 14.5517,
      longitude: 121.0210,
    ),
    const LocationPoint(
      name: 'Glorietta, Makati',
      address: 'Ayala Center, Makati',
      latitude: 14.5511,
      longitude: 121.0265,
    ),
    const LocationPoint(
      name: 'Trinoma',
      address: 'North Avenue, Quezon City',
      latitude: 14.6537,
      longitude: 121.0342,
    ),
    const LocationPoint(
      name: 'UP Town Center',
      address: 'Katipunan Ave, Quezon City',
      latitude: 14.6495,
      longitude: 121.0758,
    ),
    const LocationPoint(
      name: 'BGC High Street',
      address: 'Bonifacio Global City, Taguig',
      latitude: 14.5509,
      longitude: 121.0503,
    ),
  ];

  Future<List<LocationPoint>> search(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];

    final local = _localMatches(q);
    try {
      final remote = await _nominatimSearch(q);
      return _dedupe([...local, ...remote]).take(10).toList();
    } catch (e) {
      debugPrint('Place search failed: $e');
      return local.take(8).toList();
    }
  }

  List<LocationPoint> _localMatches(String query) {
    final lower = query.toLowerCase();
    return _localPlaces
        .where(
          (p) =>
              p.name.toLowerCase().contains(lower) ||
              p.address.toLowerCase().contains(lower),
        )
        .toList();
  }

  Future<List<LocationPoint>> _nominatimSearch(String query) async {
    final uri = Uri.https(
      'nominatim.openstreetmap.org',
      '/search',
      {
        'q': '$query, Philippines',
        'format': 'json',
        'addressdetails': '1',
        'limit': '8',
        'countrycodes': 'ph',
      },
    );

    final response = await _client
        .get(
          uri,
          headers: const {'User-Agent': _userAgent, 'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) return [];

    final list = jsonDecode(response.body) as List<dynamic>;
    return list.map(_fromNominatim).whereType<LocationPoint>().toList();
  }

  LocationPoint? _fromNominatim(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    final lat = double.tryParse(raw['lat']?.toString() ?? '');
    final lon = double.tryParse(raw['lon']?.toString() ?? '');
    if (lat == null || lon == null) return null;

    final display = raw['display_name']?.toString() ?? '';
    if (display.isEmpty) return null;

    final parts = display.split(', ');
    final name = parts.first;
    final address = parts.length > 1 ? parts.sublist(1, parts.length.clamp(0, 4)).join(', ') : display;

    return LocationPoint(
      name: name,
      address: address,
      latitude: lat,
      longitude: lon,
    );
  }

  List<LocationPoint> _dedupe(List<LocationPoint> items) {
    final seen = <String>{};
    final out = <LocationPoint>[];
    for (final item in items) {
      final key = '${item.name}|${item.latitude.toStringAsFixed(4)}';
      if (seen.add(key)) out.add(item);
    }
    return out;
  }
}
