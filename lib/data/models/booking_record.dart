import 'package:rydar/data/models/handoff_payload.dart';

class BookingRecord {
  const BookingRecord({
    required this.id,
    required this.confirmedAt,
    required this.payload,
    required this.paymentMethod,
  });

  final String id;
  final DateTime confirmedAt;
  final HandoffPayload payload;
  final String paymentMethod;
}
