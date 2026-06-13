import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/ride_activity_json.dart';
import 'package:rydar/data/storage/saved_places_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Locally persisted ride activity: opened rides + recent destinations.
class RideActivitySnapshot {
  const RideActivitySnapshot({
    this.bookings = const [],
    this.recentDestinations = const [],
    this.destinationUseCounts = const {},
  });

  final List<BookingRecord> bookings;
  final List<LocationPoint> recentDestinations;
  final Map<String, int> destinationUseCounts;

  bool get isEmpty => bookings.isEmpty && recentDestinations.isEmpty;
}

/// Device-local source of truth for ride history; cloud sync overlays it
/// when the user signs in.
abstract interface class RideActivityStorage {
  Future<RideActivitySnapshot> load();
  Future<void> save(RideActivitySnapshot snapshot);

  /// Disk when available; in-memory fallback (e.g. web hot-reload before plugin registers).
  static Future<RideActivityStorage> create() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return SharedPreferencesRideActivityStorage(prefs);
    } catch (e, st) {
      debugPrint('RideActivityStorage: prefs unavailable, using memory — $e\n$st');
      return InMemoryRideActivityStorage();
    }
  }
}

class SharedPreferencesRideActivityStorage implements RideActivityStorage {
  SharedPreferencesRideActivityStorage(this._prefs);

  static const _storageKey = 'rydar_ride_activity_v1';
  final SharedPreferences _prefs;

  @override
  Future<RideActivitySnapshot> load() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const RideActivitySnapshot();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return RideActivitySnapshot(
        bookings: [
          for (final row in (map['bookings'] as List<dynamic>? ?? const []))
            if (row is Map)
              if (RideActivityJson.decodeRow(Map<String, dynamic>.from(row))
                  case final record?)
                record,
        ],
        recentDestinations: [
          for (final item in (map['recent'] as List<dynamic>? ?? const []))
            if (item is Map)
              if (SavedPlacesJson.optionalLocationFromJson(
                    Map<String, dynamic>.from(item),
                  )
                  case final location?)
                location,
        ],
        destinationUseCounts: {
          for (final entry
              in (map['useCounts'] as Map<String, dynamic>? ?? const {})
                  .entries)
            if (entry.value is num) entry.key: (entry.value as num).toInt(),
        },
      );
    } catch (_) {
      return const RideActivitySnapshot();
    }
  }

  @override
  Future<void> save(RideActivitySnapshot snapshot) async {
    await _prefs.setString(
      _storageKey,
      jsonEncode({
        'bookings': [
          for (final record in snapshot.bookings.take(20))
            RideActivityJson.encodeRow(record),
        ],
        'recent': [
          for (final location in snapshot.recentDestinations)
            SavedPlacesJson.locationToJson(location),
        ],
        'useCounts': snapshot.destinationUseCounts,
      }),
    );
  }
}

class InMemoryRideActivityStorage implements RideActivityStorage {
  RideActivitySnapshot _cache = const RideActivitySnapshot();

  @override
  Future<RideActivitySnapshot> load() async => _cache;

  @override
  Future<void> save(RideActivitySnapshot snapshot) async {
    _cache = snapshot;
  }
}
