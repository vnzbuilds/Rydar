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

/// Provider logo inside the warm card badge used on quote/history tiles.
class ProviderLogoBadge extends StatelessWidget {
  const ProviderLogoBadge({
    super.key,
    required this.providerCode,
    this.badgeSize = 40,
    this.logoSize = 26,
    this.brandColor,
  });

  final String providerCode;
  final double badgeSize;
  final double logoSize;
  final Color? brandColor;

  @override
  Widget build(BuildContext context) {
    final color = brandColor ?? Theme.of(context).colorScheme.primary;

    return Container(
      width: badgeSize,
      height: badgeSize,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Center(
        child: ProviderLogo(providerCode: providerCode, size: logoSize),
      ),
    );
  }
}
