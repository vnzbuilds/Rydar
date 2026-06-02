import 'package:rydar/data/models/location_point.dart';

abstract final class MockLocations {
  static const currentLocation = LocationPoint(
    name: 'Current Location',
    address: 'Ayala Avenue, Makati City',
    latitude: 14.5547,
    longitude: 121.0244,
    isCurrentLocation: true,
  );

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

  static double estimateDistanceKm(LocationPoint from, LocationPoint to) {
    final latDiff = (from.latitude - to.latitude).abs();
    final lngDiff = (from.longitude - to.longitude).abs();
    return (latDiff + lngDiff) * 80 + 3.5;
  }

  static int estimateDurationMin(double distanceKm) =>
      (distanceKm * 4.2 + 8).round();
}
