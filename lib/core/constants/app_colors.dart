import 'package:flutter/material.dart';

/// RYDAR design tokens aligned with Figma file Ryder (1RqSAV2miI92dto5n7SkH6).
abstract final class AppColors {
  /// Unified app canvas — matches ambient flare base.
  static const Color background = Color(0xFF0A0A0A);
  static const Color backgroundAlt = Color(0xFF0A0A0A);
  static const Color onBackground = Color(0xFFE5E2E1);

  static const Color surface = Color(0xFF131313);
  static const Color surfaceContainerLow = Color(0xFF1C1B1B);
  static const Color surfaceContainer = Color(0xFF201F1F);
  static const Color surfaceContainerHigh = Color(0xFF2A2A2A);
  static const Color surfaceContainerHighest = Color(0xFF353534);
  static const Color surfaceVariant = Color(0xFF353534);

  static const Color onSurface = Color(0xFFE5E2E1);
  static const Color onSurfaceVariant = Color(0xFF8A8A9A);

  static const Color warmCard = Color(0xFF1C1915);
  static const Color toggleTrack = Color(0xFF1A1714);

  static const Color primaryLime = Color(0xFFCAFC42);
  static const Color primaryLimeBright = Color(0xFFCAFC42);
  static const Color onPrimaryLime = Color(0xFF0F0F0F);
  static const Color primaryFixed = Color(0xFFC3F400);

  static const Color secondaryCyan = Color(0xFF00E3FD);
  static const Color secondaryCyanDim = Color(0xFF00E5FF);
  static const Color onSecondaryCyan = Color(0xFF00363D);

  static const Color error = Color(0xFFFFB4AB);
  static const Color dropoffDot = Color(0xFFFFB4AB);

  /// Destructive actions and drop-off accents.
  static const Color dangerRed = Color(0xFFFF5050);
  static const Color successGreen = Color(0xFF4ADE80);

  /// Warnings and medium-confidence indicators (fallback routes, cautions).
  static const Color warningAmber = Color(0xFFFBBF24);

  /// Hairline border used on warm cards across the app.
  static const Color warmBorder = Color.fromRGBO(255, 220, 120, 0.07);

  static const Color outline = Color(0xFF8E9379);
  static const Color outlineVariant = Color(0xFF444933);

  // Home screen warm palette (Stitch home export)
  static const Color homeBackgroundTop = Color(0xFF1A1715);
  static const Color homeBackgroundBottom = Color(0xFF110F0E);
  static const Color homeCard = Color(0xFF231D19);
  static const Color homeCardBorder = Color(0xFF3B302A);
  static const Color homeTextPrimary = Color(0xFFFDF8F4);
  static const Color homeTextSecondary = Color(0xFFD3C7BE);
  static const Color homeNavBar = Color(0xFF1E1A17);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
}
