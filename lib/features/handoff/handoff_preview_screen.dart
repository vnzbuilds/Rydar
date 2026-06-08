import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/constants/provider_brand_colors.dart';
import 'package:rydar/core/utils/formatters.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/services/provider_app_launcher.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/shared/widgets/provider_logo.dart';
import 'package:rydar/shared/widgets/rydar_top_bar.dart';
import 'package:rydar/state/ride_session.dart';

class HandoffPreviewScreen extends ConsumerWidget {
  const HandoffPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final handoff = ref.watch(rideSessionProvider).handoff;
    if (handoff == null) {
      return const Scaffold(body: Center(child: Text('No handoff data')));
    }

    final rideLabel = handoff.mode == RideMode.motorcycle
        ? 'Solo Ride'
        : '${handoff.seatCount} seats';
    final brandColor = ProviderBrandColors.forCode(handoff.providerCode);
    final onBrandColor = ProviderBrandColors.onBrand(handoff.providerCode);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const RydarTopBar(title: 'RYDAR'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        child: StaggeredEntrance(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: brandColor.withValues(alpha: 0.08),
                border: Border.all(color: AppColors.primaryLime, width: 1.6),
                boxShadow: [
                  BoxShadow(
                    color: brandColor.withValues(alpha: 0.18),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: ProviderLogo(
                providerCode: handoff.providerCode,
                size: 48,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              handoff.providerName,
              style: AppTextStyles.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.verified,
                  size: 14,
                  color: AppColors.primaryLime,
                ),
                const SizedBox(width: 4),
                Text(
                  'Premium Partner',
                  style: AppTextStyles.textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryLime,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Route Summary',
                    style: AppTextStyles.textTheme.labelLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _routeLine(
                    AppColors.secondaryCyan,
                    handoff.pickup.name,
                    'Current Location',
                  ),
                  const SizedBox(height: 20),
                  _routeLine(
                    AppColors.primaryLime,
                    handoff.dropoff.name,
                    'Destination',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProviderLogo(
                          providerCode: handoff.providerCode,
                          size: 24,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          handoff.quote.rideType,
                          style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          rideLabel,
                          style: AppTextStyles.textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'ESTIMATED FARE',
                          style: AppTextStyles.sectionLabel,
                        ),
                        Text(
                          Formatters.fare(handoff.quote.estimatedFare),
                          style: AppTextStyles.priceDisplay.copyWith(
                            color: AppColors.primaryLime,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLime.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Fixed Price',
                            style: AppTextStyles.textTheme.labelMedium
                                ?.copyWith(color: AppColors.primaryLime),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warmCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color.fromRGBO(255, 220, 120, 0.07),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.secondaryCyan,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You are about to leave RYDAR and continue in ${handoff.providerName}. Please set your pickup and drop-off again in the provider app.',
                      style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: FilledButton(
            onPressed: () async {
              final opened = await const ProviderAppLauncher().openProvider(
                handoff.providerCode,
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    opened
                        ? 'Opening ${handoff.providerName}…'
                        : 'Could not open ${handoff.providerName}.',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: brandColor,
              foregroundColor: onBrandColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Continue to Provider App  ->',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _routeLine(Color dot, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 12,
          height: 12,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(subtitle, style: AppTextStyles.textTheme.labelMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.07)),
      ),
      child: child,
    );
  }
}
