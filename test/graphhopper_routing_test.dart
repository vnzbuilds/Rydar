import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/providers/graphhopper_routing_provider.dart';
import 'package:rydar/data/routing/routing_server_config.dart';
import 'package:rydar/data/routing/services/pin_snap_service.dart';

void main() {
  const pickup = LocationPoint(
    name: 'PITX',
    address: 'Parañaque',
    latitude: 14.5042,
    longitude: 121.0367,
  );
  const dropoff = LocationPoint(
    name: 'One Ayala',
    address: 'Makati',
    latitude: 14.5494,
    longitude: 121.0278,
  );

  test('GraphHopperRoutingProvider parses route response', () async {
    final client = MockClient((request) async {
      expect(request.url.path, endsWith('/route'));
      expect(request.url.query, contains('profile=motorcycle'));
      return http.Response(
        jsonEncode({
          'paths': [
            {
              'distance': 9123.4,
              'time': 720000,
              'points': {
                'type': 'LineString',
                'coordinates': [
                  [121.0367, 14.5042],
                  [121.0278, 14.5494],
                ],
              },
            },
          ],
        }),
        200,
      );
    });

    final provider = GraphHopperRoutingProvider(
      config: RoutingServerConfig(
        graphHopperBaseUrl: Uri.parse('http://localhost:8989'),
      ),
      client: client,
    );

    final result = await provider.getRoute(pickup: pickup, dropoff: dropoff);

    expect(result, isNotNull);
    expect(result!.providerName, 'graphhopper');
    expect(result.distanceKm, closeTo(9.1234, 0.001));
    expect(result.durationMin, 12);
    expect(result.polyline, [
      const LatLng(14.5042, 121.0367),
      const LatLng(14.5494, 121.0278),
    ]);
    expect(result.confidence.name, 'high');
  });

  test('GraphHopperRoutingProvider returns null when server is disabled', () async {
    final provider = GraphHopperRoutingProvider(
      config: const RoutingServerConfig(),
    );

    final result = await provider.getRoute(pickup: pickup, dropoff: dropoff);
    expect(result, isNull);
  });

  test('PinSnapService snaps pin to nearest road coordinate', () async {
    final client = MockClient((request) async {
      expect(request.url.path, endsWith('/nearest'));
      return http.Response(
        jsonEncode({
          'coordinates': [121.036511, 14.504106],
          'distance': 22.8,
        }),
        200,
      );
    });

    final snapper = PinSnapService(
      baseUrl: Uri.parse('http://localhost:8989'),
      client: client,
    );

    final snapped = await snapper.snap(pickup);
    expect(snapped.latitude, closeTo(14.504106, 0.000001));
    expect(snapped.longitude, closeTo(121.036511, 0.000001));
    expect(snapped.name, pickup.name);
  });

  test('PinSnapService keeps original pin when nearest fails', () async {
    final client = MockClient((_) async => http.Response('error', 500));
    final snapper = PinSnapService(
      baseUrl: Uri.parse('http://localhost:8989'),
      client: client,
    );

    final snapped = await snapper.snap(pickup);
    expect(snapped.latitude, pickup.latitude);
    expect(snapped.longitude, pickup.longitude);
  });
}
