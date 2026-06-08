class LocationPoint {
  const LocationPoint({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.isCurrentLocation = false,
    this.venueName,
    this.venueId,
    this.pickupKind,
  });

  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final bool isCurrentLocation;

  /// Parent mall/terminal when this is a gate, entrance, or pod.
  final String? venueName;

  /// Stable id for bundled venue pickup catalogs.
  final String? venueId;

  /// entrance, gate, terminal, dropoff_zone, parking, bridge, etc.
  final String? pickupKind;

  bool get hasCoordinates => latitude.abs() > 1e-6 && longitude.abs() > 1e-6;

  bool get isSpecificPickupPoint =>
      venueId != null && venueName != null && venueName!.isNotEmpty;

  /// Single-line label for route text fields.
  String get displayLabel {
    if (isCurrentLocation) {
      return address.isEmpty
          ? 'Current Location'
          : 'Current Location — $address';
    }
    if (isSpecificPickupPoint) {
      return '$name — $venueName';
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

  /// Text to paste into Angkas / Move It / JoyRide pickup search.
  String get handoffSearchLabel {
    if (isSpecificPickupPoint) {
      return '$name, $venueName, $address';
    }
    return displayLabel;
  }

  String get pickupKindLabel => switch (pickupKind) {
        'entrance' => 'Entrance',
        'gate' => 'Gate',
        'terminal' => 'Terminal',
        'dropoff_zone' => 'Drop-off zone',
        'parking' => 'Parking',
        'bridge' => 'Walkway',
        'curb' => 'Curbside',
        _ => pickupKind != null ? pickupKind! : '',
      };

  LocationPoint copyWith({
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    bool? isCurrentLocation,
    String? venueName,
    String? venueId,
    String? pickupKind,
  }) {
    return LocationPoint(
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isCurrentLocation: isCurrentLocation ?? this.isCurrentLocation,
      venueName: venueName ?? this.venueName,
      venueId: venueId ?? this.venueId,
      pickupKind: pickupKind ?? this.pickupKind,
    );
  }
}
