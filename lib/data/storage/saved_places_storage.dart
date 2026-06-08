import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:rydar/data/models/custom_saved_place.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/state/profile_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Single source of truth for Home, Work, and custom saved places.
abstract interface class SavedPlacesStorage {
  Future<ProfileState> load();
  Future<void> save(ProfileState state);

  /// Disk when available; in-memory fallback (e.g. web hot-reload before plugin registers).
  static Future<SavedPlacesStorage> create() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return SharedPreferencesSavedPlacesStorage(prefs);
    } catch (e, st) {
      debugPrint('SavedPlacesStorage: prefs unavailable, using memory — $e\n$st');
      return InMemorySavedPlacesStorage();
    }
  }
}

class SharedPreferencesSavedPlacesStorage implements SavedPlacesStorage {
  SharedPreferencesSavedPlacesStorage(this._prefs);

  static const _storageKey = 'rydar_saved_places_v1';
  final SharedPreferences _prefs;

  @override
  Future<ProfileState> load() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const ProfileState();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return SavedPlacesJson.decodeProfile(map);
    } catch (_) {
      return const ProfileState();
    }
  }

  @override
  Future<void> save(ProfileState state) async {
    await _prefs.setString(_storageKey, jsonEncode(SavedPlacesJson.encodeProfile(state)));
  }
}

class InMemorySavedPlacesStorage implements SavedPlacesStorage {
  ProfileState _cache = const ProfileState();

  @override
  Future<ProfileState> load() async => _cache;

  @override
  Future<void> save(ProfileState state) async {
    _cache = state;
  }
}

/// JSON helpers shared by disk + memory backends.
abstract final class SavedPlacesJson {
  static Map<String, dynamic> encodeProfile(ProfileState state) {
    return {
      if (state.homeLocation != null)
        'home': locationToJson(state.homeLocation!),
      if (state.workLocation != null)
        'work': locationToJson(state.workLocation!),
      'customPlaces': state.customPlaces.map(customToJson).toList(),
    };
  }

  static ProfileState decodeProfile(Map<String, dynamic> map) {
    return sanitizeLegacyDefaults(
      ProfileState(
        homeLocation: optionalLocationFromJson(map['home'] as Map<String, dynamic>?),
        workLocation: optionalLocationFromJson(map['work'] as Map<String, dynamic>?),
        customPlaces: customListFromJson(map['customPlaces'] as List<dynamic>?),
      ),
    );
  }

  /// Drops seeded Home/Work from older builds so profile starts unset.
  static ProfileState sanitizeLegacyDefaults(ProfileState state) {
    return state.copyWith(
      clearHome: _isLegacyMockPreset(state.homeLocation, home: true),
      clearWork: _isLegacyMockPreset(state.workLocation, home: false),
    );
  }

  static bool _isLegacyMockPreset(LocationPoint? point, {required bool home}) {
    if (point == null) return false;
    final addr = point.address.trim().toLowerCase();
    if (home) {
      if (addr.contains('high street') && addr.contains('bgc')) return true;
      return _near(point.latitude, point.longitude, 14.5511, 121.0502);
    }
    if (addr.contains('ayala triangle')) return true;
    if (addr.contains('paseo de roxas') && addr.contains('makati')) return true;
    return _near(point.latitude, point.longitude, 14.5578, 121.0254);
  }

  static bool _near(double lat, double lng, double refLat, double refLng) {
    return (lat - refLat).abs() < 0.002 && (lng - refLng).abs() < 0.002;
  }

  static Map<String, dynamic> locationToJson(LocationPoint p) => {
        'name': p.name,
        'address': p.address,
        'latitude': p.latitude,
        'longitude': p.longitude,
        'isCurrentLocation': p.isCurrentLocation,
        if (p.venueName != null) 'venueName': p.venueName,
        if (p.venueId != null) 'venueId': p.venueId,
        if (p.pickupKind != null) 'pickupKind': p.pickupKind,
      };

  static LocationPoint? optionalLocationFromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final address = json['address'] as String? ?? '';
    if (address.trim().isEmpty) return null;
    return LocationPoint(
      name: json['name'] as String? ?? '',
      address: address,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      isCurrentLocation: json['isCurrentLocation'] as bool? ?? false,
      venueName: json['venueName'] as String?,
      venueId: json['venueId'] as String?,
      pickupKind: json['pickupKind'] as String?,
    );
  }

  static Map<String, dynamic> customToJson(CustomSavedPlace p) => {
        'id': p.id,
        'location': locationToJson(p.location),
      };

  static CustomSavedPlace customFromJson(Map<String, dynamic> json) {
    return CustomSavedPlace(
      id: json['id'] as String? ?? '',
      location: optionalLocationFromJson(
            json['location'] as Map<String, dynamic>?,
          ) ??
          const LocationPoint(name: '', address: '', latitude: 0, longitude: 0),
    );
  }

  static List<CustomSavedPlace> customListFromJson(List<dynamic>? list) {
    if (list == null || list.isEmpty) return const [];
    return [
      for (final item in list)
        if (item is Map<String, dynamic>) customFromJson(item),
    ];
  }
}
