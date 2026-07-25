import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_icons.dart';

class ProviderLogo extends StatelessWidget {
  const ProviderLogo({
    super.key,
    required this.providerCode,
    this.size = 28,
    this.fit = BoxFit.contain,
    this.opacity,
    this.fallbackIcon = Icons.two_wheeler,
    this.fallbackColor,
  });

  final String providerCode;
  final double size;
  final BoxFit fit;
  final double? opacity;
  final IconData fallbackIcon;
  final Color? fallbackColor;

  @override
  Widget build(BuildContext context) {
    final asset = AppIcons.providerLogo(providerCode);
    if (asset == null) {
      return Icon(
        fallbackIcon,
        size: size * 0.78,
        color: fallbackColor ?? Theme.of(context).colorScheme.onSurface,
      );
    }

    final image = Image.asset(
      asset,
      width: size,
      height: size,
      fit: fit,
      filterQuality: FilterQuality.medium,
    );

    if (opacity == null) return image;
    return Opacity(opacity: opacity!, child: image);
  }
}

/// Provider app icon as a near full-bleed rounded tile inside a thin
/// brand-tinted frame, like a phone home screen.
class ProviderLogoBadge extends StatelessWidget {
  const ProviderLogoBadge({
    super.key,
    required this.providerCode,
    this.badgeSize = 44,
    this.brandColor,
  });

  final String providerCode;
  final double badgeSize;
  final Color? brandColor;

  @override
  Widget build(BuildContext context) {
    final color = brandColor ?? Theme.of(context).colorScheme.primary;

    return Container(
      width: badgeSize,
      height: badgeSize,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(badgeSize * 0.3),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: ProviderLogo(providerCode: providerCode, size: badgeSize - 8),
    );
  }
}
