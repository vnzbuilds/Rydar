import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_confidence.dart';
import 'package:rydar/data/routing/routing_provider.dart';
import 'package:rydar/data/routing/routing_result.dart';
import 'package:rydar/data/routing/routing_service.dart';

void main() {
  const pickup = LocationPoint(
    name: 'Pickup',
    address: 'Makati',
    latitude: 14.55,
    longitude: 121.02,
  );
  const dropoff = LocationPoint(
    name: 'Dropoff',
    address: 'Taguig',
    latitude: 14.56,
    longitude: 121.05,
  );

  test('RoutingService returns first successful provider result', () async {
    final service = RoutingService(
      providers: [
        _NullProvider('first'),
        _StaticProvider('second', distanceKm: 5.5),
        _StaticProvider('third', distanceKm: 9),
      ],
    );

    final result = await service.route(pickup: pickup, dropoff: dropoff);

    expect(result.providerName, 'second');
    expect(result.distanceKm, 5.5);
  });

  test('RoutingService falls through provider exceptions', () async {
    final service = RoutingService(
      providers: [
        _ThrowingProvider('broken'),
        _StaticProvider('safe', distanceKm: 7.25),
      ],
    );

    final result = await service.route(pickup: pickup, dropoff: dropoff);

    expect(result.providerName, 'safe');
    expect(result.distanceKm, 7.25);
  });
}

class _NullProvider implements RoutingProvider {
  _NullProvider(this.providerName);

  @override
  final String providerName;

  @override
  Future<RoutingResult?> getRoute({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  }) async => null;
}

class _ThrowingProvider implements RoutingProvider {
  _ThrowingProvider(this.providerName);

  @override
  final String providerName;

  @override
  Future<RoutingResult?> getRoute({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  }) async => throw StateError('boom');
}

class _StaticProvider implements RoutingProvider {
  _StaticProvider(this.providerName, {required this.distanceKm});

  @override
  final String providerName;

  final double distanceKm;

  @override
  Future<RoutingResult?> getRoute({
    required LocationPoint pickup,
    required LocationPoint dropoff,
  }) async {
    return RoutingResult(
      distanceKm: distanceKm,
      durationMin: 15,
      polyline: const [LatLng(14.55, 121.02), LatLng(14.56, 121.05)],
      providerName: providerName,
      confidence: RoutingConfidence.medium,
      usedFallback: false,
    );
  }
}
