import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/constants/figma_assets.dart';
import 'package:rydar/shared/widgets/figma_network_image.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/state/profile_state.dart';
import 'package:rydar/state/ride_session.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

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
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.marginMobile,
                  AppSpacing.md,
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
                      'Select your ride mode to get started.',
                      style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _ModeCard(
                      title: 'MotoTaxi',
                      badge: 'FASTEST',
                      badgeFilled: true,
                      subtitle: 'Fast & Agile • Solo ride,\nbeat the traffic.',
                      assetPath: FigmaAssets.motoIllustration,
                      networkUrl: FigmaAssets.motoIllustrationNetwork,
                      onTap: () {
                        ref
                            .read(rideSessionProvider.notifier)
                            .setMode(RideMode.motorcycle);
                        Navigator.pushNamed(context, AppRoutes.routeEntry);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ModeCard(
                      title: 'Car',
                      badge: 'COMFORT',
                      badgeFilled: false,
                      subtitle:
                          'Comfort & Space • Up to\n6 seats, climate controlled.',
                      assetPath: FigmaAssets.carIllustration,
                      networkUrl: FigmaAssets.carIllustrationNetwork,
                      onTap: () {
                        ref
                            .read(rideSessionProvider.notifier)
                            .setMode(RideMode.car);
                        Navigator.pushNamed(context, AppRoutes.seatSelection);
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'RECENT DESTINATIONS',
                      style: AppTextStyles.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _RecentDest(
                      icon: Icons.work_outline,
                      label: 'Office',
                      address: profile.workLocation.address,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _RecentDest(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      address: profile.homeLocation.address,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.badge,
    required this.badgeFilled,
    required this.subtitle,
    required this.assetPath,
    required this.networkUrl,
    required this.onTap,
  });

  final String title;
  final String badge;
  final bool badgeFilled;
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
                          color: badgeFilled
                              ? AppColors.primaryLime
                              : Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: badgeFilled
                                ? AppColors.onPrimaryLime
                                : const Color(0xFFA0998A),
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
                  height: title == 'MotoTaxi' ? 72 : 68,
                  opacity: title == 'MotoTaxi' ? 0.4 : 0.35,
                  fallbackIcon: title == 'MotoTaxi'
                      ? Icons.two_wheeler
                      : Icons.directions_car,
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
  });

  final IconData icon;
  final String label;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.07)),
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
    );
  }
}
