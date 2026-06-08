// ignore_for_file: unused_element_parameter

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:rydar/data/fare/services/billed_distance_resolver.dart';
import 'package:rydar/data/fare/services/fare_engine.dart';
import 'package:rydar/data/fare/services/time_context.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/payment_method.dart';
import 'package:rydar/data/routing/routing_confidence.dart';
import 'package:rydar/data/routing/routing_result.dart';

/// Prints RYDAR estimates for sample routes so they can be checked against
/// real Angkas / JoyRide / Move It apps. Run:
///   flutter test test/sample_fare_comparison_report_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('print sample fare comparison report', () async {
    final engine = await FareEngine.loadFromAssets();
    const resolver = BilledDistanceResolver();
    const providers = ['angkas', 'moveit', 'joyride'];

    final scenarios = _sampleScenarios();

    final buffer = StringBuffer()
      ..writeln('')
      ..writeln('=' * 88)
      ..writeln(
        'RYDAR SAMPLE FARE REPORT — compare with real apps (cash, unless noted)',
      )
      ..writeln('Generated: ${DateTime.now().toIso8601String()}')
      ..writeln('=' * 88);

    for (final scenario in scenarios) {
      final routing = RoutingResult(
        distanceKm: scenario.mapRouteKm,
        durationMin: scenario.durationMin,
        polyline: [
          LatLng(scenario.pickup.latitude, scenario.pickup.longitude),
          LatLng(scenario.dropoff.latitude, scenario.dropoff.longitude),
        ],
        providerName: scenario.routingProvider,
        confidence: scenario.usedHaversine
            ? RoutingConfidence.low
            : RoutingConfidence.medium,
        usedFallback: scenario.usedHaversine,
      );

      final billed = await resolver.resolveAll(
        providerCodes: providers,
        pickup: scenario.pickup,
        dropoff: scenario.dropoff,
        routing: routing,
      );

      buffer
        ..writeln('')
        ..writeln('-' * 88)
        ..writeln('${scenario.id}: ${scenario.label}')
        ..writeln(
          'Time block: ${scenario.timeBlock.name} · '
          'Map route: ${scenario.mapRouteKm.toStringAsFixed(2)} km '
          '(${scenario.routingProvider}) · ${scenario.durationMin} min',
        );
      if (scenario.referenceNote != null) {
        buffer.writeln(
          'Reference (from field/V3 data): ${scenario.referenceNote}',
        );
      }
      buffer.writeln('-' * 88);
      buffer.writeln(
        '${'Provider'.padRight(10)} '
        '${'Billed km'.padLeft(9)} '
        '${'Source'.padRight(26)} '
        '${'Conf'.padRight(6)} '
        '${'RYDAR ₱'.padLeft(8)} '
        '${'App ref ₱'.padLeft(10)}',
      );

      for (final code in providers) {
        final b = billed[code]!;
        final fare = engine.estimate(
          providerCode: code,
          paymentMethod: scenario.payment,
          distanceKm: b.billedDistanceKm,
          at: TimeContext.sampleDateTime(scenario.timeBlock),
          inNcr: true,
          usedHaversineDistance: b.source == 'haversine_fallback',
          billedDistance: b,
        );
        final appRef = scenario.appReferenceFare[code];
        buffer.writeln(
          '${code.padRight(10)} '
          '${b.billedDistanceKm.toStringAsFixed(2).padLeft(9)} '
          '${b.source.padRight(26)} '
          '${fare.confidence.name.padRight(6)} '
          '${fare.farePeso.toString().padLeft(8)} '
          '${(appRef?.toString() ?? '—').padLeft(10)}',
        );
      }
    }

    buffer
      ..writeln('')
      ..writeln('=' * 88)
      ..writeln(
        'Reply with: route id, provider, app fare, app km (if shown), match Y/N',
      )
      ..writeln('=' * 88);

    // ignore: avoid_print
    print(buffer.toString());
  });
}

class _Scenario {
  const _Scenario({
    required this.id,
    required this.label,
    required this.pickup,
    required this.dropoff,
    required this.mapRouteKm,
    required this.durationMin,
    required this.timeBlock,
    this.payment = PaymentMethod.cash,
    this.routingProvider = 'osrm',
    this.usedHaversine = false,
    this.referenceNote,
    this.appReferenceFare = const {},
  });

  final String id;
  final String label;
  final LocationPoint pickup;
  final LocationPoint dropoff;
  final double mapRouteKm;
  final int durationMin;
  final TimeBlock timeBlock;
  final PaymentMethod payment;
  final String routingProvider;
  final bool usedHaversine;
  final String? referenceNote;
  final Map<String, int> appReferenceFare;
}

