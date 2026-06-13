import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/mock/mock_locations.dart';
import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/payment_method.dart';
import 'package:rydar/data/models/provider_quote.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/models/ride_search_request.dart';
import 'package:rydar/data/routing/routing_result.dart';
import 'package:rydar/data/services/location_service.dart';
import 'package:rydar/data/storage/ride_activity_storage.dart';

class RideSession {
  const RideSession({
    this.mode,
    this.seatCount = 4,
    this.paymentMethod = PaymentMethod.cash,
    this.pickup = MockLocations.unresolvedCurrentLocation,
    this.dropoff,
    this.quotes = const [],
    this.selectedQuote,
    this.handoff,
    this.isSearching = false,
    this.recentDestinations = const [],
    this.destinationUseCounts = const {},
    this.bookings = const [],
    this.activeRouting,
    this.pendingOpenedRideId,
  });

  final RideMode? mode;
  final int seatCount;
  final PaymentMethod paymentMethod;
  final LocationPoint pickup;
  final LocationPoint? dropoff;
  final List<ProviderQuote> quotes;
  final ProviderQuote? selectedQuote;
  final HandoffPayload? handoff;
  final bool isSearching;
  final List<LocationPoint> recentDestinations;
  final Map<String, int> destinationUseCounts;
  final List<BookingRecord> bookings;
  final RoutingResult? activeRouting;
  final String? pendingOpenedRideId;

  bool get canCompare => dropoff != null && dropoff!.name.trim().isNotEmpty;

  /// Destinations from this session, deduped and sorted by use count.
  List<LocationPoint> get mostUsedDestinations {
    final destinations = <LocationPoint>[
      ...recentDestinations,
      for (final booking in bookings) booking.payload.dropoff,
    ];

    final seen = <String>{};
    final unique = <LocationPoint>[];
    for (final destination in destinations) {
      final key = destination.displayLabel.toLowerCase();
      if (seen.add(key)) unique.add(destination);
    }

    unique.sort((a, b) {
      final aCount = destinationUseCounts[a.displayLabel.toLowerCase()] ?? 0;
      final bCount = destinationUseCounts[b.displayLabel.toLowerCase()] ?? 0;
      return bCount.compareTo(aCount);
    });
    return unique;
  }

  RideSearchRequest? toSearchRequest() {
    if (mode == null || dropoff == null) return null;
    final distanceKm = MockLocations.estimateDistanceKmSync(pickup, dropoff!);
    final durationMin = MockLocations.estimateDurationMin(distanceKm);
    return RideSearchRequest(
      mode: mode!,
      pickup: pickup,
      dropoff: dropoff!,
      distanceKm: distanceKm,
      durationMin: durationMin,
      paymentMethod: paymentMethod,
      seatCount: mode == RideMode.car ? seatCount : 1,
    );
  }

  RideSession copyWith({
    RideMode? mode,
    int? seatCount,
    PaymentMethod? paymentMethod,
    LocationPoint? pickup,
    LocationPoint? dropoff,
    bool clearDropoff = false,
    List<ProviderQuote>? quotes,
    ProviderQuote? selectedQuote,
    bool clearSelectedQuote = false,
    HandoffPayload? handoff,
    bool clearHandoff = false,
    bool? isSearching,
    List<LocationPoint>? recentDestinations,
    Map<String, int>? destinationUseCounts,
    List<BookingRecord>? bookings,
    RoutingResult? activeRouting,
    bool clearActiveRouting = false,
    String? pendingOpenedRideId,
    bool clearPendingOpenedRide = false,
  }) {
    return RideSession(
      mode: mode ?? this.mode,
      seatCount: seatCount ?? this.seatCount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      pickup: pickup ?? this.pickup,
      dropoff: clearDropoff ? null : (dropoff ?? this.dropoff),
      quotes: quotes ?? this.quotes,
      selectedQuote: clearSelectedQuote
          ? null
          : (selectedQuote ?? this.selectedQuote),
      handoff: clearHandoff ? null : (handoff ?? this.handoff),
      isSearching: isSearching ?? this.isSearching,
      recentDestinations: recentDestinations ?? this.recentDestinations,
      destinationUseCounts: destinationUseCounts ?? this.destinationUseCounts,
      bookings: bookings ?? this.bookings,
      activeRouting: clearActiveRouting
          ? null
          : (activeRouting ?? this.activeRouting),
      pendingOpenedRideId: clearPendingOpenedRide
          ? null
          : (pendingOpenedRideId ?? this.pendingOpenedRideId),
    );
  }
}

class RideSessionNotifier extends StateNotifier<RideSession> {
  RideSessionNotifier(this._storage) : super(const RideSession()) {
    unawaited(_hydrate());
  }

  final RideActivityStorage _storage;

  Future<void> _hydrate() async {
    try {
      final stored = await _storage.load();
      if (stored.isEmpty || !mounted) return;
      // Cloud sync may have landed first; keep whichever has data.
      state = state.copyWith(
        bookings: state.bookings.isEmpty ? stored.bookings : null,
        recentDestinations: state.recentDestinations.isEmpty
            ? stored.recentDestinations
            : null,
        destinationUseCounts: state.destinationUseCounts.isEmpty
            ? stored.destinationUseCounts
            : null,
      );
    } catch (e, st) {
      debugPrint('RideSession hydrate failed: $e\n$st');
    }
  }

