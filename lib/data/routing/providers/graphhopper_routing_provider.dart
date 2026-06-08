import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_confidence.dart';
import 'package:rydar/data/routing/routing_provider.dart';
import 'package:rydar/data/routing/routing_result.dart';
import 'package:rydar/data/routing/routing_server_config.dart';
import 'package:rydar/data/routing/services/route_candidate_selector.dart';

/// Self-hosted GraphHopper motorcycle routing (`/route` API).
class GraphHopperRoutingProvider implements RoutingProvider {
  GraphHopperRoutingProvider({
    required RoutingServerConfig config,
    http.Client? client,
  }) : _config = config,
       _client = client ?? http.Client();

  final RoutingServerConfig _config;
  final http.Client _client;

  @override
  String get providerName => 'graphhopper';

  @override
  Future<RoutingResult?> getRoute({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  }) async {
    final baseUrl = _config.graphHopperBaseUrl;
    if (baseUrl == null) return null;

    final query = StringBuffer()
      ..write('profile=${Uri.encodeQueryComponent(_config.profile)}')
      ..write('&algorithm=alternative_route')
      ..write('&alternative_route.max_paths=3')
      ..write('&points_encoded=false')
      ..write('&locale=en')
      ..write(
        '&point=${pickup.latitude},${pickup.longitude}',
      )
      ..write(
        '&point=${dropoff.latitude},${dropoff.longitude}',
      );

    final uri = baseUrl.replace(
      path: '${baseUrl.path}/route',
      query: query.toString(),
    );

    final response = await _client.get(uri).timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final paths = json['paths'];
    if (paths is! List || paths.isEmpty) return null;

    final candidates = <RouteCandidate>[];
    for (final raw in paths) {
      if (raw is! Map<String, dynamic>) continue;
      final candidate = _parsePath(raw);
      if (candidate != null) candidates.add(candidate);
    }
    if (candidates.isEmpty) return null;

    final best = RouteCandidateSelector.selectBest(candidates);

    return RoutingResult(
      distanceKm: best.distanceKm,
      durationMin: best.durationMin,
      polyline: best.polyline,
      providerName: providerName,
      confidence: RoutingConfidence.high,
      usedFallback: false,
    );
  }

  RouteCandidate? _parsePath(Map<String, dynamic> path) {
    final distanceMeters = (path['distance'] as num?)?.toDouble();
    final timeMs = (path['time'] as num?)?.toDouble();
    if (distanceMeters == null || timeMs == null) return null;

    final pointsRaw = path['points'] as Map<String, dynamic>?;
    final coordinates =
        (pointsRaw?['coordinates'] as List<dynamic>?) ?? const [];
    final polyline = <LatLng>[
      for (final raw in coordinates)
        if (raw is List && raw.length >= 2)
          LatLng((raw[1] as num).toDouble(), (raw[0] as num).toDouble()),
    ];

    return RouteCandidate(
      distanceMeters: distanceMeters,
      durationSeconds: timeMs / 1000,
      polyline: polyline,
    );
  }
}
