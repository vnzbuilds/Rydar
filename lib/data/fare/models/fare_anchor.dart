class FareAnchor {
  const FareAnchor({required this.distanceKm, required this.fare});

  final double distanceKm;
  final double fare;

  factory FareAnchor.fromJson(Map<String, dynamic> json) {
    return FareAnchor(
      distanceKm: (json['distanceKm'] as num).toDouble(),
      fare: (json['fare'] as num).toDouble(),
    );
  }
}
