import 'package:intl/intl.dart';

abstract final class Formatters {
  static final currency = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '₱',
    decimalDigits: 0,
  );

  static String fare(double amount) => currency.format(amount.round());

  static String eta(int minutes) => '$minutes min';
}
