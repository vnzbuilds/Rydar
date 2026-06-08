import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_result.dart';

abstract interface class RoutingProvider {
  String get providerName;

  Future<RoutingResult?> getRoute({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  });
}
