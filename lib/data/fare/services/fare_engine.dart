import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/provider_brand_colors.dart';
import 'package:rydar/data/fare/models/billed_distance_result.dart';
import 'package:rydar/data/fare/models/fare_anchor.dart';
import 'package:rydar/data/fare/models/fare_calibration.dart';
import 'package:rydar/data/fare/models/fare_estimate.dart';
import 'package:rydar/data/fare/services/time_context.dart';
import 'package:rydar/data/fare/services/twg_ncr_moto_fare_matrix.dart';
import 'package:rydar/data/models/payment_method.dart';
import 'package:rydar/data/models/provider_quote.dart';
import 'package:rydar/data/models/quote_label.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/models/ride_search_request.dart';

/// On-device fare estimation using bundled calibration data (v2 algorithm).
class FareEngine {
  FareEngine({
    required FareCalibrationData calibrations,
    required TimeAdjustmentData timeAdjustments,
  }) : _calibrations = calibrations,
       _timeAdjustments = timeAdjustments;

  final FareCalibrationData _calibrations;
  final TimeAdjustmentData _timeAdjustments;

  static Future<FareEngine> loadFromAssets() async {
    final calibrations = await FareCalibrationData.loadFromAsset();
    final timeAdjustments = await TimeAdjustmentData.loadFromAsset();
    return FareEngine(
      calibrations: calibrations,
      timeAdjustments: timeAdjustments,
    );
  }

  FareEstimate estimate({
    required String providerCode,
    required PaymentMethod paymentMethod,
    required double distanceKm,
    DateTime? at,
    bool inNcr = true,
    bool usedHaversineDistance = true,
    BilledDistanceResult? billedDistance,
  }) {
    final paymentKey = paymentMethod.name;
    final provider = _calibrations.provider(providerCode);
    if (provider == null) {
      return FareEstimate(
        farePeso: _calibrations.hardMinimumFare.round(),
        confidence: FareConfidence.low,
        distanceKm: distanceKm,
        note: 'No calibration data for provider.',
      );
    }

    final anchors = provider.anchorsFor(paymentKey);
    if (anchors.isEmpty) {
      return FareEstimate(
        farePeso: _calibrations.hardMinimumFare.round(),
        confidence: FareConfidence.low,
        distanceKm: distanceKm,
        note: 'No calibration data for payment method.',
      );
    }

    final providerFloor = _providerMinimumFare(provider, paymentKey);

    final double base;
    final double adjustment;
    if (provider.pricingModel == 'twg_ncr_matrix') {
      base = TwgNcrMotoFareMatrix.fareBeforeRounding(distanceKm);
      adjustment = 0;
    } else {
      base = _baseDistanceFare(
        anchors: anchors,
        distanceKm: distanceKm,
        providerFloor: providerFloor,
        minimumFareDistanceKm: _calibrations.minimumFareDistanceKm,
        toleranceKm: _calibrations.knownAnchorToleranceKm,
      );
      final timeBlock = TimeContext.fromDateTime(at ?? DateTime.now());
      adjustment = _timeAdjustments.forProvider(
        providerCode,
        timeBlock.key,
      );
    }

    final rounded = (base + adjustment).round();
    final farePeso = _applyFloors(
      rounded,
      providerFloor: providerFloor,
      hardMinimum: _calibrations.hardMinimumFare.round(),
    );

    final confidence = _mergeConfidence(
      _confidenceFor(
        provider: provider,
        paymentKey: paymentKey,
        distanceKm: distanceKm,
        inNcr: inNcr,
        usedHaversineDistance: usedHaversineDistance,
        timeAdjustment: adjustment,
        firstAnchorKm: anchors.first.distanceKm,
        lastAnchorKm: anchors.last.distanceKm,
      ),
      billedDistance,
    );

    String? note;
    if (providerCode == 'moveit' && provider.pricingModel == 'twg_ncr_matrix') {
      note = 'TWG motorcycle taxi fare matrix.';
    } else if (providerCode == 'joyride' &&
        paymentKey == 'card' &&
        provider.cardConfidenceNote == 'low_cash_fallback') {
      note = 'Card data unavailable; using cash estimate.';
    }

    return FareEstimate(
      farePeso: farePeso,
      confidence: confidence,
      distanceKm: distanceKm,
      note: note,
      baseFareBeforeAdjustment: base,
      timeAdjustment: adjustment,
    );
  }

