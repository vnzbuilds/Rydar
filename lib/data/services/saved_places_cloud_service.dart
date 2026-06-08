import 'package:rydar/data/models/custom_saved_place.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/supabase_bootstrap.dart';
import 'package:rydar/state/profile_state.dart';

/// Syncs Home, Work, and custom saved places to Supabase `saved_places`.
class SavedPlacesCloudService {
  const SavedPlacesCloudService();

  bool get isAvailable => SupabaseBootstrap.isReady;

  Future<ProfileState> pull(String userId) async {
    final client = SupabaseBootstrap.client;
    if (client == null) return const ProfileState();

    final rows = await client
        .from('saved_places')
        .select()
        .eq('user_id', userId)
        .order('updated_at');

    LocationPoint? home;
    LocationPoint? work;
    final custom = <CustomSavedPlace>[];

    for (final row in rows) {
      final map = Map<String, dynamic>.from(row as Map);
      final kind = map['kind'] as String? ?? '';
      final location = _rowToLocation(map);
      if (location == null) continue;

      switch (kind) {
        case 'home':
          home = location;
        case 'work':
          work = location;
        case 'custom':
          final id = map['id'] as String? ?? '';
          if (id.isNotEmpty) {
            custom.add(CustomSavedPlace(id: id, location: location));
          }
        default:
          break;
      }
    }

    return ProfileState(
      homeLocation: home,
      workLocation: work,
      customPlaces: custom,
      isHydrated: true,
    );
  }

  Future<void> pushAll(String userId, ProfileState state) async {
    final client = SupabaseBootstrap.client;
    if (client == null) return;

    await _upsertPreset(userId, 'home', state.homeLocation);
    await _upsertPreset(userId, 'work', state.workLocation);

    await client.from('saved_places').delete().eq('user_id', userId).eq('kind', 'custom');

    for (final place in state.customPlaces) {
      await _insertCustom(userId, place.id, place.location);
    }
  }

  Future<String> insertCustom(String userId, LocationPoint location) async {
    final client = SupabaseBootstrap.client;
    if (client == null) {
      throw StateError('Supabase is not configured');
    }

    final row = await client
        .from('saved_places')
        .insert(_locationPayload(userId, 'custom', location))
        .select('id')
        .single();

    return row['id'] as String;
  }

  Future<void> deleteCustom(String userId, String placeId) async {
    final client = SupabaseBootstrap.client;
    if (client == null) return;

    await client
        .from('saved_places')
        .delete()
        .eq('user_id', userId)
        .eq('id', placeId)
        .eq('kind', 'custom');
  }

  Future<void> _upsertPreset(String userId, String kind, LocationPoint? location) async {
    final client = SupabaseBootstrap.client;
    if (client == null) return;

    await client.from('saved_places').delete().eq('user_id', userId).eq('kind', kind);

    if (location == null || location.address.trim().isEmpty) return;

    await client.from('saved_places').insert(_locationPayload(userId, kind, location));
  }

  Future<void> _insertCustom(String userId, String id, LocationPoint location) async {
    final client = SupabaseBootstrap.client;
    if (client == null) return;

    final payload = _locationPayload(userId, 'custom', location);
    if (_looksLikeUuid(id)) {
      payload['id'] = id;
    }

    await client.from('saved_places').insert(payload);
  }

  Map<String, dynamic> _locationPayload(
    String userId,
    String kind,
    LocationPoint location,
  ) {
    return {
      'user_id': userId,
      'kind': kind,
      'name': location.name,
      'address': location.address,
      'latitude': location.latitude,
      'longitude': location.longitude,
      if (location.venueName != null) 'venue_name': location.venueName,
      if (location.venueId != null) 'venue_id': location.venueId,
      if (location.pickupKind != null) 'pickup_kind': location.pickupKind,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  LocationPoint? _rowToLocation(Map<String, dynamic> row) {
    final address = (row['address'] as String? ?? '').trim();
    if (address.isEmpty) return null;

    return LocationPoint(
      name: row['name'] as String? ?? '',
      address: address,
      latitude: (row['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (row['longitude'] as num?)?.toDouble() ?? 0,
      venueName: row['venue_name'] as String?,
      venueId: row['venue_id'] as String?,
      pickupKind: row['pickup_kind'] as String?,
    );
  }

  bool _looksLikeUuid(String id) {
    return RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      caseSensitive: false,
    ).hasMatch(id);
  }
}
