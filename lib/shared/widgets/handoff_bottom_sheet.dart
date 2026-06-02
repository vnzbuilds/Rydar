import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/utils/formatters.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/data/models/ride_mode.dart';

/// Figma Make handoff sheet — toast-style bottom panel.
class HandoffBottomSheet extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final brandColor = payload.quote.brandColor ?? AppColors.primaryLime;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF161310),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: Color.fromRGBO(255, 220, 120, 0.1))),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLime,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.change_history_rounded, size: 14, color: AppColors.onPrimaryLime),
                    ),
                    const SizedBox(width: 8),
                    Text('RYDAR', style: AppTextStyles.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900)),
                    const Spacer(),
                    Material(
                      color: AppColors.warmCard,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(width: 28, height: 28, child: Icon(Icons.close, size: 14)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: brandColor.withValues(alpha: 0.13),
                            border: Border.all(color: brandColor.withValues(alpha: 0.33), width: 2),
                            boxShadow: [BoxShadow(color: brandColor.withValues(alpha: 0.16), blurRadius: 24)],
                          ),
                          child: Center(
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(color: brandColor, shape: BoxShape.circle),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          payload.providerName,
                          style: AppTextStyles.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLime.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '✦ Premium Partner',
                            style: AppTextStyles.textTheme.labelSmall?.copyWith(color: AppColors.primaryLime),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ROUTE SUMMARY', style: _sectionLabel),
                          const SizedBox(height: 12),
                          _routeRow(AppColors.secondaryCyan, payload.pickup.name, 'Current Location'),
                          const SizedBox(height: 12),
                          _routeRow(const Color(0xFFFF6666), payload.dropoff.name, 'Destination'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  payload.mode == RideMode.motorcycle
                                      ? Icons.two_wheeler
                                      : Icons.directions_car,
                                  size: 20,
                                ),
                                const SizedBox(height: 8),
                                Text(payload.quote.rideType, style: AppTextStyles.textTheme.labelLarge),
                                Text(
                                  payload.mode == RideMode.motorcycle ? 'Solo Ride' : 'Shared',
                                  style: AppTextStyles.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ESTIMATED FARE', style: _sectionLabel),
                                Text(
                                  Formatters.fare(payload.quote.estimatedFare),
                                  style: AppTextStyles.priceDisplay.copyWith(
                                    color: AppColors.primaryLime,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLime.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Fixed Price',
                                    style: AppTextStyles.textTheme.labelSmall?.copyWith(
                                      color: AppColors.primaryLime,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _card(
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, size: 14, color: AppColors.onSurfaceVariant),
                          const SizedBox(width: 8),
                          const Text('Estimated arrival'),
                          const Spacer(),
                          Text(
                            '${payload.quote.etaMinutes} min',
                            style: AppTextStyles.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLime.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text('i', style: TextStyle(fontSize: 9, color: AppColors.primaryLime)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'You are about to be redirected to ${payload.providerName} to complete your booking. Your route details have already been synced securely.',
                              style: AppTextStyles.textTheme.bodySmall?.copyWith(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 12 + bottom),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, AppRoutes.handoff);
                        },
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: const Text('Book using the App'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: brandColor,
                          foregroundColor: AppColors.onPrimaryLime,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Opens ${payload.providerName} — your route is pre-filled',
                      style: AppTextStyles.textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static final _sectionLabel = AppTextStyles.textTheme.labelSmall?.copyWith(
    letterSpacing: 1.2,
    color: AppColors.onSurfaceVariant,
    fontWeight: FontWeight.w600,
  );

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(16),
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
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              Text(subtitle, style: AppTextStyles.textTheme.labelSmall),
            ],
          ),
        ),
      ],
    );
  }
}
