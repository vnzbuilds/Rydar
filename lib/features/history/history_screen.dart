import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/utils/formatters.dart';
import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/shared/widgets/auth_sign_in_prompt.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/shared/widgets/provider_logo.dart';
import 'package:rydar/shared/widgets/shell_page_header.dart';
import 'package:rydar/state/ride_session.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(rideSessionProvider).bookings;
    final dateFmt = DateFormat('MMM d, h:mm a');

    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: ShellPageHeader.scrollPadding(bottom: 24),
        child: StaggeredEntrance(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const ShellPageHeader(title: 'Ride Activity'),
            const SizedBox(height: AppSpacing.sm),
            AuthSignInPrompt.historyBanner(context, ref),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${bookings.length} last rides opened',
              style: AppTextStyles.textTheme.bodySmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'ALL RIDES',
              style: AppTextStyles.textTheme.labelSmall?.copyWith(
                letterSpacing: 1.3,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (bookings.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'No ride activity yet.\nOpen a provider app from Available Rides to see it here.',
                  style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              )
            else
              for (final booking in bookings) ...[
                _HistoryCard(
                  providerCode: booking.payload.providerCode,
                  providerName: booking.payload.providerName,
                  providerColor:
                      booking.payload.quote.brandColor ?? AppColors.primaryLime,
                  pickup: booking.payload.pickup.name,
                  dropoff: booking.payload.dropoff.name,
                  fare: Formatters.fare(booking.payload.quote.estimatedFare),
                  dateText: dateFmt.format(booking.confirmedAt),
                  modeLabel: booking.payload.mode.homeCardTitle,
                  paymentLabel: booking.paymentMethod,
                  onRebook: () => _rebook(context, ref, booking),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
          ],
        ),
      ),
    );
  }

  void _rebook(BuildContext context, WidgetRef ref, BookingRecord booking) {
    final notifier = ref.read(rideSessionProvider.notifier);
    notifier.setMode(booking.payload.mode);
    notifier.setSeatCount(booking.payload.seatCount);
    notifier.setPickup(booking.payload.pickup);
    notifier.setDropoff(booking.payload.dropoff);
    Navigator.pushNamed(context, AppRoutes.searching);
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.providerCode,
    required this.providerName,
    required this.providerColor,
    required this.pickup,
    required this.dropoff,
    required this.fare,
    required this.dateText,
    required this.modeLabel,
    required this.paymentLabel,
    required this.onRebook,
  });

  final String providerCode;
  final String providerName;
  final Color providerColor;
  final String pickup;
  final String dropoff;
  final String fare;
  final String dateText;
  final String modeLabel;
  final String paymentLabel;
  final VoidCallback onRebook;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProviderLogoBadge(
                providerCode: providerCode,
                badgeSize: 32,
                logoSize: 20,
                brandColor: providerColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      providerName,
                      style: AppTextStyles.textTheme.labelLarge,
                    ),
                    Text(
                      dateText,
                      style: AppTextStyles.textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fare,
                    style: AppTextStyles.priceDisplay.copyWith(fontSize: 16),
                  ),
                  Text(
                    'Last ride opened',
                    style: AppTextStyles.textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF4ADE80),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLime,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pickup,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on, size: 10, color: Color(0xFFFF5050)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  dropoff,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _metaChip(modeLabel),
              const SizedBox(width: 6),
              _metaChip('Pay: $paymentLabel'),
              const Spacer(),
              TextButton.icon(
                onPressed: onRebook,
                icon: const Icon(Icons.refresh, size: 12),
                label: const Text('Use route'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryLime,
                  backgroundColor: AppColors.primaryLime.withValues(alpha: 0.1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTextStyles.textTheme.labelSmall?.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}
