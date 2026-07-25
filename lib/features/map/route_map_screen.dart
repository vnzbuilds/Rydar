import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/constants/map_tiles.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_result.dart';
import 'package:rydar/shared/widgets/route_preview_map.dart';

/// Navigation arguments for [RouteMapScreen].
class RouteMapArgs {
  const RouteMapArgs({
    required this.pickup,
    required this.dropoff,
    required this.routing,
  });

  final LocationPoint pickup;
  final LocationPoint dropoff;
  final RoutingResult routing;
}

/// Full-screen interactive view of the fare route.
///
/// The comparison strip stays static; this is where panning and zooming are
/// safe because the camera can always be restored with "Fit route".
class RouteMapScreen extends StatefulWidget {
  const RouteMapScreen({super.key, required this.args});

  final RouteMapArgs args;

  @override
  State<RouteMapScreen> createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  static const _minZoom = 3.0;
  static const _chromeRevealDelay = Duration(milliseconds: 120);
  static const _chromeRevealDuration = Duration(milliseconds: 160);

  final _mapController = MapController();
  late final TileProvider _tileProvider;
  late final LatLngBounds _bounds;
  late final LatLng _pickupPoint;
  late final LatLng _dropoffPoint;
  var _chromeVisible = false;

  @override
  void initState() {
    super.initState();
    _tileProvider = MapTiles.cachingTileProvider();
    _pickupPoint = LatLng(
      widget.args.pickup.latitude,
      widget.args.pickup.longitude,
    );
    _dropoffPoint = LatLng(
      widget.args.dropoff.latitude,
      widget.args.dropoff.longitude,
    );
    _bounds = LatLngBounds.fromPoints(<LatLng>[
      _pickupPoint,
      _dropoffPoint,
      ...widget.args.routing.polyline,
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        setState(() => _chromeVisible = true);
        return;
      }
      Future<void>.delayed(_chromeRevealDelay, () {
        if (mounted) setState(() => _chromeVisible = true);
      });
    });
  }

  CameraFit get _routeFit => CameraFit.bounds(
    bounds: _bounds,
    padding: const EdgeInsets.fromLTRB(48, 96, 48, 180),
  );

  void _fitRoute() => _mapController.fitCamera(_routeFit);

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final zoom = (camera.zoom + delta).clamp(_minZoom, MapTiles.maxZoom);
    _mapController.move(camera.center, zoom);
  }

  @override
  Widget build(BuildContext context) {
    final routing = widget.args.routing;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCameraFit: _routeFit,
              minZoom: _minZoom,
              maxZoom: MapTiles.maxZoom,
              // Rotation is excluded on purpose: raster tiles rotate their
              // baked-in labels with them, which reads as broken.
              interactionOptions: const InteractionOptions(
                flags:
                    InteractiveFlag.drag |
                    InteractiveFlag.flingAnimation |
                    InteractiveFlag.pinchMove |
                    InteractiveFlag.pinchZoom |
                    InteractiveFlag.doubleTapZoom |
                    InteractiveFlag.scrollWheelZoom,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: MapTiles.urlTemplate,
                subdomains: MapTiles.subdomains,
                userAgentPackageName: MapTiles.userAgentPackageName,
                retinaMode: RetinaMode.isHighDensity(context),
                maxNativeZoom: MapTiles.maxNativeZoom,
                maxZoom: MapTiles.maxZoom,
                keepBuffer: 6,
                panBuffer: 2,
                tileDisplay: const TileDisplay.instantaneous(),
                tileProvider: _tileProvider,
              ),
              if (routing.polyline.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routing.polyline,
                      strokeWidth: 5,
                      color: AppColors.primaryLime,
                      borderStrokeWidth: 2,
                      borderColor: const Color(0xE60A0A0A),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _pickupPoint,
                    width: 18,
                    height: 18,
                    child: const RouteMarkerDot(
                      color: AppColors.secondaryCyan,
                    ),
                  ),
                  Marker(
                    point: _dropoffPoint,
                    width: 18,
                    height: 18,
                    child: const RouteMarkerDot(color: AppColors.dangerRed),
                  ),
                ],
              ),
            ],
          ),
          AnimatedOpacity(
            opacity: _chromeVisible ? 1 : 0,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : _chromeRevealDuration,
            curve: Curves.easeOutCubic,
            child: IgnorePointer(
              ignoring: !_chromeVisible,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _MapChromeButton(
                            icon: Icons.close,
                            tooltip: 'Close map',
                            onTap: () => Navigator.pop(context),
                          ),
                          const Spacer(),
                          const MapAttributionLabel(),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _MapChromeButton(
                            icon: Icons.zoom_out_map,
                            tooltip: 'Fit route',
                            onTap: _fitRoute,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _MapChromeButton(
                            icon: Icons.remove,
                            tooltip: 'Zoom out',
                            onTap: () => _zoomBy(-1),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _MapChromeButton(
                            icon: Icons.add,
                            tooltip: 'Zoom in',
                            onTap: () => _zoomBy(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _RouteMetaCard(
                        pickup: widget.args.pickup,
                        dropoff: widget.args.dropoff,
                        routing: routing,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular control that stays legible over map tiles.
class _MapChromeButton extends StatelessWidget {
  const _MapChromeButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: AppColors.background.withValues(alpha: 0.86),
          shape: CircleBorder(
            side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 20, color: AppColors.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteMetaCard extends StatelessWidget {
  const _RouteMetaCard({
    required this.pickup,
    required this.dropoff,
    required this.routing,
  });

  final LocationPoint pickup;
  final LocationPoint dropoff;
  final RoutingResult routing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _EndpointRow(color: AppColors.secondaryCyan, label: pickup.name),
          const SizedBox(height: 6),
          _EndpointRow(color: AppColors.dangerRed, label: dropoff.name),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.warmBorder),
          const SizedBox(height: 10),
          Text(
            '${routing.distanceKm.toStringAsFixed(1)} km · '
            '${routing.durationMin} min',
            style: AppTextStyles.textTheme.labelMedium?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (routing.usedFallback) ...[
            const SizedBox(height: 4),
            Text(
              'Road routing unavailable — estimate may differ from provider apps.',
              style: AppTextStyles.textTheme.labelSmall?.copyWith(
                color: AppColors.warningAmber,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EndpointRow extends StatelessWidget {
  const _EndpointRow({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
