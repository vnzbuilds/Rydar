import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:rydar/data/fare/models/billed_distance_result.dart';
import 'package:rydar/data/fare/services/billed_distance_resolver.dart';
import 'package:rydar/data/fare/services/fare_engine.dart';
import 'package:rydar/data/fare/services/time_context.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/payment_method.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/models/ride_search_request.dart';
import 'package:rydar/data/routing/routing_confidence.dart';
import 'package:rydar/data/routing/routing_result.dart';
import 'package:rydar/data/services/ncr_places_index.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pitxPickup = LocationPoint(
    name: 'PITX STATION',
    address: 'Kennedy Road, Tambo, Parañaque',
    latitude: 14.5042,
    longitude: 121.0367,
  );
  const oneAyalaDropoff = LocationPoint(
    name: 'One Ayala',
    address: 'Ayala Avenue, Makati',
    latitude: 14.5494,
    longitude: 121.0278,
  );

  const osrmRouting = RoutingResult(
    distanceKm: 9.58,
    durationMin: 13,
    polyline: [LatLng(14.5042, 121.0367), LatLng(14.5494, 121.0278)],
    providerName: 'osrm',
    confidence: RoutingConfidence.medium,
    usedFallback: false,
  );

  const haversineRouting = RoutingResult(
    distanceKm: 5.5,
    durationMin: 10,
    polyline: [LatLng(14.5042, 121.0367), LatLng(14.5494, 121.0278)],
    providerName: 'haversine_fallback',
    confidence: RoutingConfidence.low,
    usedFallback: true,
  );

  const sharedCorridor = CalibratedRouteRule(
    fromTokens: ['glorietta'],
    toTokens: ['hippodromo'],
    distanceKm: 4.5,
  );

  group('BilledDistanceResolver', () {
    const resolver = BilledDistanceResolver();

    setUp(() => NcrPlacesIndex.resetForTest());

    test('Move It PITX → One Ayala uses provider corridor 9.87 km', () async {
      final result = await resolver.resolve(
        providerCode: 'moveit',
        pickup: pitxPickup,
        dropoff: oneAyalaDropoff,
        routing: osrmRouting,
      );

      expect(result.billedDistanceKm, closeTo(9.87, 0.01));
      expect(result.source, BilledDistanceResult.sourceProviderCorridor);
      expect(result.confidence, BilledDistanceResult.confidenceHigh);
    });

    test('JoyRide PITX → One Ayala uses provider corridor 12.3 km', () async {
      final result = await resolver.resolve(
        providerCode: 'joyride',
        pickup: pitxPickup,
        dropoff: oneAyalaDropoff,
        routing: osrmRouting,
      );

      expect(result.billedDistanceKm, closeTo(12.3, 0.01));
      expect(result.source, BilledDistanceResult.sourceProviderCorridor);
    });

    test('Angkas PITX → One Ayala uses routing km not Move It km', () async {
      final result = await resolver.resolve(
        providerCode: 'angkas',
        pickup: pitxPickup,
        dropoff: oneAyalaDropoff,
        routing: osrmRouting,
      );

      expect(result.billedDistanceKm, closeTo(9.58, 0.01));
      expect(result.source, BilledDistanceResult.sourceRouting);
      expect(result.billedDistanceKm, isNot(closeTo(9.87, 0.01)));
      expect(result.billedDistanceKm, isNot(closeTo(12.3, 0.01)));
    });

    test('shared corridor only applies to all providers', () {
      final moveIt = resolver.resolveWithCorridor(
        providerCode: 'moveit',
        routing: osrmRouting,
        corridor: sharedCorridor,
      );
      final angkas = resolver.resolveWithCorridor(
        providerCode: 'angkas',
        routing: osrmRouting,
        corridor: sharedCorridor,
      );

      expect(moveIt.billedDistanceKm, 4.5);
      expect(angkas.billedDistanceKm, 4.5);
      expect(moveIt.source, BilledDistanceResult.sourceSharedCorridor);
    });

    test('haversine fallback marks low confidence', () {
      final result = resolver.resolveWithCorridor(
        providerCode: 'angkas',
        routing: haversineRouting,
        corridor: null,
      );

      expect(result.source, BilledDistanceResult.sourceHaversineFallback);
      expect(result.confidence, BilledDistanceResult.confidenceLow);
    });
  });

  group('PITX → One Ayala fare integration', () {
    late FareEngine engine;
    late Map<String, BilledDistanceResult> billed;

    setUpAll(() async {
      engine = await FareEngine.loadFromAssets();
    });

    setUp(() async {
      NcrPlacesIndex.resetForTest();
      billed = await const BilledDistanceResolver().resolveAll(
        providerCodes: const ['angkas', 'moveit', 'joyride'],
        pickup: pitxPickup,
        dropoff: oneAyalaDropoff,
        routing: osrmRouting,
      );
    });

    test('Move It fare ₱143 at 9.87 km TWG', () {
      final fare = engine.estimate(
        providerCode: 'moveit',
        paymentMethod: PaymentMethod.cash,
        distanceKm: billed['moveit']!.billedDistanceKm,
        at: TimeContext.sampleDateTime(TimeBlock.midday),
        inNcr: true,
        usedHaversineDistance: false,
        billedDistance: billed['moveit'],
      );
      expect(fare.farePeso, 143);
    });

    test('JoyRide fare ₱169 at 12.3 km', () {
      final fare = engine.estimate(
        providerCode: 'joyride',
        paymentMethod: PaymentMethod.cash,
        distanceKm: billed['joyride']!.billedDistanceKm,
        at: TimeContext.sampleDateTime(TimeBlock.morning),
        inNcr: true,
        usedHaversineDistance: false,
        billedDistance: billed['joyride'],
      );
      expect(fare.farePeso, 169);
    });

    test('quotesForRequest separates mapRouteKm from billed km', () {
      final request = RideSearchRequest(
        mode: RideMode.motorcycle,
        pickup: pitxPickup,
        dropoff: oneAyalaDropoff,
        distanceKm: osrmRouting.distanceKm,
        durationMin: osrmRouting.durationMin,
        paymentMethod: PaymentMethod.cash,
        seatCount: 1,
      );

      final quotes = engine.quotesForRequest(
        request,
        at: TimeContext.sampleDateTime(TimeBlock.morning),
        mapRouteKm: osrmRouting.distanceKm,
        billedDistances: billed,
      );

      final moveIt = quotes.firstWhere((q) => q.providerCode == 'moveit');
      final joyRide = quotes.firstWhere((q) => q.providerCode == 'joyride');
      final angkas = quotes.firstWhere((q) => q.providerCode == 'angkas');

      expect(moveIt.mapRouteKm, closeTo(9.58, 0.01));
      expect(moveIt.distanceKm, closeTo(9.87, 0.01));
      expect(moveIt.billedDistanceSource,
          BilledDistanceResult.sourceProviderCorridor);

      expect(joyRide.distanceKm, closeTo(12.3, 0.01));
      expect(joyRide.estimatedFare, 169);

      expect(angkas.distanceKm, closeTo(9.58, 0.01));
      expect(angkas.billedDistanceSource, BilledDistanceResult.sourceRouting);
    });
  });
}
