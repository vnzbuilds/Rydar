import 'package:latlong2/latlong.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_confidence.dart';
import 'package:rydar/data/routing/routing_provider.dart';
import 'package:rydar/data/routing/routing_result.dart';
import 'package:rydar/data/services/ncr_places_index.dart';

class PrecomputedCorridorRoutingProvider implements RoutingProvider {
  const PrecomputedCorridorRoutingProvider();

  @override
  String get providerName => 'precomputed_corridor';

  @override
  Future<RoutingResult?> getRoute({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  }) async {
    final distanceKm = await NcrPlacesIndex.calibratedRouteDistanceKm(
      pickup,
      dropoff,
    );
    if (distanceKm == null) return null;

    final rule = await NcrPlacesIndex.matchingCalibratedRoute(pickup, dropoff);
    if (rule?.hasProviderSpecificDistances ?? false) {
      // Let OSRM/GraphHopper draw the road path; fares use per-provider km.
      return null;
    }

    return RoutingResult(
      distanceKm: distanceKm,
      durationMin: _estimateDurationMin(distanceKm),
      polyline: [
        LatLng(pickup.latitude, pickup.longitude),
        LatLng(dropoff.latitude, dropoff.longitude),
      ],
      providerName: providerName,
      confidence: RoutingConfidence.high,
      usedFallback: false,
    );
  }

  static int _estimateDurationMin(double distanceKm) =>
      (distanceKm * 4.2 + 8).round();
}
