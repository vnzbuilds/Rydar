import 'package:rydar/data/fare/models/billed_distance_result.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_result.dart';
import 'package:rydar/data/services/ncr_places_index.dart';

/// Resolves provider-specific billed kilometers for fare estimation.
///
/// Map polyline distance comes from [RoutingResult]; fares may use a different
/// km when field samples exist in `places_ncr.json` → `providerDistancesKm`.
class BilledDistanceResolver {
  const BilledDistanceResolver();

  Future<BilledDistanceResult> resolve({
    required String providerCode,
    required LocationPoint pickup,
    required LocationPoint dropoff,
    required RoutingResult routing,
    CalibratedRouteRule? corridor,
  }) async {
    final rule =
        corridor ??
        await NcrPlacesIndex.matchingCalibratedRoute(pickup, dropoff);
    return resolveWithCorridor(
      providerCode: providerCode,
      routing: routing,
      corridor: rule,
    );
  }

  /// Synchronous resolve when corridor is already loaded.
  BilledDistanceResult resolveWithCorridor({
    required String providerCode,
    required RoutingResult routing,
    CalibratedRouteRule? corridor,
  }) {
    final code = providerCode.toLowerCase();

    if (corridor != null) {
      final providerKm = corridor.providerSpecificDistanceKm(code);
      if (providerKm != null) {
        return BilledDistanceResult(
          providerCode: code,
          billedDistanceKm: providerKm,
          source: BilledDistanceResult.sourceProviderCorridor,
          confidence: BilledDistanceResult.confidenceHigh,
          note:
              'Calibrated provider distance (${providerKm.toStringAsFixed(2)} km) '
              'for ${pickupDropoffLabel(corridor)}.',
        );
      }

      if (corridor.usesSharedCorridorDistanceOnly) {
        return BilledDistanceResult(
          providerCode: code,
          billedDistanceKm: corridor.distanceKm,
          source: BilledDistanceResult.sourceSharedCorridor,
          confidence: BilledDistanceResult.confidenceHigh,
          note:
              'Shared calibrated corridor distance '
              '(${corridor.distanceKm.toStringAsFixed(2)} km).',
        );
      }
    }

    if (routing.usedFallback || routing.providerName == 'haversine_fallback') {
      return BilledDistanceResult(
        providerCode: code,
        billedDistanceKm: routing.distanceKm,
        source: BilledDistanceResult.sourceHaversineFallback,
        confidence: BilledDistanceResult.confidenceLow,
        note: 'Straight-line routing fallback; fare may differ from provider apps.',
      );
    }

    final routingConfidence = switch (routing.providerName) {
      'graphhopper' => BilledDistanceResult.confidenceHigh,
      'precomputed_corridor' => BilledDistanceResult.confidenceHigh,
      'osrm' => BilledDistanceResult.confidenceMedium,
      _ => BilledDistanceResult.confidenceMedium,
    };

    return BilledDistanceResult(
      providerCode: code,
      billedDistanceKm: routing.distanceKm,
      source: BilledDistanceResult.sourceRouting,
      confidence: routingConfidence,
      note: 'Road route distance (${routing.sourceLabel}).',
    );
  }

  Future<Map<String, BilledDistanceResult>> resolveAll({
    required Iterable<String> providerCodes,
    required LocationPoint pickup,
    required LocationPoint dropoff,
    required RoutingResult routing,
  }) async {
    final corridor = await NcrPlacesIndex.matchingCalibratedRoute(
      pickup,
      dropoff,
    );
    return {
      for (final code in providerCodes)
        code.toLowerCase(): resolveWithCorridor(
          providerCode: code,
          routing: routing,
          corridor: corridor,
        ),
    };
  }

  static String pickupDropoffLabel(CalibratedRouteRule corridor) {
    return '${corridor.fromTokens.first} → ${corridor.toTokens.first} corridor';
  }
}
