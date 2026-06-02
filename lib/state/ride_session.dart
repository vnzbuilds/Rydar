import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/mock/mock_locations.dart';
import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/provider_quote.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/models/ride_search_request.dart';

class RideSession {
  const RideSession({
    this.mode,
    this.seatCount = 4,
    this.pickup = MockLocations.currentLocation,
    this.dropoff,
    this.quotes = const [],
    this.selectedQuote,
    this.handoff,
    this.isSearching = false,
    this.bookings = const [],
  });

  final RideMode? mode;
  final int seatCount;
  final LocationPoint pickup;
  final LocationPoint? dropoff;
  final List<ProviderQuote> quotes;
  final ProviderQuote? selectedQuote;
  final HandoffPayload? handoff;
  final bool isSearching;
  final List<BookingRecord> bookings;

  bool get canCompare => dropoff != null && dropoff!.name.trim().isNotEmpty;

  RideSearchRequest? toSearchRequest() {
    if (mode == null || dropoff == null) return null;
    final distanceKm =
        MockLocations.estimateDistanceKm(pickup, dropoff!);
    final durationMin = MockLocations.estimateDurationMin(distanceKm);
    return RideSearchRequest(
      mode: mode!,
      pickup: pickup,
      dropoff: dropoff!,
      distanceKm: distanceKm,
      durationMin: durationMin,
      seatCount: mode == RideMode.car ? seatCount : 1,
    );
  }

  RideSession copyWith({
    RideMode? mode,
    int? seatCount,
    LocationPoint? pickup,
    LocationPoint? dropoff,
    bool clearDropoff = false,
    List<ProviderQuote>? quotes,
    ProviderQuote? selectedQuote,
    bool clearSelectedQuote = false,
    HandoffPayload? handoff,
    bool clearHandoff = false,
    bool? isSearching,
    List<BookingRecord>? bookings,
  }) {
    return RideSession(
      mode: mode ?? this.mode,
      seatCount: seatCount ?? this.seatCount,
      pickup: pickup ?? this.pickup,
      dropoff: clearDropoff ? null : (dropoff ?? this.dropoff),
      quotes: quotes ?? this.quotes,
      selectedQuote:
          clearSelectedQuote ? null : (selectedQuote ?? this.selectedQuote),
      handoff: clearHandoff ? null : (handoff ?? this.handoff),
      isSearching: isSearching ?? this.isSearching,
      bookings: bookings ?? this.bookings,
    );
  }
}

class RideSessionNotifier extends StateNotifier<RideSession> {
  RideSessionNotifier() : super(const RideSession());

  void setMode(RideMode mode) => state = state.copyWith(mode: mode);

  void setSeatCount(int count) => state = state.copyWith(seatCount: count);

  void setPickup(LocationPoint pickup) =>
      state = state.copyWith(pickup: pickup);

  void setDropoff(LocationPoint dropoff) =>
      state = state.copyWith(dropoff: dropoff);

  void clearDropoff() => state = state.copyWith(clearDropoff: true);

  void setQuotes(List<ProviderQuote> quotes) =>
      state = state.copyWith(quotes: quotes, isSearching: false);

  void selectQuote(ProviderQuote quote) =>
      state = state.copyWith(selectedQuote: quote);

  void setHandoff(HandoffPayload payload) =>
      state = state.copyWith(handoff: payload);

  void setSearching(bool value) =>
      state = state.copyWith(isSearching: value);

  void addBooking(BookingRecord record) {
    state = state.copyWith(
      bookings: [record, ...state.bookings],
      clearHandoff: true,
      clearSelectedQuote: true,
      clearDropoff: true,
    );
  }

  void resetFlow() {
    state = RideSession(
      mode: state.mode,
      seatCount: state.seatCount,
      pickup: MockLocations.currentLocation,
      bookings: state.bookings,
    );
  }
}

final rideSessionProvider =
    StateNotifierProvider<RideSessionNotifier, RideSession>(
  (ref) => RideSessionNotifier(),
);
