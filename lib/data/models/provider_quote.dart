import 'package:flutter/material.dart';
import 'package:rydar/data/models/quote_label.dart';
import 'package:rydar/data/models/ride_mode.dart';

/// Response from a simulated external provider API.
class ProviderQuote {
  const ProviderQuote({
    required this.providerName,
    required this.providerCode,
    required this.mode,
    required this.rideType,
    required this.estimatedFare,
    required this.etaMinutes,
    required this.durationMinutes,
    required this.distanceKm,
    required this.seatCount,
    required this.label,
    required this.available,
    required this.handoffRoute,
    this.brandColor,
    this.bookingToken,
  });

  final String providerName;
  final String providerCode;
  final RideMode mode;
  final String rideType;
  final double estimatedFare;
  final int etaMinutes;
  final int durationMinutes;
  final double distanceKm;
  final int seatCount;
  final QuoteLabel label;
  final bool available;
  final String handoffRoute;
  final Color? brandColor;
  final String? bookingToken;

  ProviderQuote copyWith({
    String? providerName,
    String? providerCode,
    RideMode? mode,
    String? rideType,
    double? estimatedFare,
    int? etaMinutes,
    int? durationMinutes,
    double? distanceKm,
    int? seatCount,
    QuoteLabel? label,
    bool? available,
    String? handoffRoute,
    Color? brandColor,
    String? bookingToken,
  }) {
    return ProviderQuote(
      providerName: providerName ?? this.providerName,
      providerCode: providerCode ?? this.providerCode,
      mode: mode ?? this.mode,
      rideType: rideType ?? this.rideType,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      distanceKm: distanceKm ?? this.distanceKm,
      seatCount: seatCount ?? this.seatCount,
      label: label ?? this.label,
      available: available ?? this.available,
      handoffRoute: handoffRoute ?? this.handoffRoute,
      brandColor: brandColor ?? this.brandColor,
      bookingToken: bookingToken ?? this.bookingToken,
    );
  }
}
