import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:rydar/data/mock/mock_locations.dart';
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
  static Map<String, dynamic> encodeProfile(ProfileState state) => {
        'home': locationToJson(state.homeLocation),
        'work': locationToJson(state.workLocation),
        'customPlaces': state.customPlaces.map(customToJson).toList(),
      };

  static ProfileState decodeProfile(Map<String, dynamic> map) {
    return ProfileState(
      homeLocation: locationFromJson(
        map['home'] as Map<String, dynamic>?,
        MockLocations.savedHome,
      ),
      workLocation: locationFromJson(
        map['work'] as Map<String, dynamic>?,
        MockLocations.savedWork,
      ),
      customPlaces: customListFromJson(map['customPlaces'] as List<dynamic>?),
    );
  }

  static Map<String, dynamic> locationToJson(LocationPoint p) => {
        'name': p.name,
        'address': p.address,
        'latitude': p.latitude,
        'longitude': p.longitude,
        'isCurrentLocation': p.isCurrentLocation,
      };

  static LocationPoint locationFromJson(
    Map<String, dynamic>? json,
    LocationPoint fallback,
  ) {
    if (json == null) return fallback;
    return LocationPoint(
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      isCurrentLocation: json['isCurrentLocation'] as bool? ?? false,
    );
  }

  static Map<String, dynamic> customToJson(CustomSavedPlace p) => {
        'id': p.id,
        'location': locationToJson(p.location),
      };

  static CustomSavedPlace customFromJson(Map<String, dynamic> json) {
    return CustomSavedPlace(
      id: json['id'] as String? ?? '',
      location: locationFromJson(
        json['location'] as Map<String, dynamic>?,
        MockLocations.savedHome,
      ),
    );
  }

  static List<CustomSavedPlace> customListFromJson(List<dynamic>? list) {
    if (list == null || list.isEmpty) return ProfileState.defaultCustomPlaces;
    return [
      for (final item in list)
        if (item is Map<String, dynamic>) customFromJson(item),
    ];
  }
}