List<_Scenario> _sampleScenarios() {
  return [
    const _Scenario(
      id: 'R1',
      label: 'Glorietta 4, Makati → Hippodromo St. Circuit Makati',
      pickup: LocationPoint(
        name: 'Glorietta 4, Makati',
        address: 'Ayala Center, Makati',
        latitude: 14.5511,
        longitude: 121.0265,
      ),
      dropoff: LocationPoint(
        name: 'Hippodromo St. Circuit Makati',
        address: 'Circuit Makati',
        latitude: 14.566,
        longitude: 121.013,
      ),
      mapRouteKm: 4.5,
      durationMin: 12,
      timeBlock: TimeBlock.midday,
      referenceNote:
          'V3 anchor 4.5 km · Angkas/Move It/JoyRide midday cash samples',
      appReferenceFare: {'angkas': 64, 'moveit': 64, 'joyride': 65},
    ),
    const _Scenario(
      id: 'R2',
      label: 'Greenbelt 1, Makati → BGC Portal',
      pickup: LocationPoint(
        name: 'Greenbelt 1, Makati',
        address: 'Legazpi Street, Makati',
        latitude: 14.5517,
        longitude: 121.021,
      ),
      dropoff: LocationPoint(
        name: 'BGC Portal',
        address: 'Bonifacio Global City, Taguig',
        latitude: 14.5509,
        longitude: 121.0503,
      ),
      mapRouteKm: 5.25,
      durationMin: 15,
      timeBlock: TimeBlock.midday,
      referenceNote: 'V3 anchor 5.25 km',
      appReferenceFare: {'angkas': 72, 'moveit': 71, 'joyride': 71},
    ),
    const _Scenario(
      id: 'R3',
      label: 'University of Santo Tomas → UP Town Center, Katipunan Avenue',
      pickup: LocationPoint(
        name: 'University of Santo Tomas',
        address: 'España Blvd, Manila',
        latitude: 14.6091,
        longitude: 120.9896,
      ),
      dropoff: LocationPoint(
        name: 'UP Town Center, Katipunan Avenue',
        address: 'Katipunan Ave, Quezon City',
        latitude: 14.6495,
        longitude: 121.0758,
      ),
      mapRouteKm: 12.25,
      durationMin: 28,
      timeBlock: TimeBlock.midday,
      referenceNote: 'V3 anchor 12.25 km',
      appReferenceFare: {'angkas': 198, 'moveit': 212, 'joyride': 200},
    ),
    const _Scenario(
      id: 'R4',
      label:
          'Ayala Triangle Gardens, Makati → Festival Mall Alabang Entrance 1',
      pickup: LocationPoint(
        name: 'Ayala Triangle Gardens, Makati',
        address: 'Paseo de Roxas, Makati',
        latitude: 14.5578,
        longitude: 121.0254,
      ),
      dropoff: LocationPoint(
        name: 'Festival Mall Alabang Entrance 1',
        address: 'Alabang, Muntinlupa',
        latitude: 14.417,
        longitude: 121.041,
      ),
      mapRouteKm: 21.0,
      durationMin: 45,
      timeBlock: TimeBlock.midday,
      referenceNote: 'V3 anchor 21.0 km',
      appReferenceFare: {'angkas': 280, 'moveit': 290, 'joyride': 277},
    ),
    const _Scenario(
      id: 'PITX',
      label: 'PITX STATION → One Ayala (field samples)',
      pickup: LocationPoint(
        name: 'PITX STATION',
        address: 'Kennedy Road, Tambo, Parañaque',
        latitude: 14.5042,
        longitude: 121.0367,
      ),
      dropoff: LocationPoint(
        name: 'One Ayala',
        address: 'Ayala Avenue, Makati',
        latitude: 14.5494,
        longitude: 121.0278,
      ),
      mapRouteKm: 9.58,
      durationMin: 13,
      timeBlock: TimeBlock.morning,
      referenceNote:
          'Move It 9.87 km/₱143 · JoyRide 12.3 km/₱169/29 min · Angkas ₱138 (km TBD)',
      appReferenceFare: {'angkas': 138, 'moveit': 143, 'joyride': 169},
    ),
    const _Scenario(
      id: 'MOA-MKT',
      label: 'SM Mall of Asia → Greenbelt 5, Makati (uncalibrated)',
      pickup: LocationPoint(
        name: 'SM Mall of Asia',
        address: 'Seaside Blvd, Pasay',
        latitude: 14.5352,
        longitude: 120.9822,
      ),
      dropoff: LocationPoint(
        name: 'Greenbelt 5, Makati',
        address: 'Legazpi Street, Makati',
        latitude: 14.5517,
        longitude: 121.021,
      ),
      mapRouteKm: 6.84,
      durationMin: 18,
      timeBlock: TimeBlock.midday,
      referenceNote: 'OSRM-class ~6.84 km · Move It TWG ref ~₱98',
      appReferenceFare: {'moveit': 98},
    ),
    const _Scenario(
      id: 'NAIA-OA',
      label: 'NAIA Terminal 3 → One Ayala (uncalibrated)',
      pickup: LocationPoint(
        name: 'NAIA Terminal 3',
        address: 'Pasay',
        latitude: 14.5086,
        longitude: 121.0198,
      ),
      dropoff: LocationPoint(
        name: 'One Ayala',
        address: 'Ayala Avenue, Makati',
        latitude: 14.5494,
        longitude: 121.0278,
      ),
      mapRouteKm: 7.2,
      durationMin: 16,
      timeBlock: TimeBlock.midday,
      referenceNote:
          'No corridor calibration — uses routing km for all providers',
    ),
    const _Scenario(
      id: 'PITX-MOA',
      label: 'PITX → SM Mall of Asia (uncalibrated)',
      pickup: LocationPoint(
        name: 'PITX STATION',
        address: 'Kennedy Road, Tambo, Parañaque',
        latitude: 14.5042,
        longitude: 121.0367,
      ),
      dropoff: LocationPoint(
        name: 'SM Mall of Asia',
        address: 'Seaside Blvd, Pasay',
        latitude: 14.5352,
        longitude: 120.9822,
      ),
      mapRouteKm: 6.2,
      durationMin: 14,
      timeBlock: TimeBlock.midday,
      referenceNote: 'Move It TWG ref ~₱92 at 6.2 km',
      appReferenceFare: {'moveit': 92},
    ),
  ];
}
