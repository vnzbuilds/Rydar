class LocationPoint {
  const LocationPoint({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.isCurrentLocation = false,
  });

  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final bool isCurrentLocation;

  bool get hasCoordinates => latitude.abs() > 1e-6 && longitude.abs() > 1e-6;

  /// Single-line label for route text fields.
  String get displayLabel {
    if (isCurrentLocation) {
      return address.isEmpty
          ? 'Current Location'
          : 'Current Location — $address';
    }
    if (name.isNotEmpty && address.isNotEmpty && address != name) {
      if (address.toLowerCase().contains(name.toLowerCase())) {
        return address;
      }
      return '$name — $address';
    }
    if (address.isEmpty || address == name) return name;
    return '$name, $address';
  }

  LocationPoint copyWith({
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    bool? isCurrentLocation,
  }) {
    return LocationPoint(
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isCurrentLocation: isCurrentLocation ?? this.isCurrentLocation,
    );
  }
}
