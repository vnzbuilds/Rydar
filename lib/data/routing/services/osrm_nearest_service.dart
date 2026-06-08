import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rydar/data/models/location_point.dart';

/// Snaps a pin to the nearest drivable road using the public OSRM `/nearest` API.
class OsrmNearestService {
  OsrmNearestService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _baseHost = 'router.project-osrm.org';
  static const _profile = 'driving';

  Future<LocationPoint> snap(LocationPoint point) async {
    try {
      final uri = Uri.https(
        _baseHost,
        '/nearest/v1/$_profile/${point.longitude},${point.latitude}',
        {'number': '1'},
      );

      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 3));
      if (response.statusCode != 200) return point;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['code'] != 'Ok') return point;

      final waypoints = json['waypoints'];
      if (waypoints is! List || waypoints.isEmpty) return point;

      final wp = waypoints.first as Map<String, dynamic>;
      final location = wp['location'];
      if (location is! List || location.length < 2) return point;

      final lng = (location[0] as num).toDouble();
      final lat = (location[1] as num).toDouble();
      return point.copyWith(latitude: lat, longitude: lng);
    } catch (_) {
      return point;
    }
  }
}
