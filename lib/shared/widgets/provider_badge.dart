import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/models/quote_label.dart';

class ProviderBadge extends StatelessWidget {
  const ProviderBadge({super.key, required this.label});

  final QuoteLabel label;

  @override
  Widget build(BuildContext context) {
    if (label == QuoteLabel.none) return const SizedBox.shrink();

    final (bg, fg) = switch (label) {
      QuoteLabel.cheapest => (
          AppColors.secondaryCyan.withValues(alpha: 0.2),
          AppColors.secondaryCyan,
        ),
      QuoteLabel.fastest => (
          AppColors.primaryLime.withValues(alpha: 0.2),
          AppColors.primaryLimeBright,
        ),
      QuoteLabel.bestValue => (
          AppColors.primaryLime,
          AppColors.onPrimaryLime,
        ),
      QuoteLabel.none => (Colors.transparent, Colors.transparent),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        label.displayName.toUpperCase(),
        style: AppTextStyles.textTheme.labelMedium?.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 10,
          letterSpacing: 0.06,
        ),
      ),
    );
  }
}
