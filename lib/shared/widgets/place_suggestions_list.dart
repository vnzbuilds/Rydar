import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/models/location_point.dart';

class PlaceSuggestionsList extends StatelessWidget {
  const PlaceSuggestionsList({
    super.key,
    required this.suggestions,
    required this.onSelect,
    this.loading = false,
    this.showNoResults = false,
  });

  final List<LocationPoint> suggestions;
  final ValueChanged<LocationPoint> onSelect;
  final bool loading;
  final bool showNoResults;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryLime),
          ),
        ),
      );
    }
    if (suggestions.isEmpty) {
      if (!showNoResults) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 14,
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.8),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'No places found. Try another name or set a pin on the map.',
                style: AppTextStyles.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < suggestions.length; i++) ...[
          if (i > 0)
            const Divider(height: 1, color: AppColors.warmBorder),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTapDown: (_) => onSelect(suggestions[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.place_outlined, size: 14, color: AppColors.onSurfaceVariant.withValues(alpha: 0.8)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            suggestions[i].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (suggestions[i].isSpecificPickupPoint &&
                              suggestions[i].venueName != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              suggestions[i].venueName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.textTheme.labelSmall?.copyWith(
                                color: AppColors.primaryLime.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (suggestions[i].address.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              suggestions[i].address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.textTheme.labelSmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (suggestions[i].pickupKindLabel.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          suggestions[i].pickupKindLabel,
                          style: AppTextStyles.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
