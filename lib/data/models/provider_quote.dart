import 'package:flutter/material.dart';
import 'package:rydar/data/fare/models/fare_estimate.dart';
import 'package:rydar/data/models/quote_label.dart';
import 'package:rydar/data/models/ride_mode.dart';

/// Provider fare estimate shown on the comparison screen.
class ProviderQuote {
  const ProviderQuote({
    required this.providerName,
    required this.providerCode,
    required this.mode,
    required this.rideType,
    required this.estimatedFare,
    required this.durationMinutes,
    required this.distanceKm,
    required this.seatCount,
    required this.label,
    required this.available,
    required this.handoffRoute,
    this.mapRouteKm,
    this.billedDistanceSource,
    this.brandColor,
    this.confidence,
    this.confidenceNote,
  });

  final String providerName;
  final String providerCode;
  final RideMode mode;
  final String rideType;
  final double estimatedFare;
  final int durationMinutes;
  /// Billed km used for fare (may differ from [mapRouteKm]).
  final double distanceKm;
  final int seatCount;
  final QuoteLabel label;
  final bool available;
  final String handoffRoute;

  /// Road-routing km shown on the map preview (shared across providers).
  final double? mapRouteKm;

  /// How [distanceKm] was chosen — see [BilledDistanceResult.source].
  final String? billedDistanceSource;
  final Color? brandColor;
  final FareConfidence? confidence;
  final String? confidenceNote;

  ProviderQuote copyWith({
    String? providerName,
    String? providerCode,
    RideMode? mode,
    String? rideType,
    double? estimatedFare,
    int? durationMinutes,
    double? distanceKm,
    int? seatCount,
    QuoteLabel? label,
    bool? available,
    String? handoffRoute,
    double? mapRouteKm,
    String? billedDistanceSource,
    Color? brandColor,
    FareConfidence? confidence,
    String? confidenceNote,
  }) {
    return ProviderQuote(
      providerName: providerName ?? this.providerName,
      providerCode: providerCode ?? this.providerCode,
      mode: mode ?? this.mode,
      rideType: rideType ?? this.rideType,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      distanceKm: distanceKm ?? this.distanceKm,
      seatCount: seatCount ?? this.seatCount,
      label: label ?? this.label,
      available: available ?? this.available,
      handoffRoute: handoffRoute ?? this.handoffRoute,
      mapRouteKm: mapRouteKm ?? this.mapRouteKm,
      billedDistanceSource: billedDistanceSource ?? this.billedDistanceSource,
      brandColor: brandColor ?? this.brandColor,
      confidence: confidence ?? this.confidence,
      confidenceNote: confidenceNote ?? this.confidenceNote,
    );
  }
}
