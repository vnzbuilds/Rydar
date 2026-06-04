import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/utils/formatters.dart';
import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/shared/widgets/app_button.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/state/ride_session.dart';

/// Simulated external provider app — receives handoff payload from RYDAR.
class ProviderBookingScreen extends ConsumerStatefulWidget {
  const ProviderBookingScreen({super.key, this.payload});

  final HandoffPayload? payload;

  @override
  ConsumerState<ProviderBookingScreen> createState() =>
      _ProviderBookingScreenState();
}

class _ProviderBookingScreenState extends ConsumerState<ProviderBookingScreen> {
  String _payment = 'GCash';
  static const _payments = ['GCash', 'Maya', 'Cash'];

  @override
  Widget build(BuildContext context) {
    final handoff = widget.payload ?? ref.watch(rideSessionProvider).handoff;
    if (handoff == null) {
      return const Scaffold(body: Center(child: Text('Missing booking data')));
    }

    final brand = handoff.quote.brandColor ?? AppColors.primaryLime;
    final vehicleIcon = handoff.mode == RideMode.motorcycle
        ? Icons.two_wheeler
        : Icons.directions_car;

    return Theme(
      data: Theme.of(context).copyWith(
        scaffoldBackgroundColor: _scaffoldFor(handoff.providerCode),
        primaryColor: brand,
      ),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: brand,
          foregroundColor: Colors.white,
          title: Text(handoff.providerName),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.popUntil(
              context,
              ModalRoute.withName(AppRoutes.comparison),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.marginMobile),
          child: StaggeredEntrance(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your ride is ready',
                style: AppTextStyles.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Details synced from RYDAR',
                style: AppTextStyles.textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              _readonlyField('Pickup', handoff.pickup.name, Icons.trip_origin),
              const SizedBox(height: AppSpacing.md),
              _readonlyField(
                'Drop-off',
                handoff.dropoff.name,
                Icons.location_on,
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: Row(
                  children: [
                    Icon(vehicleIcon, color: brand),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            handoff.quote.rideType,
                            style: AppTextStyles.textTheme.labelLarge,
                          ),
                          Text(
                            handoff.mode == RideMode.car
                                ? '${handoff.seatCount} seats • ${Formatters.eta(handoff.quote.etaMinutes)}'
                                : 'Solo • ${Formatters.eta(handoff.quote.etaMinutes)}',
                            style: AppTextStyles.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Formatters.fare(handoff.quote.estimatedFare),
                      style: AppTextStyles.priceDisplay,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Payment method', style: AppTextStyles.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: _payments.map((p) {
                  final selected = _payment == p;
                  return ChoiceChip(
                    label: Text(p),
                    selected: selected,
                    onSelected: (_) => setState(() => _payment = p),
                    selectedColor: brand.withValues(alpha: 0.3),
                    labelStyle: TextStyle(
                      color: selected
                          ? Colors.white
                          : AppColors.onSurfaceVariant,
                    ),
                    backgroundColor: AppColors.surfaceContainerHigh,
                  );
                }).toList(),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.marginMobile),
            child: AppButton(
              label: 'Book Now',
              onPressed: () {
                final record = BookingRecord(
                  id: 'RYD-${DateTime.now().millisecondsSinceEpoch}',
                  confirmedAt: DateTime.now(),
                  payload: handoff,
                  paymentMethod: _payment,
                );
                ref.read(rideSessionProvider.notifier).addBooking(record);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.confirmation,
                  (route) => route.settings.name == AppRoutes.home,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Color _scaffoldFor(String code) => switch (code) {
    'sangka' => const Color(0xFF0D1F12),
    'happyride' => const Color(0xFF1A1208),
    'movethem' => const Color(0xFF0A1220),
    'snatch' => const Color(0xFF0A1A10),
    'drivein' => const Color(0xFF1A0A0A),
    'blye_gsm' => const Color(0xFF12101A),
    _ => AppColors.background,
  };

  Widget _readonlyField(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.onSurfaceVariant, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.textTheme.labelMedium),
                Text(value, style: AppTextStyles.textTheme.bodyMedium),
              ],
            ),
          ),
          const Icon(Icons.lock_outline, size: 16, color: AppColors.outline),
        ],
      ),
    );
  }
}
