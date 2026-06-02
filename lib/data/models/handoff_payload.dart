import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/provider_quote.dart';
import 'package:rydar/data/models/ride_mode.dart';

/// Data passed from RYDAR to an external (simulated) provider booking flow.
class HandoffPayload {
  const HandoffPayload({
    required this.providerCode,
    required this.providerName,
    required this.mode,
    required this.pickup,
    required this.dropoff,
    required this.quote,
    required this.seatCount,
    this.bookingToken,
  });

  final String providerCode;
  final String providerName;
  final RideMode mode;
  final LocationPoint pickup;
  final LocationPoint dropoff;
  final ProviderQuote quote;
  final int seatCount;
  final String? bookingToken;
}
