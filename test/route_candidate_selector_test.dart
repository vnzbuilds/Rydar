import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:rydar/data/routing/services/route_candidate_selector.dart';

void main() {
  test('selectBest prefers main-road-like route over zigzag alternative', () {
    const start = LatLng(14.504, 121.036);
    const end = LatLng(14.549, 121.028);

    final corridor = RouteCandidate(
      distanceMeters: 9800,
      durationSeconds: 780,
      polyline: [
        start,
        const LatLng(14.520, 121.036),
        const LatLng(14.535, 121.032),
        const LatLng(14.545, 121.029),
        end,
      ],
    );

    final zigzag = RouteCandidate(
      distanceMeters: 9580,
      durationSeconds: 760,
      polyline: [
        start,
        const LatLng(14.505, 121.034),
        const LatLng(14.506, 121.038),
        const LatLng(14.508, 121.035),
        const LatLng(14.510, 121.039),
        const LatLng(14.512, 121.036),
        const LatLng(14.515, 121.040),
        const LatLng(14.518, 121.037),
        const LatLng(14.522, 121.041),
        const LatLng(14.526, 121.038),
        const LatLng(14.530, 121.042),
        const LatLng(14.535, 121.039),
        const LatLng(14.540, 121.043),
        const LatLng(14.545, 121.040),
        end,
      ],
    );

    final picked = RouteCandidateSelector.selectBest([zigzag, corridor]);
    expect(picked.distanceMeters, corridor.distanceMeters);
  });

  test('selectBest returns only candidate when one route is offered', () {
    const only = RouteCandidate(
      distanceMeters: 5000,
      durationSeconds: 600,
      polyline: [LatLng(14.5, 121.0), LatLng(14.55, 121.05)],
    );

    expect(RouteCandidateSelector.selectBest([only]), only);
  });
}
