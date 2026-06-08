import 'package:flutter/material.dart';
import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/provider_quote.dart';
import 'package:rydar/data/models/quote_label.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/storage/saved_places_storage.dart';

/// JSON helpers for Supabase `ride_activity` rows.
abstract final class RideActivityJson {
  static Map<String, dynamic> encodeRow(BookingRecord record) {
    return {
      'provider_code': record.payload.providerCode,
      'provider_name': record.payload.providerName,
      'pickup': SavedPlacesJson.locationToJson(record.payload.pickup),
      'dropoff': SavedPlacesJson.locationToJson(record.payload.dropoff),
      'fare': record.payload.quote.estimatedFare,
      'payment_method': record.paymentMethod,
      'opened_at': record.confirmedAt.toUtc().toIso8601String(),
      'details': encodeDetails(record),
    };
  }

  static Map<String, dynamic> encodeDetails(BookingRecord record) {
    final quote = record.payload.quote;
    return {
      'local_id': record.id,
      'mode': record.payload.mode.name,
      'seat_count': record.payload.seatCount,
      'quote': {
        'provider_name': quote.providerName,
        'provider_code': quote.providerCode,
        'mode': quote.mode.name,
        'ride_type': quote.rideType,
        'estimated_fare': quote.estimatedFare,
        'duration_minutes': quote.durationMinutes,
        'distance_km': quote.distanceKm,
        'seat_count': quote.seatCount,
        'label': quote.label.name,
        'available': quote.available,
        'handoff_route': quote.handoffRoute,
        if (quote.mapRouteKm != null) 'map_route_km': quote.mapRouteKm,
        if (quote.billedDistanceSource != null)
          'billed_distance_source': quote.billedDistanceSource,
        if (quote.brandColor != null) 'brand_color': quote.brandColor!.toARGB32(),
        if (quote.confidence != null) 'confidence': quote.confidence!.name,
        if (quote.confidenceNote != null) 'confidence_note': quote.confidenceNote,
      },
    };
  }

  static BookingRecord? decodeRow(Map<String, dynamic> row) {
    final pickupJson = row['pickup'];
    final dropoffJson = row['dropoff'];
    if (pickupJson is! Map || dropoffJson is! Map) return null;

    final pickup = SavedPlacesJson.optionalLocationFromJson(
      Map<String, dynamic>.from(pickupJson),
    );
    final dropoff = SavedPlacesJson.optionalLocationFromJson(
      Map<String, dynamic>.from(dropoffJson),
    );
    if (pickup == null || dropoff == null) return null;

    final details = row['details'] is Map
        ? Map<String, dynamic>.from(row['details'] as Map)
        : <String, dynamic>{};
    final quoteJson = details['quote'] is Map
        ? Map<String, dynamic>.from(details['quote'] as Map)
        : _fallbackQuote(row, pickup, dropoff);

    final mode = _rideModeFrom(
      details['mode'] as String? ?? quoteJson['mode'] as String?,
    );
    final seatCount = (details['seat_count'] as num?)?.toInt() ??
        (quoteJson['seat_count'] as num?)?.toInt() ??
        1;

    final quote = _quoteFromJson(quoteJson, mode, seatCount);
    final openedAt = DateTime.tryParse(row['opened_at'] as String? ?? '') ??
        DateTime.now();
    final id = (details['local_id'] as String?) ??
        (row['id'] as String?) ??
        'cloud-${openedAt.millisecondsSinceEpoch}';

    return BookingRecord(
      id: id,
      confirmedAt: openedAt.toLocal(),
      paymentMethod: row['payment_method'] as String? ?? 'Cash',
      payload: HandoffPayload(
        providerCode: row['provider_code'] as String? ?? quote.providerCode,
        providerName: row['provider_name'] as String? ?? quote.providerName,
        mode: mode,
        pickup: pickup,
        dropoff: dropoff,
        quote: quote,
        seatCount: seatCount,
      ),
    );
  }

  static Map<String, dynamic> _fallbackQuote(
    Map<String, dynamic> row,
    LocationPoint pickup,
    LocationPoint dropoff,
  ) {
    return {
      'provider_name': row['provider_name'] as String? ?? 'Provider',
      'provider_code': row['provider_code'] as String? ?? 'unknown',
      'mode': RideMode.motorcycle.name,
      'ride_type': 'Standard',
      'estimated_fare': (row['fare'] as num?)?.toDouble() ?? 0,
      'duration_minutes': 0,
      'distance_km': 0,
      'seat_count': 1,
      'label': QuoteLabel.none.name,
      'available': true,
      'handoff_route': '',
    };
  }

  static ProviderQuote _quoteFromJson(
    Map<String, dynamic> json,
    RideMode mode,
    int seatCount,
  ) {
    return ProviderQuote(
      providerName: json['provider_name'] as String? ?? 'Provider',
      providerCode: json['provider_code'] as String? ?? 'unknown',
      mode: _rideModeFrom(json['mode'] as String?, fallback: mode),
      rideType: json['ride_type'] as String? ?? 'Standard',
      estimatedFare: (json['estimated_fare'] as num?)?.toDouble() ?? 0,
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 0,
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      seatCount: (json['seat_count'] as num?)?.toInt() ?? seatCount,
      label: _quoteLabelFrom(json['label'] as String?),
      available: json['available'] as bool? ?? true,
      handoffRoute: json['handoff_route'] as String? ?? '',
      mapRouteKm: (json['map_route_km'] as num?)?.toDouble(),
      billedDistanceSource: json['billed_distance_source'] as String?,
      brandColor: json['brand_color'] is int
          ? Color(json['brand_color'] as int)
          : null,
      confidenceNote: json['confidence_note'] as String?,
    );
  }

  static RideMode _rideModeFrom(String? raw, {RideMode fallback = RideMode.motorcycle}) {
    return RideMode.values.asNameMap()[raw] ?? fallback;
  }

  static QuoteLabel _quoteLabelFrom(String? raw) {
    return QuoteLabel.values.asNameMap()[raw] ?? QuoteLabel.none;
  }
}
