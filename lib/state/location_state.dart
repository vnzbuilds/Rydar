import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/services/location_service.dart';

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);