  List<ProviderQuote> quotesForRequest(
    RideSearchRequest request, {
    DateTime? at,
    bool inNcr = true,
    required double mapRouteKm,
    required Map<String, BilledDistanceResult> billedDistances,
  }) {
    if (request.mode != RideMode.motorcycle) return const [];

    final rawQuotes = <ProviderQuote>[];
    for (final provider in _calibrations.providers) {
      final billed = billedDistances[provider.providerCode] ??
          BilledDistanceResult(
            providerCode: provider.providerCode,
            billedDistanceKm: mapRouteKm,
            source: BilledDistanceResult.sourceRouting,
            confidence: BilledDistanceResult.confidenceMedium,
          );
      final usedHaversine =
          billed.source == BilledDistanceResult.sourceHaversineFallback;
      final fareResult = estimate(
        providerCode: provider.providerCode,
        paymentMethod: request.paymentMethod,
        distanceKm: billed.billedDistanceKm,
        at: at,
        inNcr: inNcr,
        usedHaversineDistance: usedHaversine,
        billedDistance: billed,
      );

      final paymentLabel = request.paymentMethod.displayName;
      final rideType = _rideTypeLabel(
        provider: provider,
        paymentLabel: paymentLabel,
        note: fareResult.note,
      );

      rawQuotes.add(
        ProviderQuote(
          providerName: provider.displayName,
          providerCode: provider.providerCode,
          mode: request.mode,
          rideType: rideType,
          estimatedFare: fareResult.farePeso.toDouble(),
          durationMinutes: request.durationMin,
          distanceKm: billed.billedDistanceKm,
          mapRouteKm: mapRouteKm,
          billedDistanceSource: billed.source,
          seatCount: request.seatCount,
          label: QuoteLabel.none,
          available: true,
          handoffRoute: '/provider/${provider.providerCode}',
          brandColor: ProviderBrandColors.forCode(provider.providerCode),
          confidence: fareResult.confidence,
          confidenceNote: _combinedNote(fareResult.note, billed),
        ),
      );
    }

    return _applyCheapestLabel(rawQuotes);
  }

  String? _combinedNote(String? fareNote, BilledDistanceResult billed) {
    final parts = <String>[
      if (billed.note != null && billed.note!.isNotEmpty) billed.note!,
      if (fareNote != null && fareNote.isNotEmpty) fareNote,
    ];
    if (parts.isEmpty) return null;
    return parts.join(' ');
  }

  /// Exposed for unit tests.
  @visibleForTesting
  double baseDistanceFare({
    required List<FareAnchor> anchors,
    required double distanceKm,
    required int providerFloor,
  }) {
    return _baseDistanceFare(
      anchors: anchors,
      distanceKm: distanceKm,
      providerFloor: providerFloor,
      minimumFareDistanceKm: _calibrations.minimumFareDistanceKm,
      toleranceKm: _calibrations.knownAnchorToleranceKm,
    );
  }

  double _baseDistanceFare({
    required List<FareAnchor> anchors,
    required double distanceKm,
    required int providerFloor,
    required double minimumFareDistanceKm,
    required double toleranceKm,
  }) {
    final points = [...anchors]
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    final firstAnchor = points.first;

    if (distanceKm <= minimumFareDistanceKm) {
      return providerFloor.toDouble();
    }

    if (distanceKm < firstAnchor.distanceKm) {
      return _interpolate(
        d1: minimumFareDistanceKm,
        f1: providerFloor.toDouble(),
        d2: firstAnchor.distanceKm,
        f2: firstAnchor.fare,
        d: distanceKm,
      );
    }

    double? closestAnchorDelta;
    double? closestAnchorFare;

    for (final anchor in points) {
      final delta = (distanceKm - anchor.distanceKm).abs();
      if (delta <= toleranceKm &&
          (closestAnchorDelta == null || delta < closestAnchorDelta)) {
        closestAnchorDelta = delta;
        closestAnchorFare = anchor.fare;
      }
    }
    if (closestAnchorFare != null) return closestAnchorFare;

    for (var i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      if (distanceKm >= a.distanceKm && distanceKm <= b.distanceKm) {
        return _interpolate(
          d1: a.distanceKm,
          f1: a.fare,
          d2: b.distanceKm,
          f2: b.fare,
          d: distanceKm,
        );
      }
    }

    final penultimate = points[points.length - 2];
    final last = points.last;
    return _interpolate(
      d1: penultimate.distanceKm,
      f1: penultimate.fare,
      d2: last.distanceKm,
      f2: last.fare,
      d: distanceKm,
    );
  }

