import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/constants/figma_assets.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/shared/widgets/figma_network_image.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/state/ride_session.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(rideSessionProvider);
    final recentDestinations = session.mostUsedDestinations;
    final hasMostUsedDestinations = recentDestinations.isNotEmpty;

    return Stack(
      children: [
        Positioned(
          top: -80,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 360,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryLime.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 60,
          right: -60,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryLime.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.marginMobile,
                  4,
                  AppSpacing.marginMobile,
                  AppSpacing.lg,
                ),
                child: StaggeredEntrance(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLime,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.change_history_rounded,
                                size: 16,
                                color: AppColors.onPrimaryLime,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              'RYDAR',
                              style: AppTextStyles.textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.4,
                                  ),
                            ),
                          ],
                        ),
                        Material(
                          color: AppColors.warmCard,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () =>
                                Navigator.pushNamed(context, AppRoutes.profile),
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color.fromRGBO(
                                    255,
                                    220,
                                    120,
                                    0.07,
                                  ),
                                ),
                              ),
                              child: const Icon(Icons.person_outline, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Where to?',
                      style: AppTextStyles.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 32,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Compare motorcycle fares from Angkas, JoyRide, and Move It.',
                      style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _ModeCard(
                      title: 'Plan a MotoTaxi route',
                      badge: 'MVP',
                      subtitle:
                          'Set pickup and drop-off to compute RYDAR fare estimates.',
                      assetPath: FigmaAssets.motoIllustration,
                      networkUrl: FigmaAssets.motoIllustrationNetwork,
                      onTap: () {
                        ref
                            .read(rideSessionProvider.notifier)
                            .setMode(RideMode.motorcycle);
                        Navigator.pushNamed(context, AppRoutes.routeEntry);
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      hasMostUsedDestinations
                          ? 'MOST USED DESTINATIONS'
                          : 'NO RECENT DESTINATIONS YET',
                      style: AppTextStyles.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (!hasMostUsedDestinations)
                      Text(
                        'Set a drop-off location to build your frequently used places.',
                        style: AppTextStyles.textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    for (final destination in recentDestinations.take(2)) ...[
                      _RecentDest(
                        icon: _iconForDestination(destination),
                        label: destination.name,
                        address: destination.address,
                        onTap: () =>
                            _openDestination(context, ref, destination),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  IconData _iconForDestination(LocationPoint destination) {
    final label = destination.displayLabel.toLowerCase();
    if (label.contains('home') || label.contains('bgc')) {
      return Icons.home_outlined;
    }
    if (label.contains('office') || label.contains('ayala')) {
      return Icons.work_outline;
    }
    if (label.contains('airport') || label.contains('naia')) {
      return Icons.flight_takeoff;
    }
    if (label.contains('mall') || label.contains('greenbelt')) {
      return Icons.storefront_outlined;
    }
    return Icons.place_outlined;
  }

  void _openDestination(
    BuildContext context,
    WidgetRef ref,
    LocationPoint destination,
  ) {
    final notifier = ref.read(rideSessionProvider.notifier);
    notifier.setMode(RideMode.motorcycle);
    notifier.setDropoff(destination);
    Navigator.pushNamed(context, AppRoutes.routeEntry);
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.assetPath,
    required this.networkUrl,
    required this.onTap,
  });

  final String title;
  final String badge;
  final String subtitle;
  final String assetPath;
  final String networkUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warmCard,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color.fromRGBO(255, 220, 120, 0.07),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLime,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: AppColors.onPrimaryLime,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        style: AppTextStyles.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: AppTextStyles.textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: FigmaAssetImage(
                  assetPath: assetPath,
                  networkUrl: networkUrl,
                  width: 110,
                  height: 72,
                  opacity: 0.4,
                  fallbackIcon: Icons.two_wheeler,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentDest extends StatelessWidget {
  const _RecentDest({
    required this.icon,
    required this.label,
    required this.address,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String address;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warmCard,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color.fromRGBO(255, 220, 120, 0.07),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 16),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.textTheme.labelLarge),
                    Text(
                      address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 15,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
