import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/utils/formatters.dart';
import 'package:rydar/data/models/booking_record.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/data/models/payment_method.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/services/provider_app_launcher.dart';
import 'package:rydar/shared/widgets/provider_logo.dart';
import 'package:rydar/state/ride_session.dart';

/// Figma Make handoff sheet — compact bottom panel (no scroll on typical phones).
class HandoffBottomSheet extends ConsumerWidget {
  const HandoffBottomSheet({super.key, required this.payload});

  final HandoffPayload payload;

  static Future<void> show(BuildContext context, HandoffPayload payload) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (_) => HandoffBottomSheet(payload: payload),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brandColor = payload.quote.brandColor ?? AppColors.primaryLime;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF121410),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(
              color: AppColors.primaryLime.withValues(alpha: 0.14),
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  const Spacer(),
                  Material(
                    color: AppColors.warmCard,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 26,
                        height: 26,
                        child: Icon(Icons.close, size: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: ProviderLogo(
                      providerCode: payload.providerCode,
                      size: 52,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    payload.providerName,
                    style: AppTextStyles.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLime.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '✦ Premium Partner',
                      style: AppTextStyles.textTheme.labelSmall?.copyWith(
                        color: AppColors.primaryLime,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ROUTE SUMMARY', style: _sectionLabel),
                        const SizedBox(height: 8),
                        _routeRow(
                          AppColors.secondaryCyan,
                          payload.pickup.name,
                          'Current Location',
                        ),
                        const SizedBox(height: 8),
                        _routeRow(
                          const Color(0xFFFF6666),
                          payload.dropoff.name,
                          'Destination',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ProviderLogo(
                                  providerCode: payload.providerCode,
                                  size: 20,
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      payload.quote.rideType,
                                      style: AppTextStyles.textTheme.labelMedium
                                          ?.copyWith(fontSize: 12),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      payload.mode == RideMode.motorcycle
                                          ? 'Solo Ride'
                                          : 'Shared',
                                      style: AppTextStyles.textTheme.labelSmall
                                          ?.copyWith(fontSize: 10),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('ESTIMATED FARE', style: _sectionLabel),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      Formatters.fare(
                                        payload.quote.estimatedFare,
                                      ),
                                      style: AppTextStyles.priceDisplay.copyWith(
                                        color: AppColors.primaryLime,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryLime.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'Fixed Price',
                                        style: AppTextStyles.textTheme.labelSmall
                                            ?.copyWith(
                                          color: AppColors.primaryLime,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLime.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              'i',
                              style: TextStyle(
                                fontSize: 8,
                                color: AppColors.primaryLime,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'You are about to leave RYDAR and continue in ${payload.providerName}. Please set your pickup and drop-off again in the provider app.',
                            style: AppTextStyles.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              height: 1.35,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 10, 18, 10 + bottom),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        Navigator.pop(context);
                        final session = ref.read(rideSessionProvider);
                        ref.read(rideSessionProvider.notifier).addBooking(
                              BookingRecord(
                                id:
                                    'RYD-${DateTime.now().millisecondsSinceEpoch}',
                                confirmedAt: DateTime.now(),
                                payload: payload,
                                paymentMethod:
                                    session.paymentMethod.displayName,
                              ),
                            );
                        await const ProviderAppLauncher().openProvider(
                          payload.providerCode,
                        );
                      },
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: Text(
                        'Open ${payload.providerName}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        backgroundColor: brandColor,
                        foregroundColor: AppColors.onPrimaryLime,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Continue in ${payload.providerName}. Route prefill is not available in MVP.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.textTheme.labelSmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static final _sectionLabel = AppTextStyles.textTheme.labelSmall?.copyWith(
    letterSpacing: 1.0,
    fontSize: 9,
    color: AppColors.onSurfaceVariant,
    fontWeight: FontWeight.w600,
  );

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.07)),
      ),
      child: child,
    );
  }

  Widget _routeRow(Color dot, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.only(top: 3),
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: AppTextStyles.textTheme.labelSmall?.copyWith(
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
