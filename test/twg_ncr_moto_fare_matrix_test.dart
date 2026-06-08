import 'package:flutter_test/flutter_test.dart';
import 'package:rydar/data/fare/services/twg_ncr_moto_fare_matrix.dart';

void main() {
  test('TWG base fare within first 2 km', () {
    expect(TwgNcrMotoFareMatrix.farePeso(2.0), 50);
    expect(TwgNcrMotoFareMatrix.farePeso(1.0), 50);
  });

  test('TWG tier 1: ₱10/km from km 3 through 7', () {
    expect(TwgNcrMotoFareMatrix.farePeso(3.0), 60);
    expect(TwgNcrMotoFareMatrix.farePeso(6.2), 92);
    expect(TwgNcrMotoFareMatrix.farePeso(7.0), 100);
  });

  test('TWG tier 2: ₱15/km after 7 km', () {
    expect(TwgNcrMotoFareMatrix.farePeso(8.0), 115);
    expect(TwgNcrMotoFareMatrix.farePeso(12.25), 179);
  });
}
