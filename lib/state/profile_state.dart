import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/mock/mock_locations.dart';
import 'package:rydar/data/models/location_point.dart';

class ProfileState {
  const ProfileState({
    this.isLoggedIn = false,
    this.userName = 'Kanya Suwan',
    this.email = 'kanya@example.com',
    this.homeLocation = MockLocations.savedHome,
    this.workLocation = MockLocations.savedWork,
  });

  final bool isLoggedIn;
  final String userName;
  final String email;
  final LocationPoint homeLocation;
  final LocationPoint workLocation;

  ProfileState copyWith({
    bool? isLoggedIn,
    String? userName,
    String? email,
    LocationPoint? homeLocation,
    LocationPoint? workLocation,
  }) {
    return ProfileState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      homeLocation: homeLocation ?? this.homeLocation,
      workLocation: workLocation ?? this.workLocation,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier() : super(const ProfileState());

  void toggleLogin() => state = state.copyWith(isLoggedIn: !state.isLoggedIn);

  void updateHome(LocationPoint location) {
    state = state.copyWith(homeLocation: location);
  }

  void updateWork(LocationPoint location) {
    state = state.copyWith(workLocation: location);
  }

  void removeHome() {
    state = state.copyWith(
      homeLocation: const LocationPoint(
        name: 'Home',
        address: 'Not set',
        latitude: 14.5511,
        longitude: 121.0502,
      ),
    );
  }

  void removeWork() {
    state = state.copyWith(
      workLocation: const LocationPoint(
        name: 'Work',
        address: 'Not set',
        latitude: 14.5578,
        longitude: 121.0254,
      ),
    );
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>(
  (ref) => ProfileNotifier(),
);
