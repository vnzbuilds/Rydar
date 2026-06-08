import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/ncr_places_index.dart';

/// Place autocomplete for pickup/dropoff (Nominatim + bundled NCR landmarks).
///
/// This service only resolves place names and coordinates. It does not store
/// or apply fares — pricing uses [RoutingService] + [FareEngine].
class PlaceSearchService {
  PlaceSearchService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _userAgent = 'RYDAR/1.0 (ride-comparison)';

  Future<List<LocationPoint>> search(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];

    final pickupPoints = await NcrPlacesIndex.searchPickupPoints(q);
    final excludedVenues = await NcrPlacesIndex.venueNamesWithPickupPoints();
    final local = await _localMatches(q, excludedVenues: excludedVenues);
    try {
      final remote = await _nominatimSearch(q);
      final filteredRemote = remote
          .where((p) => !_isGenericVenueOnly(p, excludedVenues))
          .toList();
      return _dedupe([...pickupPoints, ...local, ...filteredRemote])
          .take(12)
          .toList();
    } catch (e) {
      debugPrint('Place search failed: $e');
      return _dedupe([...pickupPoints, ...local]).take(10).toList();
    }
  }

  bool _isGenericVenueOnly(LocationPoint point, Set<String> venueNames) {
    final name = point.name.trim();
    return venueNames.any((v) => v.toLowerCase() == name.toLowerCase());
  }

  Future<List<LocationPoint>> _localMatches(
    String query, {
    required Set<String> excludedVenues,
  }) async {
    final lower = query.toLowerCase();
    final landmarks = await NcrPlacesIndex.landmarks();
    return landmarks
        .where(
          (p) =>
              !excludedVenues.contains(p.name) &&
              (p.name.toLowerCase().contains(lower) ||
                  p.address.toLowerCase().contains(lower)),
        )
        .toList();
  }

  Future<List<LocationPoint>> _nominatimSearch(String query) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': '$query, Metro Manila, Philippines',
      'format': 'json',
      'addressdetails': '1',
      'limit': '8',
      'countrycodes': 'ph',
      'viewbox': '120.90,14.85,121.15,14.35',
      'bounded': '1',
    });

    final response = await _client
        .get(
          uri,
          headers: const {
            'User-Agent': _userAgent,
            'Accept': 'application/json',
          },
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
    final address = parts.length > 1
        ? parts.sublist(1, parts.length.clamp(0, 4)).join(', ')
        : display;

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
