import 'package:flutter_test/flutter_test.dart';
import 'package:rydar/data/fare/models/fare_estimate.dart';
import 'package:rydar/data/fare/services/fare_engine.dart';
import 'package:rydar/data/fare/services/time_context.dart';
import 'package:rydar/data/models/payment_method.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FareEngine engine;

  setUpAll(() async {
    engine = await FareEngine.loadFromAssets();
  });

  FareEstimate estimate({
    required String provider,
    required PaymentMethod payment,
    required double distanceKm,
    TimeBlock timeBlock = TimeBlock.midday,
  }) {
    return engine.estimate(
      providerCode: provider,
      paymentMethod: payment,
      distanceKm: distanceKm,
      at: TimeContext.sampleDateTime(timeBlock),
      inNcr: true,
      usedHaversineDistance: false,
    );
  }

  group('minimum fare floors', () {
    test('1.0 km Angkas Cash is at least ₱60', () {
      final result = estimate(
        provider: 'angkas',
        payment: PaymentMethod.cash,
        distanceKm: 1.0,
      );
      expect(result.farePeso, greaterThanOrEqualTo(60));
    });

    test('1.0 km Move It is at least ₱51 even at night', () {
      final result = estimate(
        provider: 'moveit',
        payment: PaymentMethod.cash,
        distanceKm: 1.0,
        timeBlock: TimeBlock.night,
      );
      expect(result.farePeso, greaterThanOrEqualTo(51));
    });

    test('1.0 km JoyRide is at least ₱65', () {
      final result = estimate(
        provider: 'joyride',
        payment: PaymentMethod.cash,
        distanceKm: 1.0,
      );
      expect(result.farePeso, greaterThanOrEqualTo(65));
    });

    test('no estimate is below ₱50 NCR hard minimum', () {
      const providers = ['angkas', 'moveit', 'joyride'];
      const distances = [0.5, 1.0, 3.0, 4.5, 12.25, 25.0];
      for (final provider in providers) {
        for (final payment in PaymentMethod.values) {
          for (final distance in distances) {
            final result = estimate(
              provider: provider,
              payment: payment,
              distanceKm: distance,
            );
            expect(
              result.farePeso,
              greaterThanOrEqualTo(50),
              reason: '$provider $payment @ ${distance}km',
            );
          }
        }
      }
    });
  });

  group('short-distance interpolation', () {
    test('3.0 km Angkas Cash is between ₱60 and ₱64', () {
      final result = estimate(
        provider: 'angkas',
        payment: PaymentMethod.cash,
        distanceKm: 3.0,
      );
      expect(result.farePeso, inInclusiveRange(60, 64));
    });
  });

  group('calibration anchors', () {
    test('4.5 km Angkas Cash is ₱64', () {
      final result = estimate(
        provider: 'angkas',
        payment: PaymentMethod.cash,
        distanceKm: 4.5,
      );
      expect(result.farePeso, 64);
    });

    test('5.25 km Angkas Card is ₱75', () {
      final result = estimate(
        provider: 'angkas',
        payment: PaymentMethod.card,
        distanceKm: 5.25,
      );
      expect(result.farePeso, 75);
    });

    test('12.25 km Move It uses TWG matrix (not V3 anchor interpolation)', () {
      final result = estimate(
        provider: 'moveit',
        payment: PaymentMethod.cash,
        distanceKm: 12.25,
        timeBlock: TimeBlock.midday,
      );
      expect(result.baseFareBeforeAdjustment, closeTo(178.75, 0.01));
      expect(result.timeAdjustment, 0);
      expect(result.farePeso, 179);
    });

    test('6.2 km Move It TWG matches typical MOA–Makati app fare', () {
      final result = estimate(
        provider: 'moveit',
        payment: PaymentMethod.cash,
        distanceKm: 6.2,
      );
      expect(result.farePeso, 92);
      expect(result.note, contains('TWG'));
    });

    test('6.84 km Move It TWG from OSRM-class distance', () {
      final result = estimate(
        provider: 'moveit',
        payment: PaymentMethod.cash,
        distanceKm: 6.84,
      );
      expect(result.farePeso, 98);
    });

    test('Move It TWG base fare is ₱50 within first 2 km', () {
      final result = estimate(
        provider: 'moveit',
        payment: PaymentMethod.cash,
        distanceKm: 1.5,
      );
      expect(result.farePeso, 51);
    });

    test('9.87 km Move It TWG matches PITX–One Ayala field sample', () {
      final result = estimate(
        provider: 'moveit',
        payment: PaymentMethod.cash,
        distanceKm: 9.87,
      );
      expect(result.farePeso, 143);
    });

    test('12.3 km JoyRide matches PITX–One Ayala app breakdown', () {
      final result = estimate(
        provider: 'joyride',
        payment: PaymentMethod.cash,
        distanceKm: 12.3,
        timeBlock: TimeBlock.morning,
      );
      expect(result.farePeso, 169);
    });
  });

  group('confidence', () {
    test('JoyRide card uses cash fallback with low confidence', () {
      final result = estimate(
        provider: 'joyride',
        payment: PaymentMethod.card,
        distanceKm: 5.25,
      );
      expect(result.confidence, FareConfidence.low);
      expect(result.note, contains('cash'));
    });
  });
}
