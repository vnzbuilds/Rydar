import 'package:flutter_test/flutter_test.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/ncr_places_index.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => NcrPlacesIndex.resetForTest());

  test('PITX to One Ayala provider-specific billed distances', () async {
    const pickup = LocationPoint(
      name: 'PITX STATION',
      address: 'Kennedy Road, Tambo, Parañaque',
      latitude: 14.5042,
      longitude: 121.0367,
    );
    const dropoff = LocationPoint(
      name: 'One Ayala',
      address: 'Ayala Avenue, Makati',
      latitude: 14.5494,
      longitude: 121.0278,
    );

    final moveIt = await NcrPlacesIndex.providerBilledDistanceKm(
      from: pickup,
      to: dropoff,
      providerCode: 'moveit',
    );
    final joyRide = await NcrPlacesIndex.providerBilledDistanceKm(
      from: pickup,
      to: dropoff,
      providerCode: 'joyride',
    );
    final angkas = await NcrPlacesIndex.providerBilledDistanceKm(
      from: pickup,
      to: dropoff,
      providerCode: 'angkas',
    );

    expect(moveIt, closeTo(9.87, 0.01));
    expect(joyRide, closeTo(12.3, 0.01));
    expect(angkas, isNull);
  });
}
