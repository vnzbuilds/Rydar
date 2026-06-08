import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/models/custom_saved_place.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/saved_places_cloud_service.dart';
import 'package:rydar/data/storage/saved_places_storage.dart';

/// In-memory view of [SavedPlacesStorage] — Set Route chips + Profile read this.
class ProfileState {
  const ProfileState({
    this.isLoggedIn = false,
    this.userName = 'Kanya Suwan',
    this.email = 'kanya@example.com',
    this.homeLocation,
    this.workLocation,
    this.customPlaces = const [],
    this.isHydrated = false,
  });

  final bool isLoggedIn;
  final String userName;
  final String email;
  final LocationPoint? homeLocation;
  final LocationPoint? workLocation;
  final List<CustomSavedPlace> customPlaces;
  final bool isHydrated;

  bool get hasSavedPlaces =>
      homeLocation != null ||
      workLocation != null ||
      customPlaces.isNotEmpty;

  ProfileState copyWith({
    bool? isLoggedIn,
    String? userName,
    String? email,
    LocationPoint? homeLocation,
    LocationPoint? workLocation,
    List<CustomSavedPlace>? customPlaces,
    bool? isHydrated,
    bool clearHome = false,
    bool clearWork = false,
  }) {
    return ProfileState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      homeLocation: clearHome ? null : (homeLocation ?? this.homeLocation),
      workLocation: clearWork ? null : (workLocation ?? this.workLocation),
      customPlaces: customPlaces ?? this.customPlaces,
      isHydrated: isHydrated ?? this.isHydrated,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier(this._storage, this._cloud) : super(const ProfileState()) {
    unawaited(_hydrate());
  }

  final SavedPlacesStorage _storage;
  final SavedPlacesCloudService _cloud;
  String? _cloudUserId;

  Future<void> _hydrate() async {
    try {
      state = state.copyWith(isHydrated: true);
    } catch (e, st) {
      debugPrint('ProfileNotifier hydrate failed: $e\n$st');
      state = state.copyWith(isHydrated: true);
    }
  }

  void _persist() {
    if (!state.isHydrated || _cloudUserId == null) return;
    unawaited(
      _storage.save(state).catchError((Object e, StackTrace st) {
        debugPrint('ProfileNotifier persist failed: $e\n$st');
      }),
    );
    _pushToCloud();
  }

  void _pushToCloud() {
    final userId = _cloudUserId;
    if (userId == null || !_cloud.isAvailable) return;
    unawaited(
      _cloud.pushAll(userId, state).catchError((Object e, StackTrace st) {
        debugPrint('ProfileNotifier cloud push failed: $e\n$st');
      }),
    );
  }

  Future<void> syncFromCloud(String userId) async {
    _cloudUserId = userId;
    if (!_cloud.isAvailable) return;

    try {
      final cloud = await _cloud.pull(userId);
      if (cloud.hasSavedPlaces) {
        state = state.copyWith(
          homeLocation: cloud.homeLocation,
          workLocation: cloud.workLocation,
          customPlaces: cloud.customPlaces,
          isHydrated: true,
        );
        await _storage.save(state);
      } else if (state.hasSavedPlaces) {
        await _cloud.pushAll(userId, state);
        final refreshed = await _cloud.pull(userId);
        state = refreshed.copyWith(isHydrated: true);
        await _storage.save(state);
      }
    } catch (e, st) {
      debugPrint('ProfileNotifier cloud pull failed: $e\n$st');
    }
  }

  void clearCloudUser() {
    _cloudUserId = null;
  }

  Future<void> clearAccountData() async {
    _cloudUserId = null;
    state = const ProfileState(isHydrated: true);
    try {
      await _storage.save(state);
    } catch (e, st) {
      debugPrint('ProfileNotifier clearAccountData failed: $e\n$st');
    }
  }

  void toggleLogin() {
    state = state.copyWith(isLoggedIn: !state.isLoggedIn);
    _persist();
  }

  void updateHome(LocationPoint location) {
    if (_cloudUserId == null) return;
    state = state.copyWith(homeLocation: location);
    _persist();
  }

  void updateWork(LocationPoint location) {
    if (_cloudUserId == null) return;
    state = state.copyWith(workLocation: location);
    _persist();
  }

  Future<void> addCustomPlace(LocationPoint location) async {
    if (_cloudUserId == null) return;
    var id = DateTime.now().millisecondsSinceEpoch.toString();
    if (_cloudUserId != null && _cloud.isAvailable) {
      try {
        id = await _cloud.insertCustom(_cloudUserId!, location);
      } catch (e, st) {
        debugPrint('ProfileNotifier cloud insert custom failed: $e\n$st');
      }
    }
    state = state.copyWith(
      customPlaces: [
        CustomSavedPlace(id: id, location: location),
        ...state.customPlaces,
      ],
    );
    _persist();
  }

  void updateCustomPlace(String id, LocationPoint location) {
    if (_cloudUserId == null) return;
    state = state.copyWith(
      customPlaces: [
        for (final p in state.customPlaces)
          if (p.id == id) p.copyWith(location: location) else p,
      ],
    );
    _persist();
  }

  void removeCustomPlace(String id) {
    if (_cloudUserId == null) return;
    state = state.copyWith(
      customPlaces: state.customPlaces.where((p) => p.id != id).toList(),
    );
    _persist();
    final userId = _cloudUserId;
    if (userId != null && _cloud.isAvailable) {
      unawaited(
        _cloud.deleteCustom(userId, id).catchError((Object e, StackTrace st) {
          debugPrint('ProfileNotifier cloud delete custom failed: $e\n$st');
        }),
      );
    }
  }
}

final savedPlacesCloudServiceProvider = Provider<SavedPlacesCloudService>(
  (ref) => const SavedPlacesCloudService(),
);

final savedPlacesStorageProvider = Provider<SavedPlacesStorage>(
  (ref) => throw UnimplementedError(
    'Override savedPlacesStorageProvider in main() after SavedPlacesStorage.create().',
  ),
);

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(
    ref.watch(savedPlacesStorageProvider),
    ref.watch(savedPlacesCloudServiceProvider),
  );
});
