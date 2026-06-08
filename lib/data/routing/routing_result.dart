import 'package:latlong2/latlong.dart';
import 'package:rydar/data/routing/routing_confidence.dart';

class RoutingResult {
  const RoutingResult({
    required this.distanceKm,
    required this.durationMin,
    required this.polyline,
    required this.providerName,
    required this.confidence,
    required this.usedFallback,
  });

  final double distanceKm;
  final int durationMin;
  final List<LatLng> polyline;
  final String providerName;
  final RoutingConfidence confidence;
  final bool usedFallback;

  /// Same as [distanceKm] — road distance for map polyline and route footer.
  double get mapRouteKm => distanceKm;

  String get source => providerName;

  String get sourceLabel => switch (providerName) {
    'graphhopper' => 'Self-hosted motorcycle route',
    'osrm' => 'OSRM road route',
    'precomputed_corridor' => 'Calibrated corridor',
    'haversine_fallback' => 'Straight-line estimate',
    _ => providerName,
  };
}
