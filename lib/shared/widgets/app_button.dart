import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';

enum AppButtonVariant { primary, secondary, disabled, cancel }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && variant != AppButtonVariant.disabled;

    Color bg;
    Color fg;
    BorderSide? border;

    switch (variant) {
      case AppButtonVariant.primary:
        bg = enabled ? AppColors.primaryLime : AppColors.surfaceVariant;
        fg = enabled ? AppColors.onPrimaryLime : AppColors.onSurfaceVariant;
        break;
      case AppButtonVariant.secondary:
        bg = AppColors.surfaceContainerHigh;
        fg = AppColors.onSurface;
        border = const BorderSide(color: AppColors.outlineVariant);
        break;
      case AppButtonVariant.disabled:
        bg = AppColors.surfaceVariant;
        fg = AppColors.onSurfaceVariant;
        break;
      case AppButtonVariant.cancel:
        bg = AppColors.surfaceContainerHigh;
        fg = AppColors.onSurface;
        border = const BorderSide(color: AppColors.outlineVariant);
        break;
    }

    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: AppSpacing.sm),
        ],
        Text(
          label,
          style: AppTextStyles.textTheme.labelLarge?.copyWith(
            color: fg,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );

    final button = Material(
      color: bg,
      borderRadius: BorderRadius.circular(
        variant == AppButtonVariant.cancel
            ? AppSpacing.radiusFull
            : AppSpacing.radiusXl,
      ),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(
          variant == AppButtonVariant.cancel
              ? AppSpacing.radiusFull
              : AppSpacing.radiusXl,
        ),
        child: Container(
          width: fullWidth ? double.infinity : null,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              variant == AppButtonVariant.cancel
                  ? AppSpacing.radiusFull
                  : AppSpacing.radiusXl,
            ),
            border: border != null ? Border.fromBorderSide(border) : null,
            boxShadow: enabled && variant == AppButtonVariant.primary
                ? [
                    BoxShadow(
                      color: AppColors.primaryLime.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: child,
        ),
      ),
    );

    return button;
  }
}
