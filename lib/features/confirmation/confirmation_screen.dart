import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/utils/formatters.dart';
import 'package:rydar/shared/widgets/app_button.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/state/ride_session.dart';

class ConfirmationScreen extends ConsumerWidget {
  const ConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(rideSessionProvider).bookings;
    final booking = bookings.isNotEmpty ? bookings.first : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.marginMobile),
          child: Column(
            children: [
              const Spacer(),
              StaggeredEntrance(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryLime.withValues(alpha: 0.15),
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      size: 56,
                      color: AppColors.primaryLimeBright,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Booking confirmed',
                    style: AppTextStyles.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (booking != null) ...[
                    Text(
                      'via ${booking.payload.providerName}',
                      style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      Formatters.fare(booking.payload.quote.estimatedFare),
                      style: AppTextStyles.priceDisplay.copyWith(fontSize: 28),
                    ),
                    Text(
                      'Ref: ${booking.id}',
                      style: AppTextStyles.textTheme.labelMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${booking.payload.pickup.name} → ${booking.payload.dropoff.name}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
              const Spacer(),
              StaggeredEntrance(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppButton(
                    label: 'Back to Home',
                    onPressed: () {
                      ref.read(rideSessionProvider.notifier).resetFlow();
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.home,
                        (_) => false,
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: 'View History',
                    variant: AppButtonVariant.secondary,
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.history);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
