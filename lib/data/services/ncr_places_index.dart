import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:rydar/data/models/location_point.dart';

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
  static double? _roadDistanceFactor;

  static Future<List<LocationPoint>> landmarks() async {
    await _ensureLoaded();
    return _landmarkCache!;
  }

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
    _roadDistanceFactor = null;
  }
}
