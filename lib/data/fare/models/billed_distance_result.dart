/// How a provider's fare distance was chosen (distinct from map routing).
class BilledDistanceResult {
  const BilledDistanceResult({
    required this.providerCode,
    required this.billedDistanceKm,
    required this.source,
    required this.confidence,
    this.note,
  });

  final String providerCode;
  final double billedDistanceKm;
  final String source;
  final String confidence;
  final String? note;

  static const sourceProviderCorridor = 'provider_corridor_distance';
  static const sourceSharedCorridor = 'shared_corridor_distance';
  static const sourceRouting = 'routing_distance';
  static const sourceHaversineFallback = 'haversine_fallback';

  static const confidenceHigh = 'high';
  static const confidenceMedium = 'medium';
  static const confidenceLow = 'low';

  bool get isProviderCorridor => source == sourceProviderCorridor;
  bool get isSharedCorridor => source == sourceSharedCorridor;
  bool get isRoutingBased =>
      source == sourceRouting || source == sourceHaversineFallback;
}
