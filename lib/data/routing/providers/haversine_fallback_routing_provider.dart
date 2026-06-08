import 'package:latlong2/latlong.dart';
import 'package:rydar/data/mock/mock_locations.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_confidence.dart';
import 'package:rydar/data/routing/routing_provider.dart';
import 'package:rydar/data/routing/routing_result.dart';

class HaversineFallbackRoutingProvider implements RoutingProvider {
  const HaversineFallbackRoutingProvider();

  @override
  String get providerName => 'haversine_fallback';

  @override
  Future<RoutingResult?> getRoute({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  }) async {
    final distanceKm = await MockLocations.estimateDistanceKm(pickup, dropoff);
    return RoutingResult(
      distanceKm: distanceKm,
      durationMin: MockLocations.estimateDurationMin(distanceKm),
      polyline: [
        LatLng(pickup.latitude, pickup.longitude),
        LatLng(dropoff.latitude, dropoff.longitude),
      ],
      providerName: providerName,
      confidence: RoutingConfidence.low,
      usedFallback: true,
    );
  }
}
