import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rydar/data/models/location_point.dart';

/// Snaps a map pin to the nearest routable road using GraphHopper `/nearest`.
class PinSnapService {
  PinSnapService({required Uri baseUrl, http.Client? client})
    : _baseUrl = baseUrl,
      _client = client ?? http.Client();

  final Uri _baseUrl;
  final http.Client _client;

  Future<LocationPoint> snap(LocationPoint point) async {
    try {
      final uri = _baseUrl.replace(
        path: '${_baseUrl.path}/nearest',
        queryParameters: {
          'point': '${point.latitude},${point.longitude}',
          'profile': 'motorcycle',
        },
      );

      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 2));
      if (response.statusCode != 200) return point;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final coords = json['coordinates'];
      if (coords is! List || coords.length < 2) return point;

      final lng = (coords[0] as num).toDouble();
      final lat = (coords[1] as num).toDouble();
      return point.copyWith(latitude: lat, longitude: lng);
    } catch (_) {
      return point;
    }
  }
}
