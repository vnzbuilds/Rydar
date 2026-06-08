import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:rydar/data/models/location_point.dart';

class LocationPermissionException implements Exception {
  const LocationPermissionException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Current location permission state for onboarding UI.
enum AppLocationPermission {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

class LocationService {
  LocationService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _userAgent = 'RYDAR/1.0 (ride-comparison-demo)';

  Future<AppLocationPermission> permissionStatus() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return AppLocationPermission.serviceDisabled;

    return _mapPermission(await Geolocator.checkPermission());
  }

  Future<AppLocationPermission> requestPermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return AppLocationPermission.serviceDisabled;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return _mapPermission(permission);
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  AppLocationPermission _mapPermission(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => AppLocationPermission.granted,
      LocationPermission.deniedForever => AppLocationPermission.deniedForever,
      _ => AppLocationPermission.denied,
    };
  }

  Future<bool> requestPermissionIfNeeded() async {
    final status = await requestPermission();
    return status == AppLocationPermission.granted;
  }

  Future<LocationPoint> currentLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationPermissionException(
        'Location services are disabled. Please enable location services.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationPermissionException(
        'Location permission is needed to use your current pickup location.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionException(
        'Location permission is permanently denied. Enable it in Settings or choose pickup manually.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    return reverseGeocode(
      latitude: position.latitude,
      longitude: position.longitude,
      currentLocation: true,
    );
  }

  Future<LocationPoint> reverseGeocode({
    required double latitude,
    required double longitude,
    bool currentLocation = false,
  }) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'format': 'jsonv2',
      'addressdetails': '1',
    });

    try {
      final response = await _client
          .get(uri, headers: const {'User-Agent': _userAgent})
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final display = json['display_name']?.toString();
        final address = json['address'];
        final name = _nameFromAddress(address, display) ?? 'Pinned location';
        final shortAddress = _shortAddress(address, display);
        return LocationPoint(
          name: currentLocation ? 'Current Location' : name,
          address: shortAddress,
          latitude: latitude,
          longitude: longitude,
          isCurrentLocation: currentLocation,
        );
      }
    } catch (_) {
      // Fall through to coordinate label.
    }

    final coords =
        '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
    return LocationPoint(
      name: currentLocation ? 'Current Location' : 'Locating Location',
      address: coords,
      latitude: latitude,
      longitude: longitude,
      isCurrentLocation: currentLocation,
    );
  }

  String? _nameFromAddress(dynamic rawAddress, String? display) {
    if (rawAddress is Map<String, dynamic>) {
      for (final key in [
        'amenity',
        'building',
        'shop',
        'tourism',
        'office',
        'road',
        'suburb',
        'quarter',
      ]) {
        final value = rawAddress[key]?.toString();
        if (value != null && value.trim().isNotEmpty) return value;
      }
    }
    return display?.split(',').first.trim();
  }

  String _shortAddress(dynamic rawAddress, String? display) {
    if (rawAddress is Map<String, dynamic>) {
      final parts = <String>[
        rawAddress['amenity']?.toString() ?? '',
        rawAddress['building']?.toString() ?? '',
        rawAddress['road']?.toString() ?? '',
        rawAddress['neighbourhood']?.toString() ??
            rawAddress['suburb']?.toString() ??
            rawAddress['quarter']?.toString() ??
            rawAddress['village']?.toString() ??
            '',
        rawAddress['city']?.toString() ??
            rawAddress['municipality']?.toString() ??
            rawAddress['town']?.toString() ??
            rawAddress['city_district']?.toString() ??
            '',
        rawAddress['state']?.toString() ?? '',
      ].where((part) => part.trim().isNotEmpty).toList();
      if (parts.isNotEmpty) return parts.join(', ');
    }
    return display ?? 'Unknown address';
  }
}
