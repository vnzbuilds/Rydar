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
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/state/ride_session.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(rideSessionProvider).bookings;
    final savedRoutes = bookings.take(3).toList();
    final dateFmt = DateFormat('MMM d, h:mm a');

    return Stack(
      children: [
        Positioned(
          top: -50,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 300,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryLime.withValues(alpha: 0.07),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 80,
          right: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryLime.withValues(alpha: 0.04),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: StaggeredEntrance(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              if (onBack != null) ...[
                TextButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Back'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onSurfaceVariant,
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                'Ride History',
                style: AppTextStyles.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${bookings.length} past rides',
                style: AppTextStyles.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              if (savedRoutes.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    const Icon(
                      Icons.bookmark_rounded,
                      size: 12,
                      color: AppColors.primaryLime,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'SAVED ROUTES',
                      style: AppTextStyles.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryLime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final booking in savedRoutes) ...[
                  _SavedRouteCard(
                    pickup: booking.payload.pickup.name,
                    dropoff: booking.payload.dropoff.name,
                    onTap: () => _rebook(context, ref, booking),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
              const SizedBox(height: AppSpacing.md),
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
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'No rides yet.\nCompare and book to see history here.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                )
              else
                for (final booking in bookings) ...[
                  _HistoryCard(
                    providerName: booking.payload.providerName,
                    providerColor:
                        booking.payload.quote.brandColor ??
                        AppColors.primaryLime,
                    pickup: booking.payload.pickup.name,
                    dropoff: booking.payload.dropoff.name,
                    fare: Formatters.fare(booking.payload.quote.estimatedFare),
                    dateText: dateFmt.format(booking.confirmedAt),
                    modeLabel: booking.payload.mode.homeCardTitle,
                    onRebook: () => _rebook(context, ref, booking),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
            ],
          ),
        ),
      ],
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

class _SavedRouteCard extends StatelessWidget {
  const _SavedRouteCard({
    required this.pickup,
    required this.dropoff,
    required this.onTap,
  });

  final String pickup;
  final String dropoff;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryLime.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primaryLime.withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                        const Icon(
                          Icons.location_on,
                          size: 10,
                          color: Color(0xFFFF5050),
                        ),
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
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warmCard,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Rebook',
                  style: AppTextStyles.textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.providerName,
    required this.providerColor,
    required this.pickup,
    required this.dropoff,
    required this.fare,
    required this.dateText,
    required this.modeLabel,
    required this.onRebook,
  });

  final String providerName;
  final Color providerColor;
  final String pickup;
  final String dropoff;
  final String fare;
  final String dateText;
  final String modeLabel;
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
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: providerColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: providerColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: providerColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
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
                    'Completed',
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  modeLabel,
                  style: AppTextStyles.textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onRebook,
                icon: const Icon(Icons.refresh, size: 12),
                label: const Text('Rebook'),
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
}
