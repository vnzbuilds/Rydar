/// LTFRB / TWG Metro Manila motorcycle taxi fare matrix.
///
/// Published by Move It in-app (base ₱50 first 2 km, ₱10/km through 7 km,
/// ₱15/km after 7 km). Cash and card use the same matrix in current data.
abstract final class TwgNcrMotoFareMatrix {
  static const baseFarePeso = 50;
  static const includedKm = 2.0;
  static const tier1RatePerKm = 10.0;
  static const tier1MaxKm = 7.0;
  static const tier2RatePerKm = 15.0;

  /// Fare in pesos before rounding (distance in km).
  static double fareBeforeRounding(double distanceKm) {
    if (distanceKm <= includedKm) return baseFarePeso.toDouble();
    if (distanceKm <= tier1MaxKm) {
      return baseFarePeso + tier1RatePerKm * (distanceKm - includedKm);
    }
    final tier1Total = tier1RatePerKm * (tier1MaxKm - includedKm);
    return baseFarePeso + tier1Total + tier2RatePerKm * (distanceKm - tier1MaxKm);
  }

  static int farePeso(double distanceKm) => fareBeforeRounding(distanceKm).round();
}
