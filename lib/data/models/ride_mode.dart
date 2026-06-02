enum RideMode {
  motorcycle,
  car,
}

extension RideModeX on RideMode {
  String get displayName => switch (this) {
        RideMode.motorcycle => 'Motorcycle',
        RideMode.car => 'Car',
      };

  String get homeCardTitle => switch (this) {
        RideMode.motorcycle => 'MotoTaxi',
        RideMode.car => 'Car',
      };

  String get homeBadge => switch (this) {
        RideMode.motorcycle => 'FASTEST',
        RideMode.car => 'COMFORT',
      };
}
