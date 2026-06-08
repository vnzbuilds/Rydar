import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/supabase_bootstrap.dart';
import 'package:rydar/data/storage/saved_places_storage.dart';

class RecentDestinationsCloudService {
  const RecentDestinationsCloudService();

  bool get isAvailable => SupabaseBootstrap.isReady;

  Future<RecentDestinationsSnapshot> pull(String userId) async {
    final client = SupabaseBootstrap.client;
    if (client == null) return const RecentDestinationsSnapshot();

    final row = await client
        .from('profiles')
        .select('recent_destinations, destination_use_counts')
        .eq('id', userId)
        .maybeSingle();

    if (row == null) return const RecentDestinationsSnapshot();

    final map = Map<String, dynamic>.from(row);
    return RecentDestinationsSnapshot(
      recent: _decodeLocations(map['recent_destinations']),
      useCounts: _decodeCounts(map['destination_use_counts']),
    );
  }

  Future<void> push(
    String userId,
    List<LocationPoint> recent,
    Map<String, int> useCounts,
  ) async {
    final client = SupabaseBootstrap.client;
    if (client == null) return;

    await client.from('profiles').update({
      'recent_destinations': [
        for (final point in recent) SavedPlacesJson.locationToJson(point),
      ],
      'destination_use_counts': useCounts,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', userId);
  }

  List<LocationPoint> _decodeLocations(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map)
          SavedPlacesJson.optionalLocationFromJson(
            Map<String, dynamic>.from(item),
          ),
    ].whereType<LocationPoint>().toList();
  }

  Map<String, int> _decodeCounts(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final entry in raw.entries)
        if (entry.key is String && entry.value is num)
          entry.key as String: (entry.value as num).toInt(),
    };
  }
}

class RecentDestinationsSnapshot {
  const RecentDestinationsSnapshot({
    this.recent = const [],
    this.useCounts = const {},
  });

  final List<LocationPoint> recent;
  final Map<String, int> useCounts;

  bool get isEmpty => recent.isEmpty && useCounts.isEmpty;
}
