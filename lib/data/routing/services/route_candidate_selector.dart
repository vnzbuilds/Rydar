import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Picks the route that best matches NCR motorcycle-taxi corridors (main roads,
/// fewer alley shortcuts) when multiple OSRM/GraphHopper paths are available.
class RouteCandidate {
  const RouteCandidate({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.polyline,
  });

  final double distanceMeters;
  final double durationSeconds;
  final List<LatLng> polyline;

  double get distanceKm => distanceMeters / 1000;
  int get durationMin => (durationSeconds / 60).round().clamp(1, 24 * 60);
}

abstract final class RouteCandidateSelector {
  static const _durationSlack = 1.18;
  static const _distance = Distance();

  /// Lower score = better corridor (main-road-like) route.
  static double corridorScore(RouteCandidate candidate) {
    if (candidate.polyline.length < 2) return 0;

    final turns = _countSharpTurns(candidate.polyline);
    final avgSegmentM = _averageSegmentMeters(candidate.polyline);
    final sinuosity = _sinuosity(candidate.polyline);

    // Penalize alley-style zigzag; reward long straight segments on arterials.
    return turns * 4.0 - avgSegmentM * 0.0035 + (sinuosity - 1.0) * 10.0;
  }

  static RouteCandidate selectBest(List<RouteCandidate> candidates) {
    if (candidates.isEmpty) {
      throw ArgumentError('At least one route candidate is required');
    }
    if (candidates.length == 1) return candidates.first;

    final minDuration = candidates
        .map((c) => c.durationSeconds)
        .reduce(math.min);
    final eligible = candidates
        .where((c) => c.durationSeconds <= minDuration * _durationSlack)
        .toList();

    final pool = eligible.isEmpty ? candidates : eligible;
    return pool.reduce(
      (best, next) => corridorScore(next) < corridorScore(best) ? next : best,
    );
  }

  static int _countSharpTurns(List<LatLng> points, {double thresholdDeg = 32}) {
    if (points.length < 3) return 0;

    var turns = 0;
    for (var i = 1; i < points.length - 1; i++) {
      final bearingBefore = _bearing(points[i - 1], points[i]);
      final bearingAfter = _bearing(points[i], points[i + 1]);
      final delta = _angleDelta(bearingBefore, bearingAfter).abs();
      if (delta >= thresholdDeg) turns++;
    }
    return turns;
  }

  static double _averageSegmentMeters(List<LatLng> points) {
    if (points.length < 2) return 0;
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += _distance(points[i - 1], points[i]);
    }
    return total / (points.length - 1);
  }

  static double _sinuosity(List<LatLng> points) {
    if (points.length < 2) return 1;

    var pathM = 0.0;
    for (var i = 1; i < points.length; i++) {
      pathM += _distance(points[i - 1], points[i]);
    }
    final chordM = _distance(points.first, points.last);
    if (chordM < 1) return 1;
    return pathM / chordM;
  }

  static double _bearing(LatLng from, LatLng to) {
    final lat1 = from.latitudeInRad;
    final lat2 = to.latitudeInRad;
    final dLon = to.longitudeInRad - from.longitudeInRad;
    final y = math.sin(dLon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    return math.atan2(y, x) * 180 / math.pi;
  }

  static double _angleDelta(double a, double b) {
    var delta = b - a;
    while (delta > 180) {
      delta -= 360;
    }
    while (delta < -180) {
      delta += 360;
    }
    return delta;
  }
}
