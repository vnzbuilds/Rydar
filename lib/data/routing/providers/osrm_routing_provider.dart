import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_confidence.dart';
import 'package:rydar/data/routing/routing_provider.dart';
import 'package:rydar/data/routing/routing_result.dart';
import 'package:rydar/data/routing/services/route_candidate_selector.dart';

class OsrmRoutingProvider implements RoutingProvider {
  OsrmRoutingProvider({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  @override
  String get providerName => 'osrm';

  @override
  Future<RoutingResult?> getRoute({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  }) async {
    final coordinates = [
      '${pickup.longitude},${pickup.latitude}',
      '${dropoff.longitude},${dropoff.latitude}',
    ].join(';');

    final uri =
        Uri.https('router.project-osrm.org', '/route/v1/driving/$coordinates', {
          // 'simplified' keeps the road shape for the preview while shipping far
          // fewer points to paint. Distance/duration come from route metrics
          // below, not geometry, so fare math is unaffected.
          'overview': 'simplified',
          'geometries': 'geojson',
          'alternatives': 'true',
          'steps': 'false',
        });

    final response = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (json['code'] != 'Ok') return null;
    final routes = json['routes'];
    if (routes is! List || routes.isEmpty) return null;

    final candidates = <RouteCandidate>[];
    for (final raw in routes) {
      if (raw is! Map<String, dynamic>) continue;
      final candidate = _parseRoute(raw);
      if (candidate != null) candidates.add(candidate);
    }
    if (candidates.isEmpty) return null;

    final best = RouteCandidateSelector.selectBest(candidates);

    return RoutingResult(
      distanceKm: best.distanceKm,
      durationMin: best.durationMin,
      polyline: best.polyline,
      providerName: providerName,
      confidence: RoutingConfidence.medium,
      usedFallback: false,
    );
  }

  RouteCandidate? _parseRoute(Map<String, dynamic> route) {
    final distanceMeters = (route['distance'] as num?)?.toDouble();
    final durationSeconds = (route['duration'] as num?)?.toDouble();
    if (distanceMeters == null || durationSeconds == null) return null;

    final coordinatesRaw =
        (((route['geometry'] as Map<String, dynamic>?)?['coordinates'])
            as List<dynamic>?) ??
        const [];
    final points = <LatLng>[
      for (final raw in coordinatesRaw)
        if (raw is List && raw.length >= 2)
          LatLng((raw[1] as num).toDouble(), (raw[0] as num).toDouble()),
    ];

    return RouteCandidate(
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      polyline: points,
    );
  }
}
