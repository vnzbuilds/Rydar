import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';

/// Provider app brand colors — used for Open/handoff actions only.
/// RYDAR chrome (Compare, sign-in, copy, etc.) stays [AppColors.primaryLime].
abstract final class ProviderBrandColors {
  /// Angkas logo cyan.
  static const angkas = Color(0xFF21AADE);

  /// JoyRide logo navy.
  static const joyride = Color(0xFF1B2F6E);

  /// Move It logo red.
  static const moveIt = Color(0xFFE2231A);

  static Color forCode(String providerCode) => switch (providerCode.toLowerCase()) {
        'angkas' => angkas,
        'joyride' => joyride,
        'moveit' => moveIt,
        _ => AppColors.primaryLime,
      };

  static Color onBrand(String providerCode) =>
      onBrandForBackground(forCode(providerCode));

  static Color onBrandForBackground(Color background) {
    return background.computeLuminance() > 0.55
        ? AppColors.onPrimaryLime
        : Colors.white;
  }
}
