import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/services/auth_service.dart';
import 'package:rydar/data/services/recent_destinations_cloud_service.dart';
import 'package:rydar/data/services/ride_activity_cloud_service.dart';
import 'package:rydar/state/auth_state.dart';
import 'package:rydar/state/profile_state.dart';
import 'package:rydar/state/ride_session.dart';

final rideActivityCloudServiceProvider = Provider<RideActivityCloudService>(
  (ref) => const RideActivityCloudService(),
);

final recentDestinationsCloudServiceProvider =
    Provider<RecentDestinationsCloudService>(
  (ref) => const RecentDestinationsCloudService(),
);

/// Syncs saved places, ride history, and recent destinations with Supabase.
class AccountCloudSync extends ConsumerStatefulWidget {
  const AccountCloudSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AccountCloudSync> createState() => _AccountCloudSyncState();
}

class _AccountCloudSyncState extends ConsumerState<AccountCloudSync> {
  String? _cloudUserId;
  var _syncingHistory = false;
  var _syncingDestinations = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AuthUserView?>>(authUserProvider, (previous, next) {
      final user = next.valueOrNull;
      final previousUser = previous?.valueOrNull;

      if (user != null && previousUser?.id != user.id) {
        _cloudUserId = user.id;
        unawaited(_onSignedIn(user.id));
      } else if (user == null && previousUser != null) {
        _onSignedOut();
      }
    });

    ref.listen(rideSessionProvider.select((s) => s.bookings), (previous, next) {
      if (_syncingHistory) return;
      final userId = _cloudUserId;
      if (userId == null || next.isEmpty) return;
      if (previous != null &&
          previous.isNotEmpty &&
          previous.first.id == next.first.id) {
        return;
      }
      unawaited(_pushLatestRide(userId, next.first));
    });

    ref.listen(
      rideSessionProvider.select(
        (s) => (s.recentDestinations, s.destinationUseCounts),
      ),
      (previous, next) {
        if (_syncingDestinations) return;
        final userId = _cloudUserId;
        if (userId == null) return;
        if (previous == next) return;
        unawaited(_pushDestinations(userId, next.$1, next.$2));
      },
    );

    return widget.child;
  }

  Future<void> _onSignedIn(String userId) async {
    await ref.read(profileProvider.notifier).syncFromCloud(userId);
    await _pullRideHistory(userId);
    await _pullDestinations(userId);
  }

  void _onSignedOut() {
    _cloudUserId = null;
    ref.read(profileProvider.notifier).clearAccountData();
    ref.read(rideSessionProvider.notifier).clearBookings();
    ref.read(rideSessionProvider.notifier).clearRecentDestinations();
  }

  Future<void> _pullRideHistory(String userId) async {
    final cloud = ref.read(rideActivityCloudServiceProvider);
    if (!cloud.isAvailable) return;

    _syncingHistory = true;
    try {
      final remote = await cloud.pull(userId);
      if (remote.isNotEmpty) {
        ref.read(rideSessionProvider.notifier).setBookings(remote);
      }
    } catch (e, st) {
      debugPrint('AccountCloudSync ride pull failed: $e\n$st');
    } finally {
      _syncingHistory = false;
    }
  }

  Future<void> _pullDestinations(String userId) async {
    final cloud = ref.read(recentDestinationsCloudServiceProvider);
    if (!cloud.isAvailable) return;

    _syncingDestinations = true;
    try {
      final remote = await cloud.pull(userId);
      final session = ref.read(rideSessionProvider);
      if (remote.recent.isNotEmpty) {
        ref.read(rideSessionProvider.notifier).setRecentDestinations(
              remote.recent,
              remote.useCounts,
            );
      } else if (session.recentDestinations.isNotEmpty) {
        await cloud.push(
          userId,
          session.recentDestinations,
          session.destinationUseCounts,
        );
      }
    } catch (e, st) {
      debugPrint('AccountCloudSync destinations pull failed: $e\n$st');
    } finally {
      _syncingDestinations = false;
    }
  }

  Future<void> _pushLatestRide(String userId, BookingRecord record) async {
    final cloud = ref.read(rideActivityCloudServiceProvider);
    if (!cloud.isAvailable) return;

    try {
      await cloud.push(userId, record);
    } catch (e, st) {
      debugPrint('AccountCloudSync ride push failed: $e\n$st');
    }
  }

  Future<void> _pushDestinations(
    String userId,
    List<LocationPoint> recent,
    Map<String, int> useCounts,
  ) async {
    final cloud = ref.read(recentDestinationsCloudServiceProvider);
    if (!cloud.isAvailable) return;

    try {
      await cloud.push(
        userId,
        recent,
        useCounts,
      );
    } catch (e, st) {
      debugPrint('AccountCloudSync destinations push failed: $e\n$st');
    }
  }
}
