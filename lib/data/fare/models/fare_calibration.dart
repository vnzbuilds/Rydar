import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:rydar/data/fare/models/fare_anchor.dart';

class ProviderFareCalibration {
  const ProviderFareCalibration({
    required this.providerCode,
    required this.displayName,
    required this.minimumFares,
    required this.anchorsByPayment,
    this.brandColorValue,
    this.cardConfidenceNote,
    this.pricingModel,
  });

  final String providerCode;
  final String displayName;
  final Map<String, int> minimumFares;
  final Map<String, List<FareAnchor>> anchorsByPayment;
  final int? brandColorValue;
  final String? cardConfidenceNote;

  /// When `twg_ncr_matrix`, fare uses [TwgNcrMotoFareMatrix] instead of anchors.
  final String? pricingModel;

  List<FareAnchor> anchorsFor(String paymentKey) =>
      anchorsByPayment[paymentKey] ?? const [];

  int minimumFor(String paymentKey) =>
      minimumFares[paymentKey] ?? FareCalibrationData.defaultHardMinimumFare.round();
}

class FareCalibrationData {
  FareCalibrationData({
    required this.region,
    required this.hardMinimumFare,
    required this.minimumFareDistanceKm,
    required this.knownAnchorToleranceKm,
    required this.providers,
  });

  static const defaultHardMinimumFare = 50.0;
  static const defaultMinimumFareDistanceKm = 2.0;
  static const defaultKnownAnchorToleranceKm = 0.25;

  final String region;
  final double hardMinimumFare;
  final double minimumFareDistanceKm;
  final double knownAnchorToleranceKm;
  final List<ProviderFareCalibration> providers;

  ProviderFareCalibration? provider(String code) {
    final normalized = code.toLowerCase();
    for (final p in providers) {
      if (p.providerCode == normalized) return p;
    }
    return null;
  }

  factory FareCalibrationData.fromJson(Map<String, dynamic> json) {
    final providerList = (json['providers'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(_providerFromJson)
        .toList();

    return FareCalibrationData(
      region: json['region'] as String? ?? 'NCR',
      hardMinimumFare:
          (json['hardMinimumFare'] as num?)?.toDouble() ??
          defaultHardMinimumFare,
      minimumFareDistanceKm:
          (json['minimumFareDistanceKm'] as num?)?.toDouble() ??
          defaultMinimumFareDistanceKm,
      knownAnchorToleranceKm:
          (json['knownAnchorToleranceKm'] as num?)?.toDouble() ??
          defaultKnownAnchorToleranceKm,
      providers: providerList,
    );
  }

  static ProviderFareCalibration _providerFromJson(Map<String, dynamic> json) {
    final paymentMethods =
        (json['paymentMethods'] as Map<String, dynamic>?) ?? {};
    final anchorsByPayment = <String, List<FareAnchor>>{};
    for (final entry in paymentMethods.entries) {
      anchorsByPayment[entry.key] = (entry.value as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(FareAnchor.fromJson)
          .toList();
    }

    final minimumRaw = (json['minimumFares'] as Map<String, dynamic>?) ?? {};
    final minimumFares = minimumRaw.map(
      (key, value) => MapEntry(key, (value as num).round()),
    );

    return ProviderFareCalibration(
      providerCode: json['providerCode'] as String,
      displayName: json['displayName'] as String,
      minimumFares: minimumFares,
      anchorsByPayment: anchorsByPayment,
      brandColorValue: json['brandColor'] as int?,
      cardConfidenceNote: json['cardConfidence'] as String?,
      pricingModel: json['pricingModel'] as String?,
    );
  }

  static Future<FareCalibrationData> loadFromAsset([
    String assetPath = 'assets/data/fare_calibrations.json',
  ]) async {
    final raw = await rootBundle.loadString(assetPath);
    return FareCalibrationData.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }
}

class TimeAdjustmentData {
  TimeAdjustmentData({required this.adjustments});

  final Map<String, Map<String, double>> adjustments;

  double forProvider(String providerCode, String timeBlock) {
    final provider = adjustments[providerCode.toLowerCase()];
    if (provider == null) return 0;
    return provider[timeBlock.toLowerCase()] ?? 0;
  }

  factory TimeAdjustmentData.fromJson(Map<String, dynamic> json) {
    final raw = (json['adjustments'] as Map<String, dynamic>?) ?? {};
    final parsed = <String, Map<String, double>>{};
    for (final providerEntry in raw.entries) {
      final blockMap = (providerEntry.value as Map<String, dynamic>).map(
        (block, value) => MapEntry(block, (value as num).toDouble()),
      );
      parsed[providerEntry.key] = blockMap;
    }
    return TimeAdjustmentData(adjustments: parsed);
  }

  static Future<TimeAdjustmentData> loadFromAsset([
    String assetPath = 'assets/data/time_adjustments.json',
  ]) async {
    final raw = await rootBundle.loadString(assetPath);
    return TimeAdjustmentData.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }
}
