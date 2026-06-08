enum PaymentMethod { cash, card }

extension PaymentMethodX on PaymentMethod {
  String get displayName => switch (this) {
    PaymentMethod.cash => 'Cash',
    PaymentMethod.card => 'Card',
  };

  String get code => switch (this) {
    PaymentMethod.cash => 'CASH',
    PaymentMethod.card => 'CARD',
  };
}
