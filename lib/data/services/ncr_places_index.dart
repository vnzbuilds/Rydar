import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/venue_pickup_profile.dart';

class CalibratedRouteRule {
  const CalibratedRouteRule({
    required this.fromTokens,
    required this.toTokens,
    required this.distanceKm,
    this.providerDistancesKm = const {},
  });

  final List<String> fromTokens;
  final List<String> toTokens;

  /// Default billed km when no provider-specific value exists.
  final double distanceKm;

  /// App-reported billed km per provider (field samples).
  final Map<String, double> providerDistancesKm;

  bool get hasProviderSpecificDistances => providerDistancesKm.isNotEmpty;

  /// True when all providers on this corridor share [distanceKm] (legacy V3 routes).
  bool get usesSharedCorridorDistanceOnly => providerDistancesKm.isEmpty;

  /// Field-sample km for one provider, or null if not recorded.
  double? providerSpecificDistanceKm(String providerCode) {
    return providerDistancesKm[providerCode.toLowerCase()];
  }

  bool matches(LocationPoint from, LocationPoint to) {
    final route = '${from.displayLabel} ${to.displayLabel}'.toLowerCase();
    final fromHit = fromTokens.any(route.contains);
    final toHit = toTokens.any(route.contains);
    return fromHit && toHit;
  }

  double distanceForProvider(String providerCode) {
    final code = providerCode.toLowerCase();
    return providerDistancesKm[code] ?? distanceKm;
  }
}

/// NCR place index and bundled routing hints (coordinates only, no fares).
abstract final class NcrPlacesIndex {
  static List<LocationPoint>? _landmarkCache;
  static List<CalibratedRouteRule>? _routeCache;
  static List<VenuePickupProfile>? _venuePickupCache;
  static double? _roadDistanceFactor;

  static Future<List<LocationPoint>> landmarks() async {
    await _ensureLoaded();
    return _landmarkCache!;
  }

  static Future<List<VenuePickupProfile>> venuePickupProfiles() async {
    await _ensureLoaded();
    return _venuePickupCache!;
  }

  /// Curated gates, entrances, and terminals for autocomplete.
  static Future<List<LocationPoint>> searchPickupPoints(String query) async {
    await _ensureLoaded();
    final q = query.trim().toLowerCase();
    if (q.length < 2) return [];

    final matchedVenues = <VenuePickupProfile>[];
    final pointMatches = <LocationPoint>[];

    for (final venue in _venuePickupCache!) {
      final venueHit = venue.matchesLabel(q) ||
          venue.searchTokens.any((token) => token.contains(q) || q.contains(token));
      if (venueHit) matchedVenues.add(venue);

      for (final point in venue.pickupPoints) {
        final haystack =
            '${point.name} ${point.address} ${point.venueName}'.toLowerCase();
        if (haystack.contains(q)) pointMatches.add(point);
      }
    }

    final out = <LocationPoint>[];
    final seen = <String>{};

    void add(LocationPoint point) {
      final key =
          '${point.venueId}|${point.name}|${point.latitude.toStringAsFixed(5)}';
      if (seen.add(key)) out.add(point);
    }

    for (final venue in matchedVenues) {
      for (final point in venue.pickupPoints) {
        add(point);
      }
    }
    for (final point in pointMatches) {
      add(point);
    }

    return out;
  }

  static Future<Set<String>> venueNamesWithPickupPoints() async {
    await _ensureLoaded();
    return _venuePickupCache!.map((v) => v.name).toSet();
  }

  /// True when [point] is a general venue label and user should pick a gate.
  static Future<bool> needsPickupPointSelection(LocationPoint point) async {
    if (point.isSpecificPickupPoint || point.isCurrentLocation) return false;
    final venue = await matchingVenue(point);
    return venue != null && venue.pickupPoints.isNotEmpty;
  }

  static Future<VenuePickupProfile?> matchingVenue(LocationPoint point) async {
    await _ensureLoaded();
    if (point.venueId != null) {
      for (final venue in _venuePickupCache!) {
        if (venue.id == point.venueId) return venue;
      }
    }

    final label = point.displayLabel.toLowerCase();
    VenuePickupProfile? best;
    var bestScore = 0;

    for (final venue in _venuePickupCache!) {
      var score = 0;
      if (label.contains(venue.name.toLowerCase())) score += 3;
      for (final token in venue.searchTokens) {
        if (label.contains(token)) score += 2;
      }
      final distM = _haversineMeters(
        point.latitude,
        point.longitude,
        venue.latitude,
        venue.longitude,
      );
      if (distM < 350) score += 1;
      if (score > bestScore) {
        bestScore = score;
        best = venue;
      }
    }

    return bestScore >= 2 ? best : null;
  }

