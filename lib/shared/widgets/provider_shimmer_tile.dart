import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Provider card metrics from Figma Make `ComparingLoader.tsx` (logo ~28px).
abstract final class ProviderTileMetrics {
  static const double iconWidth = 28;
  static const double iconHeight = 28;
  static const double iconLabelGap = 8; // gap-2
  static const double padH = 8; // px-2
  static const double padV = 14; // py-3.5
  static const double labelFontSize = 11; // text-[11px]
  static const double labelLineHeight = 1.25; // leading-tight
  static const double borderRadius = 16; // rounded-2xl
  static const double gridGap = 10; // gap-2.5
  static const double borderWidth = 1;

  /// Content + border (BoxDecoration border lays out inside the box).
  static double get tileHeight {
    const content =
        padV * 2 + iconHeight + iconLabelGap + labelFontSize * labelLineHeight;
    return content + borderWidth * 2 + 1;
  }
}

/// Horizontal tile: cell width × icon-reference height.
class ProviderShimmerTile extends StatelessWidget {
  const ProviderShimmerTile({
    super.key,
    required this.name,
    required this.color,
    required this.logoAsset,
    required this.shimmerT,
    required this.phase,
  });

  final String name;
  final Color color;
  final String logoAsset;
  final double shimmerT;
  final double phase;

  static const _borderGrey = Color(0xFF9A9AA4);
  static const _labelDim = Color(0xFF5C5C64);
  static const _labelBright = Color(0xFFC8C8D0);

  static const _fillDeep = Color(0xFF141210);
  static const _fillMid = Color(0xFF1E1B18);
  static const _fillLight = Color(0xFF2A2622);
  static const _fillHighlight = Color(0xFF35302A);

  static double _easePulse(double t, double phaseRad) {
    return (1 - math.cos((t * math.pi * 2) + phaseRad)) / 2;
  }

  @override
  Widget build(BuildContext context) {
    final breathe = _easePulse(shimmerT, phase);
    final borderWave = _easePulse(shimmerT, phase + 2.1);
    final fillWave = _easePulse(shimmerT, phase + 1.35);
    final fillWaveB = _easePulse(shimmerT, phase + 0.65);
    final iconWave = _easePulse(shimmerT, phase + 0.2);
    final labelWave = _easePulse(shimmerT, phase + 0.9);

    final scale = 0.975 + breathe * 0.05;
    final borderOpacity = 0.11 + borderWave * 0.24;

    final labelColor = Color.lerp(_labelDim, _labelBright, labelWave * 0.55)!;

    final topLeft = Color.lerp(_fillDeep, _fillLight, fillWave)!;
    final bottomRight = Color.lerp(_fillMid, _fillHighlight, fillWaveB)!;
    final centerWash = Color.lerp(_fillMid, _fillLight, breathe * 0.5)!;

    final borderColor = Color.lerp(_borderGrey, color, borderWave * 0.45)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileW = constraints.maxWidth;
        final tileH = ProviderTileMetrics.tileHeight;

        return Align(
          alignment: Alignment.center,
          child: Transform.scale(
            scale: scale,
            child: SizedBox(
              width: tileW,
              height: tileH,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(ProviderTileMetrics.borderRadius),
                  gradient: RadialGradient(
                    center: Alignment(
                      -0.4 + fillWave * 0.35,
                      -0.35 + fillWaveB * 0.3,
                    ),
                    radius: 1.1,
                    colors: [centerWash, topLeft, bottomRight],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                  border: Border.all(
                    color: borderColor.withValues(alpha: borderOpacity),
                    width: ProviderTileMetrics.borderWidth,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ProviderTileMetrics.padH,
                    vertical: ProviderTileMetrics.padV,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: 0.35 + iconWave * 0.65,
                        child: Image.asset(
                          logoAsset,
                          width: ProviderTileMetrics.iconWidth,
                          height: ProviderTileMetrics.iconHeight,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                      const SizedBox(height: ProviderTileMetrics.iconLabelGap),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: ProviderTileMetrics.labelFontSize,
                          fontWeight: FontWeight.w600,
                          height: ProviderTileMetrics.labelLineHeight,
                          color: labelColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