  double _interpolate({
    required double d1,
    required double f1,
    required double d2,
    required double f2,
    required double d,
  }) {
    if (d2 == d1) return f1;
    return f1 + ((f2 - f1) / (d2 - d1)) * (d - d1);
  }

  int _providerMinimumFare(
    ProviderFareCalibration provider,
    String paymentKey,
  ) {
    final floor = provider.minimumFor(paymentKey);
    return floor < _calibrations.hardMinimumFare.round()
        ? _calibrations.hardMinimumFare.round()
        : floor;
  }

  int _applyFloors(
    int rounded, {
    required int providerFloor,
    required int hardMinimum,
  }) {
    return [
      rounded,
      hardMinimum,
      providerFloor,
    ].reduce((a, b) => a > b ? a : b);
  }

  FareConfidence _mergeConfidence(
    FareConfidence fareConfidence,
    BilledDistanceResult? billed,
  ) {
    if (billed == null) return fareConfidence;
    final billedConfidence = switch (billed.confidence) {
      BilledDistanceResult.confidenceHigh => FareConfidence.high,
      BilledDistanceResult.confidenceMedium => FareConfidence.medium,
      _ => FareConfidence.low,
    };
    return _lowerConfidence(fareConfidence, billedConfidence);
  }

  FareConfidence _lowerConfidence(FareConfidence a, FareConfidence b) {
    const rank = {
      FareConfidence.high: 0,
      FareConfidence.medium: 1,
      FareConfidence.low: 2,
    };
    return (rank[a]! >= rank[b]!) ? a : b;
  }

  FareConfidence _confidenceFor({
    required ProviderFareCalibration provider,
    required String paymentKey,
    required double distanceKm,
    required bool inNcr,
    required bool usedHaversineDistance,
    required double timeAdjustment,
    required double firstAnchorKm,
    required double lastAnchorKm,
  }) {
    var confidence = FareConfidence.high;

    if (distanceKm <= _calibrations.minimumFareDistanceKm) {
      confidence = FareConfidence.low;
    } else if (distanceKm < firstAnchorKm) {
      confidence = FareConfidence.medium;
    } else if (distanceKm > lastAnchorKm) {
      confidence = FareConfidence.low;
    }

    if (provider.providerCode == 'moveit' &&
        provider.pricingModel == 'twg_ncr_matrix') {
      if (!inNcr || usedHaversineDistance) {
        confidence = confidence == FareConfidence.high
            ? FareConfidence.medium
            : FareConfidence.low;
      }
      return confidence;
    }

    if (provider.providerCode == 'moveit' && timeAdjustment != 0) {
      confidence = confidence == FareConfidence.high
          ? FareConfidence.medium
          : confidence;
    }

    if (provider.providerCode == 'joyride' &&
        paymentKey == 'card' &&
        provider.cardConfidenceNote == 'low_cash_fallback') {
      confidence = FareConfidence.low;
    }

    if (!inNcr || usedHaversineDistance) {
      confidence = confidence == FareConfidence.high
          ? FareConfidence.medium
          : FareConfidence.low;
    }

    return confidence;
  }

  String _rideTypeLabel({
    required ProviderFareCalibration provider,
    required String paymentLabel,
    String? note,
  }) {
    if (note != null) return 'MotoTaxi $paymentLabel · $note';
    return 'MotoTaxi $paymentLabel Estimate';
  }

  List<ProviderQuote> _applyCheapestLabel(List<ProviderQuote> quotes) {
    if (quotes.isEmpty) return quotes;
    final cheapest = quotes.reduce(
      (a, b) => a.estimatedFare <= b.estimatedFare ? a : b,
    );
    return [
      for (final quote in quotes)
        quote.copyWith(
          label: quote.providerCode == cheapest.providerCode
              ? QuoteLabel.cheapest
              : QuoteLabel.none,
        ),
    ];
  }
}

final fareEngineProvider = Provider<FareEngine>((ref) {
  throw UnimplementedError('FareEngine must be overridden in ProviderScope');
});
