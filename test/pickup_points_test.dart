import 'package:flutter_test/flutter_test.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/ncr_places_index.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => NcrPlacesIndex.resetForTest());

  test('searchPickupPoints returns One Ayala gates when searching one ayala',
      () async {
    final results = await NcrPlacesIndex.searchPickupPoints('one ayala');

    expect(results, isNotEmpty);
    final oneAyala =
        results.where((p) => p.venueName == 'One Ayala').toList();
    expect(oneAyala.length, greaterThanOrEqualTo(5));
    expect(
      oneAyala.any((p) => p.name.contains('Ayala Ave Drop-off')),
      isTrue,
    );
  });

  test('needsPickupPointSelection for generic One Ayala label', () async {
    const generic = LocationPoint(
      name: 'One Ayala',
      address: 'Ayala Avenue, Makati',
      latitude: 14.5494,
      longitude: 121.0278,
    );

    expect(await NcrPlacesIndex.needsPickupPointSelection(generic), isTrue);
  });

  test('specific pickup point skips gate picker', () async {
    final points = await NcrPlacesIndex.searchPickupPoints('mrt ayala');
    final specific = points.firstWhere(
      (p) => p.name.contains('MRT'),
      orElse: () => throw StateError('missing MRT pickup point'),
    );

    expect(specific.isSpecificPickupPoint, isTrue);
    expect(await NcrPlacesIndex.needsPickupPointSelection(specific), isFalse);
  });
}
