import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';

enum AmbientBackgroundStyle {
  /// Onboarding / splash — corner flares + bottom lift.
  splash,

  /// Main app pages — upper-left and lower-right light wash.
  screen,

  /// Bottom sheets.
  sheet,
}

/// Dark base with smooth RYDAR-green corner light (no grain, no hard circles).
class RydarAmbientBackground extends StatelessWidget {
  const RydarAmbientBackground({
    super.key,
    this.style = AmbientBackgroundStyle.screen,
    this.child,
  });

  final AmbientBackgroundStyle style;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        ..._flaresFor(style),
        if (child != null) child!,
      ],
    );
  }

  /// Full-bleed radial wash from a corner — fades smoothly across the screen.
  static Widget _cornerWash({
    required Alignment center,
    required double radius,
    required List<Color> colors,
    List<double>? stops,
  }) {
    return Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: center,
              radius: radius,
              colors: colors,
              stops: stops,
            ),
          ),
        ),
      ),
    );
  }

  static List<Color> _greenWash({double peak = 0.18, double mid = 0.07}) {
    return [
      AppColors.primaryLime.withValues(alpha: peak),
      AppColors.primaryLime.withValues(alpha: mid),
      AppColors.primaryLime.withValues(alpha: mid * 0.35),
      Colors.transparent,
    ];
  }

  static List<Widget> _flaresFor(AmbientBackgroundStyle style) {
    return switch (style) {
      AmbientBackgroundStyle.splash => [
        _cornerWash(
          center: const Alignment(-0.92, -0.88),
          radius: 1.35,
          colors: _greenWash(peak: 0.24, mid: 0.10),
          stops: const [0, 0.22, 0.48, 1],
        ),
        _cornerWash(
          center: const Alignment(1.05, 1.08),
          radius: 1.25,
          colors: _greenWash(peak: 0.14, mid: 0.05),
          stops: const [0, 0.20, 0.45, 1],
        ),
        _cornerWash(
          center: Alignment.bottomCenter,
          radius: 1.1,
          colors: [
            AppColors.primaryLime.withValues(alpha: 0.12),
            AppColors.primaryLime.withValues(alpha: 0.04),
            Colors.transparent,
          ],
          stops: const [0, 0.35, 1],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 340,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  AppColors.background.withValues(alpha: 0.72),
                  AppColors.background,
                ],
                stops: const [0, 0.42, 1],
              ),
            ),
          ),
        ),
      ],
      AmbientBackgroundStyle.screen => [
        _cornerWash(
          center: const Alignment(-0.95, -0.92),
          radius: 1.45,
          colors: _greenWash(peak: 0.20, mid: 0.08),
          stops: const [0, 0.18, 0.42, 1],
        ),
        _cornerWash(
          center: const Alignment(1.08, 1.05),
          radius: 1.35,
          colors: _greenWash(peak: 0.15, mid: 0.06),
          stops: const [0, 0.20, 0.46, 1],
        ),
      ],
      AmbientBackgroundStyle.sheet => [
        _cornerWash(
          center: const Alignment(-0.9, -0.85),
          radius: 1.2,
          colors: _greenWash(peak: 0.14, mid: 0.05),
          stops: const [0, 0.22, 0.50, 1],
        ),
        _cornerWash(
          center: const Alignment(1.0, 1.0),
          radius: 1.15,
          colors: _greenWash(peak: 0.10, mid: 0.04),
          stops: const [0, 0.24, 0.52, 1],
        ),
      ],
    };
  }
}

/// Wraps screen content with the ambient background stack.
class RydarScreenShell extends StatelessWidget {
  const RydarScreenShell({
    super.key,
    required this.child,
    this.style = AmbientBackgroundStyle.screen,
  });

  final Widget child;
  final AmbientBackgroundStyle style;

  @override
  Widget build(BuildContext context) {
    return RydarAmbientBackground(style: style, child: child);
  }
}
