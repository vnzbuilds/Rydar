import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';

/// Figma-aligned dialog + field styling for saved-place flows.
abstract final class SavedPlaceDialogTheme {
  static const dialogRadius = 26.0;
  static const fieldRadius = 14.0;
  static const fieldFill = Color(0xFF1A1714);
  static const fieldBorder = Color.fromRGBO(255, 220, 120, 0.1);
  static const dividerColor = Color.fromRGBO(255, 220, 120, 0.08);

  static ShapeBorder get dialogShape => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(dialogRadius),
      );

  static InputDecoration field({required String hint}) {
    final radius = BorderRadius.circular(fieldRadius);
    final enabled = OutlineInputBorder(
      borderRadius: radius,
      borderSide: const BorderSide(color: fieldBorder, width: 1),
    );
    final focused = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(
        color: AppColors.primaryLime.withValues(alpha: 0.4),
        width: 1,
      ),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.textTheme.bodySmall?.copyWith(
        color: AppColors.onSurfaceVariant,
      ),
      filled: true,
      fillColor: fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: enabled,
      focusedBorder: focused,
      border: enabled,
    );
  }

  static Widget sectionLabel(String text) {
    return Text(
      text,
      style: AppTextStyles.textTheme.labelSmall?.copyWith(
        letterSpacing: 1.15,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurfaceVariant,
      ),
    );
  }

  static Widget dialogHeader({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: AppTextStyles.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppTextStyles.textTheme.bodySmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        const Divider(height: 1, color: dividerColor),
        const SizedBox(height: 16),
      ],
    );
  }

  static Widget mapPinButton({required VoidCallback onTap}) {
    return Material(
      color: fieldFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        side: BorderSide(color: AppColors.primaryLime.withValues(alpha: 0.55)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(fieldRadius),
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(Icons.map_outlined, color: AppColors.primaryLime, size: 22),
        ),
      ),
    );
  }

  static ButtonStyle saveButtonStyle({required bool enabled}) {
    return FilledButton.styleFrom(
      backgroundColor: enabled ? AppColors.primaryLime : const Color(0xFF2A2826),
      disabledBackgroundColor: const Color(0xFF2A2826),
      foregroundColor: enabled ? AppColors.onPrimaryLime : const Color(0xFF6E6A64),
      disabledForegroundColor: const Color(0xFF6E6A64),
      minimumSize: const Size.fromHeight(50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(fieldRadius)),
    );
  }
}
