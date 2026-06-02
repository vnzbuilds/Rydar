import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/models/provider_quote.dart';
import 'package:rydar/data/models/quote_label.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/models/ride_search_request.dart';

/// Simulates RYDAR calling external provider quote APIs in parallel.
class MockProviderService {
  MockProviderService({this.networkDelay = const Duration(seconds: 3)});

  final Duration networkDelay;

  Future<List<ProviderQuote>> fetchQuotes(RideSearchRequest request) async {
    await Future<void>.delayed(networkDelay);
    return switch (request.mode) {
      RideMode.motorcycle => _motorcycleQuotes(request),
      RideMode.car when request.seatCount >= 6 => _sixSeatQuotes(request),
      RideMode.car => _carQuotes(request),
    };
  }

  List<ProviderQuote> _motorcycleQuotes(RideSearchRequest request) => [
        _quote(
          request: request,
          providerCode: 'sangka',
          providerName: 'Sangka',
          rideType: 'MotoTaxi Standard',
          estimatedFare: 89,
          etaMinutes: 3,
          label: QuoteLabel.fastest,
          brandColorValue: 0xFF22D3EE,
        ),
        _quote(
          request: request,
          providerCode: 'pick',
          providerName: 'Pick',
          rideType: 'Moto Premium',
          estimatedFare: 115,
          etaMinutes: 5,
          label: QuoteLabel.bestValue,
          brandColorValue: 0xFFA78BFA,
        ),
        _quote(
          request: request,
          providerCode: 'happyride',
          providerName: 'HappyRide',
          rideType: 'Moto Economy',
          estimatedFare: 72,
          etaMinutes: 8,
          label: QuoteLabel.cheapest,
          brandColorValue: 0xFFFB923C,
        ),
        _quote(
          request: request,
          providerCode: 'drivein',
          providerName: 'DriveIn',
          rideType: 'Moto Flex',
          estimatedFare: 95,
          etaMinutes: 6,
          label: QuoteLabel.none,
          brandColorValue: 0xFF34D399,
        ),
      ];

  List<ProviderQuote> _carQuotes(RideSearchRequest request) => [
        _quote(
          request: request,
          providerCode: 'movethem',
          providerName: 'MoveTHEM',
          rideType: 'Sedan Standard',
          estimatedFare: 220,
          etaMinutes: 6,
          label: QuoteLabel.fastest,
          brandColorValue: 0xFF60A5FA,
        ),
        _quote(
          request: request,
          providerCode: 'happyride',
          providerName: 'HappyRide',
          rideType: 'Economy Sedan',
          estimatedFare: 175,
          etaMinutes: 10,
          label: QuoteLabel.cheapest,
          brandColorValue: 0xFFFB923C,
        ),
        _quote(
          request: request,
          providerCode: 'pick',
          providerName: 'Pick',
          rideType: 'Premium Sedan',
          estimatedFare: 295,
          etaMinutes: 8,
          label: QuoteLabel.bestValue,
          brandColorValue: 0xFFA78BFA,
        ),
        _quote(
          request: request,
          providerCode: 'drivein',
          providerName: 'DriveIn',
          rideType: 'Hatchback',
          estimatedFare: 195,
          etaMinutes: 11,
          label: QuoteLabel.none,
          brandColorValue: 0xFF34D399,
        ),
        _quote(
          request: request,
          providerCode: 'peekride',
          providerName: 'PeekRide',
          rideType: 'SUV Compact',
          estimatedFare: 250,
          etaMinutes: 9,
          label: QuoteLabel.none,
          brandColorValue: 0xFF22D3EE,
        ),
      ];

  List<ProviderQuote> _sixSeatQuotes(RideSearchRequest request) => [
        _quote(
          request: request,
          providerCode: 'peekride',
          providerName: 'PeekRide',
          rideType: 'XL SUV 6-Seater',
          estimatedFare: 420,
          etaMinutes: 9,
          label: QuoteLabel.bestValue,
          brandColorValue: 0xFF34D399,
        ),
        _quote(
          request: request,
          providerCode: 'drivein',
          providerName: 'DriveIn',
          rideType: 'MPV 6-Seater',
          estimatedFare: 360,
          etaMinutes: 12,
          label: QuoteLabel.cheapest,
          brandColorValue: 0xFF22D3EE,
        ),
        _quote(
          request: request,
          providerCode: 'movethem',
          providerName: 'MoveTHEM',
          rideType: 'Premium 6-Seater',
          estimatedFare: 540,
          etaMinutes: 10,
          label: QuoteLabel.fastest,
          brandColorValue: 0xFF60A5FA,
        ),
      ];

  ProviderQuote _quote({
    required RideSearchRequest request,
    required String providerCode,
    required String providerName,
    required String rideType,
    required double estimatedFare,
    required int etaMinutes,
    required QuoteLabel label,
    required int brandColorValue,
  }) {
    return ProviderQuote(
      providerName: providerName,
      providerCode: providerCode,
      mode: request.mode,
      rideType: rideType,
      estimatedFare: estimatedFare,
      etaMinutes: etaMinutes,
      durationMinutes: request.durationMin,
      distanceKm: request.distanceKm,
      seatCount: request.seatCount,
      label: label,
      available: true,
      handoffRoute: '/provider/$providerCode',
      brandColor: Color(brandColorValue),
      bookingToken: 'tok_${providerCode}_${request.seatCount}_$etaMinutes',
    );
  }
}

final mockProviderServiceProvider = Provider<MockProviderService>(
  (ref) => MockProviderService(),
);
