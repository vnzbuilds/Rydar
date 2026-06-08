import 'package:rydar/data/models/location_point.dart';

/// A large venue (mall, terminal, airport) with curated gate/entrance pickup points.
class VenuePickupProfile {
  const VenuePickupProfile({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.searchTokens,
    required this.pickupPoints,
  });

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final List<String> searchTokens;
  final List<LocationPoint> pickupPoints;

  LocationPoint get asGeneralPoint => LocationPoint(
        name: name,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );

  bool matchesLabel(String label) {
    final lower = label.toLowerCase();
    if (lower.contains(name.toLowerCase())) return true;
    return searchTokens.any(lower.contains);
  }
}
