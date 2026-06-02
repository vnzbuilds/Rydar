enum QuoteLabel {
  cheapest,
  fastest,
  bestValue,
  none,
}

extension QuoteLabelX on QuoteLabel {
  String get displayName => switch (this) {
        QuoteLabel.cheapest => 'Cheapest',
        QuoteLabel.fastest => 'Fastest',
        QuoteLabel.bestValue => 'Best Value',
        QuoteLabel.none => '',
      };
}
