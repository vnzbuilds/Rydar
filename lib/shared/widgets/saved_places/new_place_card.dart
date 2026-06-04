import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/shared/widgets/saved_places/saved_place_dialog_theme.dart';

/// Highlighted “New Place” row (Add Saved dialog + Profile tab).
class NewPlaceCard extends StatelessWidget {
  const NewPlaceCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SavedPlaceDialogTheme.fieldRadius),
        child: Ink(
          decoration: BoxDecoration(
            color: SavedPlaceDialogTheme.fieldFill,
            borderRadius: BorderRadius.circular(SavedPlaceDialogTheme.fieldRadius),
            border: Border.all(
              color: AppColors.primaryLime.withValues(alpha: 0.45),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLime.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add,
                    size: 20,
                    color: AppColors.primaryLime,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('New Place', style: AppTextStyles.textTheme.labelLarge),
                      Text(
                        'Save a custom location',
                        style: AppTextStyles.textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
