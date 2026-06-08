import 'dart:math' as math;

import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/ncr_places_index.dart';

abstract final class MockLocations {
  /// Placeholder until GPS reverse-geocode completes.
  static const unresolvedCurrentLocation = LocationPoint(
    name: 'Current Location',
    address: '',
    latitude: 0,
    longitude: 0,
    isCurrentLocation: true,
  );

  static bool isPlaceholderCurrentLocation(LocationPoint point) {
    if (!point.isCurrentLocation) return false;
    if (point.address.isEmpty) return true;
    if (point.address == 'Ayala Avenue, Makati City') return true;
    return point.latitude.abs() < 1e-6 && point.longitude.abs() < 1e-6;
  }

  static bool isUsableMapSeed(LocationPoint? point) {
    if (point == null) return false;
    if (!point.hasCoordinates) return false;
    return !isPlaceholderCurrentLocation(point);
  }

  /// @deprecated Use [unresolvedCurrentLocation] or a resolved GPS point.
  static const currentLocation = unresolvedCurrentLocation;

  static const recentDestinations = [
    LocationPoint(
      name: 'Ayala Triangle Gardens, Makati',
      address: 'Paseo de Roxas, Makati',
      latitude: 14.5578,
      longitude: 121.0254,
    ),
    LocationPoint(
      name: 'SM Mall of Asia, Pasay',
      address: 'Seaside Boulevard, Pasay',
      latitude: 14.5350,
      longitude: 120.9822,
    ),
    LocationPoint(
      name: 'Greenbelt 5, Makati',
      address: 'Legazpi Street, Makati',
      latitude: 14.5517,
      longitude: 121.0210,
    ),
    LocationPoint(
      name: 'Bonifacio High Street, BGC',
      address: 'Bonifacio Global City, Taguig',
      latitude: 14.5509,
      longitude: 121.0503,
    ),
    LocationPoint(
      name: 'NAIA Terminal 3',
      address: 'Pasay City, Metro Manila',
      latitude: 14.5086,
      longitude: 121.0198,
    ),
  ];

  static const savedHome = LocationPoint(
    name: 'Home',
    address: 'High Street, BGC, Taguig',
    latitude: 14.5511,
    longitude: 121.0502,
  );

  static const savedWork = LocationPoint(
    name: 'Office',
    address: 'Ayala Triangle Gardens, Makati',
    latitude: 14.5578,
    longitude: 121.0254,
  );

  static Future<double> estimateDistanceKm(
    LocationPoint from,
    LocationPoint to,
  ) async {
    final calibrated = await NcrPlacesIndex.calibratedRouteDistanceKm(
      from,
      to,
    );
    if (calibrated != null) return calibrated;

    final straightLineKm = _haversineKm(from, to);
    final factor = await NcrPlacesIndex.roadDistanceFactor();
    final roadAdjustedKm = straightLineKm * factor;
    return roadAdjustedKm.clamp(1.0, 60.0);
  }

  /// Sync preview estimate for UI before routing completes.
  static double estimateDistanceKmSync(LocationPoint from, LocationPoint to) {
    final straightLineKm = _haversineKm(from, to);
    return (straightLineKm * 1.45).clamp(1.0, 60.0);
  }

  static int estimateDurationMin(double distanceKm) =>
      (distanceKm * 4.2 + 8).round();

  static double _haversineKm(LocationPoint from, LocationPoint to) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(to.latitude - from.latitude);
    final dLng = _degToRad(to.longitude - from.longitude);
    final lat1 = _degToRad(from.latitude);
    final lat2 = _degToRad(to.latitude);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degToRad(double degrees) => degrees * math.pi / 180;
}
