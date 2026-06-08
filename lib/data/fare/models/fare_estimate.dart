enum FareConfidence {
  high,
  medium,
  low;

  String get label => switch (this) {
    FareConfidence.high => 'High',
    FareConfidence.medium => 'Medium',
    FareConfidence.low => 'Low',
  };
}

class FareEstimate {
  const FareEstimate({
    required this.farePeso,
    required this.confidence,
    required this.distanceKm,
    this.note,
    this.baseFareBeforeAdjustment,
    this.timeAdjustment,
  });

  final int farePeso;
  final FareConfidence confidence;
  final double distanceKm;
  final String? note;
  final double? baseFareBeforeAdjustment;
  final double? timeAdjustment;
}
