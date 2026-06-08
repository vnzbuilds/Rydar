enum TimeBlock {
  morning,
  midday,
  afternoon,
  evening,
  night;

  String get key => name;
}

abstract final class TimeContext {
  static TimeBlock fromDateTime(DateTime dateTime) {
    final hour = dateTime.hour;
    if (hour >= 6 && hour < 10) return TimeBlock.morning;
    if (hour >= 10 && hour < 14) return TimeBlock.midday;
    if (hour >= 14 && hour < 17) return TimeBlock.afternoon;
    if (hour >= 17 && hour < 21) return TimeBlock.evening;
    return TimeBlock.night;
  }

  /// Fixed DateTime for a given [TimeBlock] (useful in tests).
  static DateTime sampleDateTime(TimeBlock block) {
    final hour = switch (block) {
      TimeBlock.morning => 8,
      TimeBlock.midday => 12,
      TimeBlock.afternoon => 15,
      TimeBlock.evening => 18,
      TimeBlock.night => 22,
    };
    return DateTime(2026, 6, 2, hour);
  }
}
