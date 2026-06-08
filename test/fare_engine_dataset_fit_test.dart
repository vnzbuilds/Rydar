import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydar/data/fare/services/fare_engine.dart';
import 'package:rydar/data/fare/services/time_context.dart';
import 'package:rydar/data/models/payment_method.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FareEngine engine;
  late List<_DatasetRow> rows;

  setUpAll(() async {
    engine = await FareEngine.loadFromAssets();
    rows = _loadDatasetRows('reference/rydar_normalized_price_dataset_v3.csv');
  });

  test('V3 normalized dataset is loaded for algorithm fit tests', () {
    expect(rows, hasLength(98));
    expect(rows.map((row) => row.provider).toSet(), {
      'angkas',
      'moveit',
      'joyride',
    });
  });

  test('FareEngine fits V3 in-sample data within expected tolerance', () {
    final errorsByProvider = <String, List<double>>{};
    final allErrors = <double>[];

    for (final row in rows) {
      final estimate = engine.estimate(
        providerCode: row.provider,
        paymentMethod: row.paymentMethod,
        distanceKm: row.distanceKm,
        at: TimeContext.sampleDateTime(row.timeBlock),
        inNcr: true,
        usedHaversineDistance: false,
      );

      final absoluteError = (estimate.farePeso - row.actualFare).abs();
      errorsByProvider.putIfAbsent(row.provider, () => []).add(absoluteError);
      allErrors.add(absoluteError);
    }

    expect(_mean(errorsByProvider['angkas']!), 0);
    expect(_mean(errorsByProvider['joyride']!), lessThanOrEqualTo(1.0));
    // Move It now uses published TWG matrix; V3 workbook rows used anchor sampling.
    expect(_mean(errorsByProvider['moveit']!), lessThanOrEqualTo(40.0));
    expect(_mean(allErrors), lessThanOrEqualTo(16.0));
    expect(allErrors.reduce((a, b) => a > b ? a : b), lessThanOrEqualTo(45));
  });

  test(
    'Angkas V3 rows are matched exactly because no time residual is needed',
    () {
      final angkasRows = rows.where((row) => row.provider == 'angkas');

      for (final row in angkasRows) {
        final estimate = engine.estimate(
          providerCode: row.provider,
          paymentMethod: row.paymentMethod,
          distanceKm: row.distanceKm,
          at: TimeContext.sampleDateTime(row.timeBlock),
          inNcr: true,
          usedHaversineDistance: false,
        );

        expect(
          estimate.farePeso,
          row.actualFare.round(),
          reason:
              '${row.provider} ${row.paymentMethod.name} '
              '${row.distanceKm}km ${row.timeBlock.name}',
        );
      }
    },
  );
}

List<_DatasetRow> _loadDatasetRows(String path) {
  final file = File(path);
  final lines = file.readAsLinesSync();
  final header = _parseCsvLine(lines.first);
  return [
    for (final line in lines.skip(1))
      if (line.trim().isNotEmpty)
        _DatasetRow.fromCsv(header, _parseCsvLine(line)),
  ];
}

List<String> _parseCsvLine(String line) {
  final values = <String>[];
  final buffer = StringBuffer();
  var inQuotes = false;

  for (var i = 0; i < line.length; i++) {
    final char = line[i];
    if (char == '"') {
      final nextIsQuote = i + 1 < line.length && line[i + 1] == '"';
      if (inQuotes && nextIsQuote) {
        buffer.write('"');
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (char == ',' && !inQuotes) {
      values.add(buffer.toString());
      buffer.clear();
    } else {
      buffer.write(char);
    }
  }
  values.add(buffer.toString());
  return values;
}

double _mean(List<double> values) =>
    values.reduce((a, b) => a + b) / values.length;

class _DatasetRow {
  const _DatasetRow({
    required this.provider,
    required this.paymentMethod,
    required this.actualFare,
    required this.distanceKm,
    required this.timeBlock,
  });

  final String provider;
  final PaymentMethod paymentMethod;
  final double actualFare;
  final double distanceKm;
  final TimeBlock timeBlock;

  factory _DatasetRow.fromCsv(List<String> header, List<String> values) {
    String value(String column) => values[header.indexOf(column)];

    return _DatasetRow(
      provider: value('app').toLowerCase().replaceAll(' ', ''),
      paymentMethod: PaymentMethod.values.byName(
        value('payment').toLowerCase(),
      ),
      actualFare: double.parse(value('price')),
      distanceKm: double.parse(value('km_mid')),
      timeBlock: TimeBlock.values.byName(value('time_block')),
    );
  }
}
