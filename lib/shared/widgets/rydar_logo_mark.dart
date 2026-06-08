import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_icons.dart';

/// RYDAR app mark from assets/icons/rydar.png.
class RydarLogoMark extends StatelessWidget {
  const RydarLogoMark({
    super.key,
    this.size = 28,
    this.borderRadius = 10,
    this.showBackground = true,
  });

  final double size;
  final double borderRadius;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        AppIcons.rydar,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );

    if (!showBackground) return image;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryLime,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: image,
    );
  }
}
