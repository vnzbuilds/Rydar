import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/providers/graphhopper_routing_provider.dart';
import 'package:rydar/data/routing/providers/haversine_fallback_routing_provider.dart';
import 'package:rydar/data/routing/providers/osrm_routing_provider.dart';
import 'package:rydar/data/routing/providers/precomputed_corridor_routing_provider.dart';
import 'package:rydar/data/routing/routing_provider.dart';
import 'package:rydar/data/routing/routing_result.dart';
import 'package:rydar/data/routing/routing_server_config.dart';
import 'package:rydar/data/routing/services/osrm_nearest_service.dart';
import 'package:rydar/data/routing/services/pin_snap_service.dart';

class RoutingService {
  RoutingService({
    required List<RoutingProvider> providers,
    RoutingServerConfig? config,
    PinSnapService? pinSnapService,
    OsrmNearestService? osrmNearestService,
  }) : _providers = providers,
       _config = config ?? RoutingServerConfig.current,
       _pinSnapService = pinSnapService,
       _osrmNearestService = osrmNearestService ?? OsrmNearestService();

  final List<RoutingProvider> _providers;
  final RoutingServerConfig _config;
  final PinSnapService? _pinSnapService;
  final OsrmNearestService _osrmNearestService;

  Future<RoutingResult> route({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  }) async {
    final snapped = await _snapEndpoints(pickup: pickup, dropoff: dropoff);

    for (final provider in _providers) {
      try {
        final result = await provider.getRoute(
          pickup: snapped.pickup,
          dropoff: snapped.dropoff,
        );
        if (result != null) return result;
      } catch (_) {
        // Try the next provider in the chain.
      }
    }

    final fallback = await const HaversineFallbackRoutingProvider().getRoute(
      pickup: snapped.pickup,
      dropoff: snapped.dropoff,
    );
    return fallback!;
  }

  Future<({LocationPoint pickup, LocationPoint dropoff})> _snapEndpoints({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  }) async {
    if (_config.hasGraphHopper) {
      final baseUrl = _config.graphHopperBaseUrl!;
      final snapper = _pinSnapService ?? PinSnapService(baseUrl: baseUrl);
      final results = await Future.wait([
        snapper.snap(pickup),
        snapper.snap(dropoff),
      ]);
      return (pickup: results[0], dropoff: results[1]);
    }

    final results = await Future.wait([
      _osrmNearestService.snap(pickup),
      _osrmNearestService.snap(dropoff),
    ]);
    return (pickup: results[0], dropoff: results[1]);
  }
}

final routingServerConfigProvider = Provider<RoutingServerConfig>(
  (ref) => RoutingServerConfig.current,
);

final routingServiceProvider = Provider<RoutingService>((ref) {
  final config = ref.watch(routingServerConfigProvider);
  return RoutingService(
    config: config,
    providers: [
      const PrecomputedCorridorRoutingProvider(),
      if (config.hasGraphHopper)
        GraphHopperRoutingProvider(config: config),
      OsrmRoutingProvider(),
      const HaversineFallbackRoutingProvider(),
    ],
  );
});
