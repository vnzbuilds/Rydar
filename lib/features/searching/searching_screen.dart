import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/fare/services/billed_distance_resolver.dart';
import 'package:rydar/data/fare/services/fare_engine.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/ride_search_request.dart';
import 'package:rydar/data/routing/routing_service.dart';
import 'package:rydar/core/constants/app_icons.dart';
import 'package:rydar/shared/widgets/provider_shimmer_tile.dart';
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
  var _failed = false;

  static const _providers = [
    _ScanProvider(
      code: 'angkas',
      name: 'Angkas',
      color: Color(0xFF22D3EE),
      logoAsset: AppIcons.angkas,
    ),
    _ScanProvider(
      code: 'joyride',
      name: 'JoyRide',
      color: Color(0xFFFB923C),
      logoAsset: AppIcons.joyride,
    ),
    _ScanProvider(
      code: 'moveit',
      name: 'Move It',
      color: Color(0xFF34D399),
      logoAsset: AppIcons.moveit,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runSearch());
  }

  bool _isInNcr(LocationPoint point) {
    const minLat = 14.35;
    const maxLat = 14.85;
    const minLng = 120.90;
    const maxLng = 121.15;
    return point.latitude >= minLat &&
        point.latitude <= maxLat &&
        point.longitude >= minLng &&
        point.longitude <= maxLng;
  }

  Future<void> _runSearch() async {
    final request = ref.read(rideSessionProvider).toSearchRequest();
    if (request == null || _cancelled) return;

    ref.read(rideSessionProvider.notifier).setSearching(true);

    try {
      final engine = ref.read(fareEngineProvider);
      final routing = await ref
          .read(routingServiceProvider)
          .route(pickup: request.pickup, dropoff: request.dropoff);
      final mapRouteKm = routing.distanceKm;
      const resolver = BilledDistanceResolver();
      final billedDistances = await resolver.resolveAll(
        providerCodes: const ['angkas', 'moveit', 'joyride'],
        pickup: request.pickup,
        dropoff: request.dropoff,
        routing: routing,
      );
      final routedRequest = RideSearchRequest(
        mode: request.mode,
        pickup: request.pickup,
        dropoff: request.dropoff,
        distanceKm: mapRouteKm,
        durationMin: routing.durationMin,
        paymentMethod: request.paymentMethod,
        seatCount: request.seatCount,
      );
      final quotes = engine.quotesForRequest(
        routedRequest,
        mapRouteKm: mapRouteKm,
        billedDistances: billedDistances,
        inNcr: _isInNcr(request.pickup) && _isInNcr(request.dropoff),
      );
      if (!mounted || _cancelled) return;
      ref.read(rideSessionProvider.notifier).setQuotes(quotes, routing: routing);
      Navigator.pushReplacementNamed(context, AppRoutes.comparison);
    } catch (_) {
      if (!mounted || _cancelled) return;
      ref.read(rideSessionProvider.notifier).setSearching(false);
      setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() => _failed = false);
    _runSearch();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.background,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: ColoredBox(
          color: AppColors.background,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 780,
                      maxHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      child: _failed
                          ? _SearchFailedView(
                              onRetry: _retry,
                              onEditRoute: () => Navigator.pop(context),
                            )
                          : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: StaggeredEntrance(
                              mainAxisSize: MainAxisSize.max,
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Computing fare estimates...',
                                        style: AppTextStyles
                                            .textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 22,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Using RYDAR calibration data for Angkas, JoyRide, and Move It.',
                                        style: AppTextStyles
                                            .textTheme.bodyMedium
                                            ?.copyWith(
                                              color:
                                                  AppColors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      14,
                                      14,
                                      14,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.warmCard
                                          .withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.warmBorder,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'COMPUTING PROVIDERS',
                                          style: AppTextStyles.sectionLabel,
                                        ),
                                        const SizedBox(height: 12),
                                        _ProviderFlickerGrid(
                                          providers: _providers,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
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
                                    color: Color.fromRGBO(
                                      255,
                                      255,
                                      255,
                                      0.07,
                                    ),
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
        const gap = ProviderTileMetrics.gridGap;
        return Row(
          children: [
            for (var i = 0; i < widget.providers.length; i++) ...[
              if (i > 0) const SizedBox(width: gap),
              Expanded(
                child: ProviderShimmerTile(
                  name: widget.providers[i].name,
                  color: widget.providers[i].color,
                  logoAsset: widget.providers[i].logoAsset,
                  shimmerT: _shimmer.value,
                  phase: _phases[i % _phases.length],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ScanProvider {
  const _ScanProvider({
    required this.code,
    required this.name,
    required this.color,
    required this.logoAsset,
  });
  final String code;
  final String name;
  final Color color;
  final String logoAsset;
}

class _SearchFailedView extends StatelessWidget {
  const _SearchFailedView({required this.onRetry, required this.onEditRoute});

  final VoidCallback onRetry;
  final VoidCallback onEditRoute;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.wifi_tethering_off_rounded,
              size: 34,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "Couldn't compute fares",
            textAlign: TextAlign.center,
            style: AppTextStyles.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Something went wrong while routing your trip. '
            'Check your connection and try again.',
            textAlign: TextAlign.center,
            style: AppTextStyles.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Try Again'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: AppColors.primaryLime,
              foregroundColor: AppColors.onPrimaryLime,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onEditRoute,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: AppColors.onSurfaceVariant,
              backgroundColor: AppColors.warmCard,
              side: const BorderSide(
                color: Color.fromRGBO(255, 255, 255, 0.07),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Edit Route'),
          ),
        ],
      ),
    );
  }
}
