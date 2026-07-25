import 'package:flutter_test/flutter_test.dart';
import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/provider_quote.dart';
import 'package:rydar/data/models/quote_label.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/storage/ride_activity_storage.dart';
import 'package:rydar/state/ride_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _pickup = LocationPoint(
  name: 'PITX',
  address: 'Kennedy Rd, Parañaque',
  latitude: 14.5086,
  longitude: 120.9915,
);

const _dropoff = LocationPoint(
  name: 'One Ayala',
  address: 'Ayala Ave, Makati',
  latitude: 14.5513,
  longitude: 121.0265,
);

HandoffPayload _payload() {
  return const HandoffPayload(
    providerCode: 'angkas',
    providerName: 'Angkas',
    mode: RideMode.motorcycle,
    pickup: _pickup,
    dropoff: _dropoff,
    seatCount: 1,
    quote: ProviderQuote(
      providerName: 'Angkas',
      providerCode: 'angkas',
      mode: RideMode.motorcycle,
      rideType: 'MotoTaxi',
      estimatedFare: 150,
      durationMinutes: 13,
      distanceKm: 9.58,
      seatCount: 1,
      label: QuoteLabel.cheapest,
      available: true,
      handoffRoute: '',
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ride activity survives a notifier restart without login', () async {
    final storage = InMemoryRideActivityStorage();

    final first = RideSessionNotifier(storage);
    first.setDropoff(_dropoff);
    first.recordProviderOpen(payload: _payload(), paymentMethod: 'Cash');
    await pumpEventQueue();
    expect(first.state.bookings, hasLength(1));

    final second = RideSessionNotifier(storage);
    await pumpEventQueue();
    expect(second.state.bookings, hasLength(1));
    expect(second.state.bookings.first.payload.providerCode, 'angkas');
    expect(
      second.state.recentDestinations.map((d) => d.name),
      contains('One Ayala'),
    );
    expect(second.state.destinationUseCounts, isNotEmpty);
  });

  test('shared preferences storage round-trips a booking', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await RideActivityStorage.create();

    final record = BookingRecord(
      id: 'RYD-1',
      confirmedAt: DateTime(2026, 6, 13, 2, 30),
      payload: _payload(),
      paymentMethod: 'Cash',
    );
    await storage.save(
      RideActivitySnapshot(
        bookings: [record],
        recentDestinations: const [_dropoff],
        destinationUseCounts: const {'one ayala': 2},
      ),
    );

    final loaded = await storage.load();
    expect(loaded.bookings, hasLength(1));
    expect(loaded.bookings.first.id, 'RYD-1');
    expect(loaded.bookings.first.payload.quote.estimatedFare, 150);
    expect(loaded.bookings.first.payload.dropoff.name, 'One Ayala');
    expect(loaded.recentDestinations.single.address, 'Ayala Ave, Makati');
    expect(loaded.destinationUseCounts['one ayala'], 2);
  });
}
