import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/mock/mock_locations.dart';
import 'package:rydar/data/models/custom_saved_place.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/storage/saved_places_storage.dart';

/// In-memory view of [SavedPlacesStorage] — Set Route chips + Profile read this.
class ProfileState {
  const ProfileState({
    this.isLoggedIn = false,
    this.userName = 'Kanya Suwan',
    this.email = 'kanya@example.com',
    this.homeLocation = MockLocations.savedHome,
    this.workLocation = MockLocations.savedWork,
    this.customPlaces = ProfileState.defaultCustomPlaces,
    this.isHydrated = false,
  });

  static const defaultCustomPlaces = [
    CustomSavedPlace(
      id: 'gym',
      location: LocationPoint(
        name: 'Gym',
        address: 'Legazpi Active Zone, Makati',
        latitude: 14.5534,
        longitude: 121.0188,
      ),
    ),
    CustomSavedPlace(
      id: 'mom',
      location: LocationPoint(
        name: "Mom's House",
        address: 'Marikina Heights, Marikina',
        latitude: 14.6302,
        longitude: 121.1024,
      ),
    ),
  ];

  final bool isLoggedIn;
  final String userName;
  final String email;
  final LocationPoint homeLocation;
  final LocationPoint workLocation;
  final List<CustomSavedPlace> customPlaces;
  final bool isHydrated;

  ProfileState copyWith({
    bool? isLoggedIn,
    String? userName,
    String? email,
    LocationPoint? homeLocation,
    LocationPoint? workLocation,
    List<CustomSavedPlace>? customPlaces,
    bool? isHydrated,
  }) {
    return ProfileState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      homeLocation: homeLocation ?? this.homeLocation,
      workLocation: workLocation ?? this.workLocation,
      customPlaces: customPlaces ?? this.customPlaces,
      isHydrated: isHydrated ?? this.isHydrated,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier(this._storage) : super(const ProfileState()) {
    unawaited(_hydrate());
  }

  final SavedPlacesStorage _storage;

  Future<void> _hydrate() async {
    try {
      final loaded = await _storage.load();
      state = loaded.copyWith(isHydrated: true);
    } catch (e, st) {
      debugPrint('ProfileNotifier hydrate failed: $e\n$st');
      state = state.copyWith(isHydrated: true);
    }
  }

  void _persist() {
    if (!state.isHydrated) return;
    unawaited(
      _storage.save(state).catchError((Object e, StackTrace st) {
        debugPrint('ProfileNotifier persist failed: $e\n$st');
      }),
    );
  }

  void toggleLogin() {
    state = state.copyWith(isLoggedIn: !state.isLoggedIn);
    _persist();
  }

  void updateHome(LocationPoint location) {
    state = state.copyWith(homeLocation: location);
    _persist();
  }

  void updateWork(LocationPoint location) {
    state = state.copyWith(workLocation: location);
    _persist();
  }

  void addCustomPlace(LocationPoint location) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    state = state.copyWith(
      customPlaces: [
        CustomSavedPlace(id: id, location: location),
        ...state.customPlaces,
      ],
    );
    _persist();
  }

  void updateCustomPlace(String id, LocationPoint location) {
    state = state.copyWith(
      customPlaces: [
        for (final p in state.customPlaces)
          if (p.id == id) p.copyWith(location: location) else p,
      ],
    );
    _persist();
  }

  void removeCustomPlace(String id) {
    state = state.copyWith(
      customPlaces: state.customPlaces.where((p) => p.id != id).toList(),
    );
    _persist();
  }
}

final savedPlacesStorageProvider = Provider<SavedPlacesStorage>(
  (ref) => throw UnimplementedError(
    'Override savedPlacesStorageProvider in main() after SavedPlacesStorage.create().',
  ),
);

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ref.watch(savedPlacesStorageProvider));
});
