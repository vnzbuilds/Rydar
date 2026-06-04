import 'package:flutter/material.dart';

/// Respects system reduced-motion settings.
abstract final class MotionPolicy {
  static bool enabled(BuildContext context) {
    return !MediaQuery.disableAnimationsOf(context);
  }
}
