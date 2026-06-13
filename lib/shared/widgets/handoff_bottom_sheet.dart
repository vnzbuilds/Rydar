import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/constants/provider_brand_colors.dart';
import 'package:rydar/core/utils/formatters.dart';
import 'package:rydar/data/models/handoff_payload.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/services/provider_app_launcher.dart';
import 'package:rydar/shared/widgets/motion/rydar_sheet_motion.dart';
import 'package:rydar/shared/widgets/provider_logo.dart';
import 'package:rydar/state/ride_session.dart';

/// Inline animated overlay — avoids modal route ghost barriers on Android.
class HandoffBottomSheetOverlay extends StatefulWidget {
  const HandoffBottomSheetOverlay({
    super.key,
    required this.payload,
    required this.onDismissed,
    required this.onOpenProvider,
  });

  final HandoffPayload payload;
  final VoidCallback onDismissed;
  final Future<void> Function(HandoffPayload payload) onOpenProvider;

  @override
  State<HandoffBottomSheetOverlay> createState() =>
      _HandoffBottomSheetOverlayState();
}

class _HandoffBottomSheetOverlayState extends State<HandoffBottomSheetOverlay> {
  final _motionKey = GlobalKey<RydarAnimatedSheetOverlayState>();

  Future<void> _handleOpenProvider() async {
    await widget.onOpenProvider(widget.payload);
    if (!mounted) return;
    await _motionKey.currentState?.dismiss();
  }

  @override
  Widget build(BuildContext context) {
    return RydarAnimatedSheetOverlay(
      key: _motionKey,
      onDismissed: widget.onDismissed,
      sheet: HandoffBottomSheet(
        payload: widget.payload,
        onClose: () => _motionKey.currentState?.dismiss(),
        onOpenProvider: _handleOpenProvider,
      ),
    );
  }
}

/// Figma Make handoff sheet — compact bottom panel (no scroll on typical phones).
class HandoffBottomSheet extends ConsumerWidget {
  const HandoffBottomSheet({
    super.key,
    required this.payload,
    required this.onClose,
    required this.onOpenProvider,
  });

  final HandoffPayload payload;
  final VoidCallback onClose;
  final Future<void> Function() onOpenProvider;

  static Future<bool> launchProviderFromHandoff({
    required WidgetRef ref,
    required HandoffPayload payload,
    required String paymentMethod,
  }) async {
    ref
        .read(rideSessionProvider.notifier)
        .recordProviderOpen(payload: payload, paymentMethod: paymentMethod);
    return const ProviderAppLauncher().openProvider(payload.providerCode);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brandColor = ProviderBrandColors.forCode(payload.providerCode);
    final onBrandColor = ProviderBrandColors.onBrand(payload.providerCode);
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
            const RydarSheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  const Spacer(),
                  Material(
                    color: AppColors.warmCard,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onClose,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(Icons.close, size: 16),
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
                      'RYDAR estimate',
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
                          payload.pickup.displayLabel,
                          payload.pickup.isSpecificPickupPoint
                              ? 'Pickup point'
                              : payload.pickup.address,
                        ),
                        const SizedBox(height: 8),
                        _routeRow(
                          AppColors.dangerRed,
                          payload.dropoff.displayLabel,
                          payload.dropoff.isSpecificPickupPoint
                              ? 'Drop-off point'
                              : payload.dropoff.address,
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
                                      style: AppTextStyles.priceDisplay
                                          .copyWith(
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
                                        'Estimate',
                                        style: AppTextStyles
                                            .textTheme
                                            .labelSmall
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
                  _copyPickupHint(context),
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
                            color: AppColors.primaryLime.withValues(
                              alpha: 0.15,
                            ),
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
                            'Open ${payload.providerName} and paste or search this '
                            'exact pickup. Pin the map if the app asks for a gate '
                            'or entrance.',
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
                      onPressed: onOpenProvider,
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: Text(
                        'Open ${payload.providerName}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      style: ButtonStyle(
                        minimumSize: const WidgetStatePropertyAll(
                          Size.fromHeight(46),
                        ),
                        backgroundColor: WidgetStatePropertyAll(brandColor),
                        foregroundColor: WidgetStatePropertyAll(onBrandColor),
                        overlayColor: WidgetStatePropertyAll(
                          Colors.white.withValues(alpha: 0.08),
                        ),
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Provider apps use Google Maps — search the pickup text below.',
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
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: child,
    );
  }

  Widget _copyPickupHint(BuildContext context) {
    final pickupText = payload.pickup.handoffSearchLabel;
    final coords =
        '${payload.pickup.latitude.toStringAsFixed(5)}, ${payload.pickup.longitude.toStringAsFixed(5)}';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PICKUP FOR ${payload.providerName.toUpperCase()}',
            style: _sectionLabel,
          ),
          const SizedBox(height: 6),
          Text(
            pickupText,
            style: AppTextStyles.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 11,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            coords,
            style: AppTextStyles.textTheme.labelSmall?.copyWith(
              fontSize: 9,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: pickupText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pickup location copied'),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.copy, size: 14),
              label: const Text('Copy pickup for provider app'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryLime,
                side: BorderSide(
                  color: AppColors.primaryLime.withValues(alpha: 0.35),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