  static Future<List<LocationPoint>> nearestPickupPoints(
    double latitude,
    double longitude, {
    double radiusMeters = 300,
  }) async {
    await _ensureLoaded();
    final hits = <({LocationPoint point, double dist})>[];
    for (final venue in _venuePickupCache!) {
      for (final point in venue.pickupPoints) {
        final dist = _haversineMeters(
          latitude,
          longitude,
          point.latitude,
          point.longitude,
        );
        if (dist <= radiusMeters) {
          hits.add((point: point, dist: dist));
        }
      }
    }
    hits.sort((a, b) => a.dist.compareTo(b.dist));
    return hits.map((h) => h.point).toList();
  }

  static double _haversineMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371000.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _toRad(double deg) => deg * math.pi / 180;

  static Future<double> roadDistanceFactor() async {
    await _ensureLoaded();
    return _roadDistanceFactor ?? 1.45;
  }

  static Future<CalibratedRouteRule?> matchingCalibratedRoute(
    LocationPoint from,
    LocationPoint to,
  ) async {
    await _ensureLoaded();
    for (final rule in _routeCache!) {
      if (rule.matches(from, to) || rule.matches(to, from)) {
        return rule;
      }
    }
    return null;
  }

  static Future<double?> calibratedRouteDistanceKm(
    LocationPoint from,
    LocationPoint to,
  ) async {
    final rule = await matchingCalibratedRoute(from, to);
    return rule?.distanceKm;
  }

  /// @deprecated Prefer [BilledDistanceResolver] for fare distance.
  static Future<double?> providerBilledDistanceKm({
    required LocationPoint from,
    required LocationPoint to,
    required String providerCode,
  }) async {
    final rule = await matchingCalibratedRoute(from, to);
    if (rule == null) return null;
    return rule.providerSpecificDistanceKm(providerCode) ??
        (rule.usesSharedCorridorDistanceOnly ? rule.distanceKm : null);
  }

  static Future<void> _ensureLoaded() async {
    if (_landmarkCache != null) return;

    final raw = await rootBundle.loadString('assets/data/places_ncr.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;

    _roadDistanceFactor = (json['roadDistanceFactor'] as num?)?.toDouble();

    final list = (json['landmarks'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    _landmarkCache = [
      for (final item in list)
        LocationPoint(
          name: item['name'] as String,
          address: item['address'] as String? ?? '',
          latitude: (item['latitude'] as num).toDouble(),
          longitude: (item['longitude'] as num).toDouble(),
        ),
    ];

    final routes = (json['calibratedRoutes'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    _routeCache = [
      for (final item in routes)
        CalibratedRouteRule(
          fromTokens: (item['fromTokens'] as List<dynamic>)
              .map((e) => e.toString().toLowerCase())
              .toList(),
          toTokens: (item['toTokens'] as List<dynamic>)
              .map((e) => e.toString().toLowerCase())
              .toList(),
          distanceKm: (item['distanceKm'] as num).toDouble(),
          providerDistancesKm: _parseProviderDistances(
            item['providerDistancesKm'] as Map<String, dynamic>?,
          ),
        ),
    ];

    final venues = (json['venuePickupPoints'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    _venuePickupCache = [
      for (final item in venues) _parseVenuePickupProfile(item),
    ];
  }

  static VenuePickupProfile _parseVenuePickupProfile(Map<String, dynamic> item) {
    final id = item['id'] as String;
    final name = item['name'] as String;
    final address = item['address'] as String? ?? '';
    final latitude = (item['latitude'] as num).toDouble();
    final longitude = (item['longitude'] as num).toDouble();
    final searchTokens = (item['searchTokens'] as List<dynamic>? ?? [])
        .map((e) => e.toString().toLowerCase())
        .toList();
    final pointsRaw = (item['pickupPoints'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    return VenuePickupProfile(
      id: id,
      name: name,
      address: address,
      latitude: latitude,
      longitude: longitude,
      searchTokens: searchTokens,
      pickupPoints: [
        for (final point in pointsRaw)
          LocationPoint(
            name: point['name'] as String,
            address: point['address'] as String? ?? address,
            latitude: (point['latitude'] as num).toDouble(),
            longitude: (point['longitude'] as num).toDouble(),
            venueName: name,
            venueId: id,
            pickupKind: point['kind'] as String?,
          ),
      ],
    );
  }

  static Map<String, double> _parseProviderDistances(
    Map<String, dynamic>? raw,
  ) {
    if (raw == null) return const {};
    return {
      for (final entry in raw.entries)
        entry.key.toLowerCase(): (entry.value as num).toDouble(),
    };
  }

  /// Clears cached data (for tests).
  static void resetForTest() {
    _landmarkCache = null;
    _routeCache = null;
    _venuePickupCache = null;
    _roadDistanceFactor = null;
  }
}
