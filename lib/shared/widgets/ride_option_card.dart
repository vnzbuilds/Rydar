import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/models/provider_quote.dart';
import 'package:rydar/data/models/quote_label.dart';
import 'package:rydar/shared/widgets/provider_badge.dart';
import 'package:rydar/shared/widgets/provider_logo.dart';

class RideOptionCard extends StatelessWidget {
  const RideOptionCard({
    super.key,
    required this.quote,
    required this.selected,
    required this.onTap,
  });

  final ProviderQuote quote;
  final bool selected;
  final VoidCallback onTap;

  static final _currency = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '₱',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context) {
    final brandColor = quote.brandColor ?? AppColors.onSurface;

    return Material(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(
              color: selected
                  ? AppColors.primaryLime
                  : AppColors.outlineVariant.withValues(alpha: 0.35),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 360;
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProviderLogoBadge(
                        providerCode: quote.providerCode,
                        badgeSize: 44,
                        logoSize: 28,
                        brandColor: brandColor,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              quote.providerName,
                              style: AppTextStyles.textTheme.labelLarge
                                  ?.copyWith(fontSize: compact ? 14 : 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${quote.rideType} • ${quote.durationMinutes} min trip',
                              style: AppTextStyles.textTheme.labelMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (quote.label != QuoteLabel.none)
                        Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.sm),
                          child: ProviderBadge(label: quote.label),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      const Icon(
                        Icons.account_circle_outlined,
                        size: 18,
                        color: AppColors.onSurfaceVariant,
                      ),
                      const Spacer(),
                      Text(
                        _currency.format(quote.estimatedFare.round()),
                        style: AppTextStyles.priceDisplay.copyWith(
                          fontSize: compact ? 32 / 1.8 : 32 / 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
