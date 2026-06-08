import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/constants/map_tiles.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/routing/routing_confidence.dart';
import 'package:rydar/data/routing/routing_result.dart';

/// Read-only map showing the route polyline used for fare distance.
class RoutePreviewMap extends StatelessWidget {
  const RoutePreviewMap({
    super.key,
    required this.pickup,
    required this.dropoff,
    required this.routing,
    this.mapHeight = 160,
    this.showMeta = true,
  });

  final LocationPoint pickup;
  final LocationPoint dropoff;
  final RoutingResult routing;
  final double mapHeight;
  final bool showMeta;

  @override
  Widget build(BuildContext context) {
    final points = _allPoints();
    final bounds = LatLngBounds.fromPoints(points);
    final confidenceColor = switch (routing.confidence) {
      RoutingConfidence.high => AppColors.primaryLime,
      RoutingConfidence.medium => const Color(0xFFFBBF24),
      RoutingConfidence.low => const Color(0xFFFF6666),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: mapHeight,
            child: IgnorePointer(
              child: FlutterMap(
                options: MapOptions(
                  initialCameraFit: CameraFit.bounds(
                    bounds: bounds,
                    padding: const EdgeInsets.all(32),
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
                  ),
                  if (routing.polyline.length >= 2)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: routing.polyline,
                          strokeWidth: 9,
                          color: const Color(0x99000000),
                        ),
                        Polyline(
                          points: routing.polyline,
                          strokeWidth: 6,
                          color: const Color(0xFF1B3D12),
                        ),
                        Polyline(
                          points: routing.polyline,
                          strokeWidth: 3.5,
                          color: AppColors.primaryLime.withValues(alpha: 0.92),
                        ),
                      ],
                    ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(pickup.latitude, pickup.longitude),
                        width: 14,
                        height: 14,
                        child: _Dot(color: AppColors.secondaryCyan),
                      ),
                      Marker(
                        point: LatLng(dropoff.latitude, dropoff.longitude),
                        width: 14,
                        height: 14,
                        child: const _Dot(color: Color(0xFFFF6666)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showMeta) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.route, size: 14, color: confidenceColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${routing.distanceKm.toStringAsFixed(2)} km · '
                  '${routing.durationMin} min · ${routing.sourceLabel}',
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
                color: const Color(0xFFFBBF24),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ],
    );
  }

  List<LatLng> _allPoints() {
    final points = <LatLng>[
      LatLng(pickup.latitude, pickup.longitude),
      LatLng(dropoff.latitude, dropoff.longitude),
      ...routing.polyline,
    ];
    return points;
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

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
