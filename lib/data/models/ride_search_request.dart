import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/payment_method.dart';
import 'package:rydar/data/models/ride_mode.dart';

/// Payload RYDAR sends to aggregate provider quote APIs.
class RideSearchRequest {
  const RideSearchRequest({
    required this.mode,
    required this.pickup,
    required this.dropoff,
    required this.distanceKm,
    required this.durationMin,
    this.paymentMethod = PaymentMethod.cash,
    this.seatCount = 1,
  });

  final RideMode mode;
  final LocationPoint pickup;
  final LocationPoint dropoff;
  final double distanceKm;
  final int durationMin;
  final PaymentMethod paymentMethod;
  final int seatCount;
}
