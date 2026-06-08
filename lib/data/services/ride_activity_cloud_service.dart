import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/services/ride_activity_json.dart';
import 'package:rydar/data/services/supabase_bootstrap.dart';

class RideActivityCloudService {
  const RideActivityCloudService();

  bool get isAvailable => SupabaseBootstrap.isReady;

  Future<List<BookingRecord>> pull(String userId) async {
    final client = SupabaseBootstrap.client;
    if (client == null) return const [];

    final rows = await client
        .from('ride_activity')
        .select()
        .eq('user_id', userId)
        .order('opened_at', ascending: false)
        .limit(50);

    final records = <BookingRecord>[];
    for (final row in rows) {
      final record = RideActivityJson.decodeRow(Map<String, dynamic>.from(row as Map));
      if (record != null) records.add(record);
    }
    return records;
  }

  Future<void> push(String userId, BookingRecord record) async {
    final client = SupabaseBootstrap.client;
    if (client == null) return;

    final payload = RideActivityJson.encodeRow(record);
    payload['user_id'] = userId;

    await client.from('ride_activity').insert(payload);
  }

  Future<void> pushAll(String userId, List<BookingRecord> records) async {
    if (records.isEmpty) return;
    for (final record in records) {
      await push(userId, record);
    }
  }
}
