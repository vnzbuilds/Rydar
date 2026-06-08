import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/venue_pickup_profile.dart';
import 'package:rydar/shared/widgets/motion/rydar_sheet_motion.dart';

/// Lets the user pick a specific gate/entrance inside a large venue (Grab-style).
class PickupPointPickerSheet extends StatelessWidget {
  const PickupPointPickerSheet({super.key, required this.venue});

  final VenuePickupProfile venue;

  static Future<LocationPoint?> show(
    BuildContext context, {
    required VenuePickupProfile venue,
  }) {
    return RydarSheetMotion.showBottomSheet<LocationPoint>(
      context: context,
      builder: (_) => _DraggableSheetShell(
        child: PickupPointPickerSheet(venue: venue),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF121410),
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose pickup point',
                    style: AppTextStyles.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${venue.name} is large — pick the exact gate or entrance '
                    'for your rider. Use the same spot when you open Angkas, '
                    'Move It, or JoyRide.',
                    style: AppTextStyles.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.fromLTRB(12, 4, 12, 12 + bottom),
                itemCount: venue.pickupPoints.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final point = venue.pickupPoints[index];
                  return _PickupPointTile(
                    point: point,
                    onTap: () => Navigator.pop(context, point),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickupPointTile extends StatelessWidget {
  const _PickupPointTile({required this.point, required this.onTap});

  final LocationPoint point;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final kind = point.pickupKindLabel;

    return Material(
      color: AppColors.warmCard,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color.fromRGBO(255, 220, 120, 0.07),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primaryLime.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _iconForKind(point.pickupKind),
                  size: 14,
                  color: AppColors.primaryLime,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      point.name,
                      style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (point.address.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        point.address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (kind.isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    kind,
                    style: AppTextStyles.textTheme.labelSmall?.copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForKind(String? kind) => switch (kind) {
        'gate' => Icons.door_front_door_outlined,
        'terminal' => Icons.directions_bus_outlined,
        'dropoff_zone' => Icons.local_taxi_outlined,
        'parking' => Icons.local_parking_outlined,
        'bridge' => Icons.directions_walk_outlined,
        'curb' => Icons.airport_shuttle_outlined,
        _ => Icons.door_sliding_outlined,
      };
}

class _DraggableSheetShell extends StatefulWidget {
  const _DraggableSheetShell({required this.child});

  final Widget child;

  @override
  State<_DraggableSheetShell> createState() => _DraggableSheetShellState();
}

class _DraggableSheetShellState extends State<_DraggableSheetShell> {
  var _dragOffset = 0.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        setState(() {
          _dragOffset = math.max(0, _dragOffset + details.delta.dy);
        });
      },
      onVerticalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (_dragOffset > 72 || velocity > 520) {
          Navigator.pop(context);
          return;
        }
        setState(() => _dragOffset = 0);
      },
      child: Transform.translate(
        offset: Offset(0, _dragOffset),
        child: widget.child,
      ),
    );
  }
}
