import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/mock/mock_provider_service.dart';
import 'package:rydar/shared/widgets/provider_shimmer_tile.dart';
import 'package:rydar/shared/widgets/provider_vehicle_icon.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/shared/widgets/satellite_signal_animation.dart';
import 'package:rydar/state/ride_session.dart';

/// Slow skeleton shimmer (ref: figma_make_src/animation — subtle card breathing).
const _kShimmerLoop = Duration(milliseconds: 3400);

class SearchingScreen extends ConsumerStatefulWidget {
  const SearchingScreen({super.key});

  @override
  ConsumerState<SearchingScreen> createState() => _SearchingScreenState();
}

class _SearchingScreenState extends ConsumerState<SearchingScreen> {
  var _cancelled = false;

  static const _providers = [
    _ScanProvider(
      name: 'Sangka',
      color: Color(0xFF22D3EE),
      type: ProviderVehicleType.car,
    ),
    _ScanProvider(
      name: 'MoveTHEM',
      color: Color(0xFFF472B6),
      type: ProviderVehicleType.moto,
    ),
    _ScanProvider(
      name: 'HappyRide',
      color: Color(0xFFEAB308),
      type: ProviderVehicleType.van,
    ),
    _ScanProvider(
      name: 'Grab',
      color: Color(0xFFF5F5F5),
      type: ProviderVehicleType.car,
    ),
    _ScanProvider(
      name: 'DriveIn',
      color: Color(0xFF34D399),
      type: ProviderVehicleType.suv,
    ),
    _ScanProvider(
      name: 'PeekRide',
      color: AppColors.primaryLime,
      type: ProviderVehicleType.van,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runSearch());
  }

  Future<void> _runSearch() async {
    final request = ref.read(rideSessionProvider).toSearchRequest();
    if (request == null || _cancelled) return;

    ref.read(rideSessionProvider.notifier).setSearching(true);

    try {
      final quotes = await ref
          .read(mockProviderServiceProvider)
          .fetchQuotes(request);
      if (!mounted || _cancelled) return;
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted || _cancelled) return;
      ref.read(rideSessionProvider.notifier).setQuotes(quotes);
      Navigator.pushReplacementNamed(context, AppRoutes.comparison);
    } catch (_) {
      if (mounted && !_cancelled) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 780,
                  maxHeight: constraints.maxHeight,
                ),
                child: SizedBox(
                  width: math.min(780, constraints.maxWidth),
                  height: constraints.maxHeight,
                  child: StaggeredEntrance(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: const Center(
                          child: SatelliteSignalAnimation(size: 200),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Finding the best rates...',
                              style: AppTextStyles.textTheme.titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 22,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Scanning multiple networks for your ride.',
                              style: AppTextStyles.textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                          decoration: BoxDecoration(
                            color: AppColors.warmCard.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color.fromRGBO(255, 220, 120, 0.08),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'CHECKING PROVIDERS',
                                style: AppTextStyles.sectionLabel,
                              ),
                              const SizedBox(height: 12),
                              _ProviderFlickerGrid(providers: _providers),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              _cancelled = true;
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.close, size: 14),
                            label: const Text('Cancel Search'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              foregroundColor: const Color(0xFF888880),
                              backgroundColor: AppColors.warmCard,
                              side: const BorderSide(
                                color: Color.fromRGBO(255, 255, 255, 0.07),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProviderFlickerGrid extends StatefulWidget {
  const _ProviderFlickerGrid({required this.providers});

  final List<_ScanProvider> providers;

  @override
  State<_ProviderFlickerGrid> createState() => _ProviderFlickerGridState();
}

class _ProviderFlickerGridState extends State<_ProviderFlickerGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;

  static const _phases = [0.0, 1.05, 2.15, 3.35, 4.55, 5.75];

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(vsync: this, duration: _kShimmerLoop)
      ..repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (_, __) {
        return LayoutBuilder(
          builder: (context, constraints) {
            const rows = 2;
            const cols = 3;
            const gap = ProviderTileMetrics.gridGap;
            final cellW = (constraints.maxWidth - gap * (cols - 1)) / cols;
            final cellH = ProviderTileMetrics.tileHeight;
            final gridHeight = cellH * rows + gap * (rows - 1);

            return SizedBox(
              height: gridHeight,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: gap,
                  crossAxisSpacing: gap,
                  childAspectRatio: cellW / cellH,
                ),
                itemCount: widget.providers.length,
                itemBuilder: (_, i) {
                  final p = widget.providers[i];
                  return ProviderShimmerTile(
                    name: p.name,
                    color: p.color,
                    vehicleType: p.type,
                    shimmerT: _shimmer.value,
                    phase: _phases[i % _phases.length],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _ScanProvider {
  const _ScanProvider({
    required this.name,
    required this.color,
    required this.type,
  });
  final String name;
  final Color color;
  final ProviderVehicleType type;
}
