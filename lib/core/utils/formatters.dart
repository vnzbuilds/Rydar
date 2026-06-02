import 'package:intl/intl.dart';

abstract final class Formatters {
  static final currency = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '₱',
    decimalDigits: 2,
  );

  static String fare(double amount) => currency.format(amount);

  static String eta(int minutes) => '$minutes min';
}
