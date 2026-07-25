import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/constants/map_tiles.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_confidence.dart';
import 'package:rydar/data/routing/routing_result.dart';

/// Read-only map showing the route polyline used for fare distance.
class RoutePreviewMap extends StatefulWidget {
  const RoutePreviewMap({
    super.key,
    required this.pickup,
    required this.dropoff,
    required this.routing,
    this.mapHeight = 160,
    this.showMeta = true,
    this.onExpand,
  });

  final LocationPoint pickup;
  final LocationPoint dropoff;
  final RoutingResult routing;
  final double mapHeight;
  final bool showMeta;

  /// When set, the whole preview becomes a tap target that opens the
  /// full-screen route map. The strip itself stays non-pannable so it never
  /// steals drag gestures from the surrounding scroll view.
  final VoidCallback? onExpand;

  @override
  State<RoutePreviewMap> createState() => _RoutePreviewMapState();
}

class _RoutePreviewMapState extends State<RoutePreviewMap> {
  late final TileProvider _tileProvider;
  late List<LatLng> _points;
  late LatLngBounds _bounds;

  @override
  void initState() {
    super.initState();
    _tileProvider = MapTiles.cachingTileProvider();
    _recompute();
  }

  @override
  void didUpdateWidget(RoutePreviewMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final p = widget.pickup;
    final d = widget.dropoff;
    final op = oldWidget.pickup;
    final od = oldWidget.dropoff;
    if (op.latitude != p.latitude ||
        op.longitude != p.longitude ||
        od.latitude != d.latitude ||
        od.longitude != d.longitude ||
        oldWidget.routing != widget.routing) {
      _recompute();
    }
  }

  void _recompute() {
    _points = <LatLng>[
      LatLng(widget.pickup.latitude, widget.pickup.longitude),
      LatLng(widget.dropoff.latitude, widget.dropoff.longitude),
      ...widget.routing.polyline,
    ];
    _bounds = LatLngBounds.fromPoints(_points);
  }

  @override
  Widget build(BuildContext context) {
    final routing = widget.routing;
    final confidenceColor = switch (routing.confidence) {
      RoutingConfidence.high => AppColors.primaryLime,
      RoutingConfidence.medium => AppColors.warningAmber,
      RoutingConfidence.low => AppColors.dangerRed,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          image: widget.onExpand == null,
          button: widget.onExpand != null,
          hint: widget.onExpand == null ? null : 'Opens the full route map',
          onTap: widget.onExpand,
          label: _semanticsLabel(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: widget.mapHeight,
              child: ExcludeSemantics(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    IgnorePointer(
                      child: FlutterMap(
                        options: MapOptions(
                          initialCameraFit: CameraFit.bounds(
                            bounds: _bounds,
                            // Extra bottom padding keeps the route off the
                            // attribution/caption edge.
                            padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
                          ),
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.none,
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
                                  strokeWidth: 4,
                                  color: AppColors.primaryLime,
                                  borderStrokeWidth: 2,
                                  borderColor: const Color(0xE60A0A0A),
                                ),
                              ],
                            ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(
                                  widget.pickup.latitude,
                                  widget.pickup.longitude,
                                ),
                                width: 14,
                                height: 14,
                                child: const RouteMarkerDot(
                                  color: AppColors.secondaryCyan,
                                ),
                              ),
                              Marker(
                                point: LatLng(
                                  widget.dropoff.latitude,
                                  widget.dropoff.longitude,
                                ),
                                width: 14,
                                height: 14,
                                child: const RouteMarkerDot(
                                  color: AppColors.dangerRed,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const _EdgeScrim(),
                    const Positioned(
                      right: 6,
                      bottom: 4,
                      child: MapAttributionLabel(),
                    ),
                    if (widget.onExpand != null) ...[
                      Positioned.fill(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: widget.onExpand,
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                      // Above the ink layer so it stays visible, but ignored
                      // for hit-testing so taps still reach the InkWell.
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: IgnorePointer(child: _ExpandBadge()),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (widget.showMeta) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.route, size: 14, color: confidenceColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${routing.distanceKm.toStringAsFixed(1)} km · '
                  '${routing.durationMin} min',
                  style: AppTextStyles.textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (routing.usedFallback)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Road routing unavailable — estimate may differ from provider apps.',
                style: AppTextStyles.textTheme.labelSmall?.copyWith(
                  color: AppColors.warningAmber,
                  fontSize: 11,
                ),
              ),
            ),
        ],
      ],
    );
  }

  String _semanticsLabel() {
    final routing = widget.routing;
    final base =
        'Route from ${widget.pickup.name} to ${widget.dropoff.name}, '
        '${routing.distanceKm.toStringAsFixed(1)} kilometers, '
        'about ${routing.durationMin} minutes';
    if (routing.usedFallback) {
      return '$base. Estimated — road routing unavailable.';
    }
    return base;
  }
}

/// Signals that the static strip opens a larger, interactive map.
class _ExpandBadge extends StatelessWidget {
  const _ExpandBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: AppColors.primaryLime.withValues(alpha: 0.28),
        ),
      ),
      child: const Padding(
        padding: EdgeInsets.all(5),
        child: Icon(
          Icons.open_in_full,
          size: 14,
          color: AppColors.primaryLime,
        ),
      ),
    );
  }
}

/// Fades the top and bottom edges of the map into the app canvas so the
/// rounded card reads as inset rather than a pasted-in tile.
class _EdgeScrim extends StatelessWidget {
  const _EdgeScrim();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        children: [
          _scrim(begin: Alignment.topCenter, end: Alignment.bottomCenter),
          const Spacer(),
          _scrim(begin: Alignment.bottomCenter, end: Alignment.topCenter),
        ],
      ),
    );
  }

  Widget _scrim({required Alignment begin, required Alignment end}) {
    return SizedBox(
      height: 22,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: begin,
            end: end,
            colors: [
              AppColors.background.withValues(alpha: 0.65),
              AppColors.background.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tile attribution required by the OSM/Carto terms.
class MapAttributionLabel extends StatelessWidget {
  const MapAttributionLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        child: Text(
          MapTiles.attribution,
          style: TextStyle(
            fontSize: 8.5,
            height: 1.1,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}

/// Pickup / drop-off endpoint marker shared by the preview and full map.
class RouteMarkerDot extends StatelessWidget {
  const RouteMarkerDot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
    );
  }
}