  void _saveActivity() {
    unawaited(
      _storage
          .save(
            RideActivitySnapshot(
              bookings: state.bookings,
              recentDestinations: state.recentDestinations,
              destinationUseCounts: state.destinationUseCounts,
            ),
          )
          .catchError((Object e, StackTrace st) {
        debugPrint('RideSession persist failed: $e\n$st');
      }),
    );
  }

  void setMode(RideMode mode) => state = state.copyWith(mode: mode);

  void setSeatCount(int count) => state = state.copyWith(seatCount: count);

  void setPaymentMethod(PaymentMethod method) =>
      state = state.copyWith(paymentMethod: method);

  void setPickup(LocationPoint pickup) =>
      state = state.copyWith(pickup: pickup);

  /// Resolves GPS pickup when permission is granted and pickup is still a placeholder.
  Future<void> refreshCurrentLocationPickup(LocationService service) async {
    if (!state.pickup.isCurrentLocation) return;

    final status = await service.permissionStatus();
    if (status != AppLocationPermission.granted) return;

    try {
      final location = await service.currentLocation();
      if (state.pickup.isCurrentLocation) {
        state = state.copyWith(pickup: location);
      }
    } catch (_) {
      // Manual pickup remains available if GPS fails.
    }
  }

  void setDropoff(LocationPoint dropoff) {
    final key = _destinationKey(dropoff);
    final updatedRecent = [
      dropoff,
      ...state.recentDestinations.where(
        (location) => _destinationKey(location) != key,
      ),
    ].take(8).toList();
    state = state.copyWith(
      dropoff: dropoff,
      clearPendingOpenedRide: true,
      recentDestinations: updatedRecent,
      destinationUseCounts: {
        ...state.destinationUseCounts,
        key: (state.destinationUseCounts[key] ?? 0) + 1,
      },
    );
    _saveActivity();
  }

  void clearDropoff() => state = state.copyWith(clearDropoff: true);

  void setQuotes(List<ProviderQuote> quotes, {RoutingResult? routing}) =>
      state = state.copyWith(
        quotes: quotes,
        isSearching: false,
        activeRouting: routing,
      );

  void selectQuote(ProviderQuote quote) =>
      state = state.copyWith(selectedQuote: quote);

  void setHandoff(HandoffPayload payload) =>
      state = state.copyWith(handoff: payload);

  void setSearching(bool value) => state = state.copyWith(isSearching: value);

  void recordProviderOpen({
    required HandoffPayload payload,
    required String paymentMethod,
  }) {
    final id =
        state.pendingOpenedRideId ??
        'RYD-${DateTime.now().millisecondsSinceEpoch}';
    final record = BookingRecord(
      id: id,
      confirmedAt: DateTime.now(),
      payload: payload,
      paymentMethod: paymentMethod,
    );
    final withoutPreviousPending = state.bookings
        .where((booking) => booking.id != state.pendingOpenedRideId)
        .toList();
    final key = _destinationKey(payload.dropoff);
    state = state.copyWith(
      bookings: [record, ...withoutPreviousPending],
      recentDestinations: [
        payload.dropoff,
        ...state.recentDestinations.where(
          (location) => _destinationKey(location) != key,
        ),
      ].take(8).toList(),
      destinationUseCounts: {
        ...state.destinationUseCounts,
        key: (state.destinationUseCounts[key] ?? 0) + 1,
      },
      pendingOpenedRideId: id,
      clearHandoff: true,
      clearSelectedQuote: true,
    );
    _saveActivity();
  }

  void clearBookings() {
    state = state.copyWith(bookings: const []);
    _saveActivity();
  }

  void clearRecentDestinations() {
    state = state.copyWith(
      recentDestinations: const [],
      destinationUseCounts: const {},
    );
    _saveActivity();
  }

  void setRecentDestinations(
    List<LocationPoint> recent,
    Map<String, int> useCounts,
  ) {
    state = state.copyWith(
      recentDestinations: recent,
      destinationUseCounts: useCounts,
    );
    _saveActivity();
  }

  void setBookings(List<BookingRecord> bookings) {
    state = state.copyWith(bookings: bookings);
    _saveActivity();
  }

  void resetFlow() {
    state = RideSession(
      mode: state.mode,
      seatCount: state.seatCount,
      paymentMethod: state.paymentMethod,
      pickup: MockLocations.unresolvedCurrentLocation,
      recentDestinations: state.recentDestinations,
      destinationUseCounts: state.destinationUseCounts,
      bookings: state.bookings,
      pendingOpenedRideId: null,
    );
  }

  String _destinationKey(LocationPoint location) =>
      location.displayLabel.toLowerCase();
}

final rideActivityStorageProvider = Provider<RideActivityStorage>(
  (ref) => throw UnimplementedError(
    'Override rideActivityStorageProvider in main() after RideActivityStorage.create().',
  ),
);

final rideSessionProvider =
    StateNotifierProvider<RideSessionNotifier, RideSession>((ref) {
      return RideSessionNotifier(ref.watch(rideActivityStorageProvider));
    });
