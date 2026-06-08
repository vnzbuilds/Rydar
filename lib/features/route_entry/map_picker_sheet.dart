import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/core/constants/map_tiles.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/location_service.dart';

/// Map picker with OpenStreetMap tiles and a fixed center pin.
class MapPickerSheet extends StatefulWidget {
  const MapPickerSheet({
    super.key,
    required this.field,
    required this.onConfirm,
    required this.onClose,
  });

  final MapPinField field;
  final ValueChanged<LocationPoint> onConfirm;
  final VoidCallback onClose;

  static Future<LocationPoint?> show(
    BuildContext context, {
    required MapPinField field,
  }) {
    return showGeneralDialog<LocationPoint>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      barrierLabel: 'Close map picker',
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (context, animation, secondaryAnimation) {
        return MapPickerSheet(
          field: field,
          onClose: () => Navigator.pop(context),
          onConfirm: (point) => Navigator.pop(context, point),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curve),
          child: child,
        );
      },
    );
  }

  @override
  State<MapPickerSheet> createState() => _MapPickerSheetState();
}

enum MapPinField { pickup, dropoff, savedPlace }

class _MapPickerSheetState extends State<MapPickerSheet> {
  static const _defaultCenter = LatLng(14.5547, 121.0244);
  final _mapController = MapController();
  final _locationService = LocationService();
  Timer? _reverseDebounce;
  LatLng _center = _defaultCenter;
  LocationPoint? _resolvedPin;
  var _isMyLocation = true;
  var _resolvingAddress = false;
  var _confirmed = false;

  Color get _accent => switch (widget.field) {
    MapPinField.pickup => AppColors.primaryLime,
    MapPinField.dropoff => const Color(0xFFFF5050),
    MapPinField.savedPlace => AppColors.primaryLime,
  };

  String get _label => switch (widget.field) {
    MapPinField.pickup => 'pickup',
    MapPinField.dropoff => 'drop-off',
    MapPinField.savedPlace => 'saved',
  };

  LocationPoint get _pinnedPoint {
    if (_resolvedPin != null) return _resolvedPin!;
    final coords =
        '${_center.latitude.toStringAsFixed(5)}, ${_center.longitude.toStringAsFixed(5)}';
    return LocationPoint(
      name: _isMyLocation ? 'Current Location' : 'Locating Location',
      address: coords,
      latitude: _center.latitude,
      longitude: _center.longitude,
      isCurrentLocation: _isMyLocation,
    );
  }

  String get _pinnedAddress {
    if (_resolvingAddress || _resolvedPin == null) {
      return 'Locating Location…';
    }
    return _pinnedPoint.displayLabel;
  }

  Future<void> _resolvePinnedAddress({bool currentLocation = false}) async {
    setState(() => _resolvingAddress = true);
    final point = await _locationService.reverseGeocode(
      latitude: _center.latitude,
      longitude: _center.longitude,
      currentLocation: currentLocation,
    );
    if (!mounted) return;
    setState(() {
      _resolvedPin = point;
      _resolvingAddress = false;
    });
  }

  void _scheduleReverseGeocode() {
    _reverseDebounce?.cancel();
    if (!_resolvingAddress || _resolvedPin != null || _isMyLocation) {
      setState(() {
        _isMyLocation = false;
        _resolvedPin = null;
        _resolvingAddress = true;
      });
    }
    _reverseDebounce = Timer(const Duration(milliseconds: 700), () {
      if (mounted) unawaited(_resolvePinnedAddress());
    });
  }

  void _confirm() {
    setState(() => _confirmed = true);
    Future.delayed(const Duration(milliseconds: 380), () async {
      if (!mounted) return;
      if (_resolvedPin == null || _resolvingAddress) {
        await _resolvePinnedAddress(currentLocation: _isMyLocation);
      }
      if (!mounted) return;
      widget.onConfirm(_pinnedPoint);
    });
  }

  Future<void> _goToMyLocation() async {
    try {
      final point = await _locationService.currentLocation();
      final center = LatLng(point.latitude, point.longitude);
      if (!mounted) return;
      setState(() {
        _center = center;
        _resolvedPin = point;
        _isMyLocation = true;
      });
      _mapController.move(center, _mapController.camera.zoom);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _zoomIn() {
    final z = (_mapController.camera.zoom + 1).clamp(3.0, 18.0);
    _mapController.move(_center, z);
  }

  void _zoomOut() {
    final z = (_mapController.camera.zoom - 1).clamp(3.0, 18.0);
    _mapController.move(_center, z);
  }

  @override
  void initState() {
    super.initState();
    _isMyLocation =
        widget.field == MapPinField.pickup ||
        widget.field == MapPinField.savedPlace;
    unawaited(_resolvePinnedAddress(currentLocation: _isMyLocation));
  }

  @override
  void dispose() {
    _reverseDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pin $_label location',
                          style: AppTextStyles.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Move the map to place your pin',
                          style: AppTextStyles.textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: const Color(0xFF252528),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: widget.onClose,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 32,
                        height: 32,
                        child: Icon(Icons.close, size: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            initialCenter: _center,
                            initialZoom: 15,
                            onPositionChanged: (camera, hasGesture) {
                              if (!hasGesture) return;
                              _center = camera.center;
                              _scheduleReverseGeocode();
                            },
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: MapTiles.urlTemplate,
                              subdomains: MapTiles.subdomains,
                              userAgentPackageName: MapTiles.userAgentPackageName,
                              retinaMode: RetinaMode.isHighDensity(context),
                              maxNativeZoom: MapTiles.maxNativeZoom,
                              maxZoom: MapTiles.maxZoom,
                              keepBuffer: 4,
                              panBuffer: 1,
                              tileDisplay: const TileDisplay.instantaneous(),
                              tileProvider: NetworkTileProvider(
                                silenceExceptions: true,
                                cachingProvider:
                                    BuiltInMapCachingProvider.getOrCreateInstance(
                                      maxCacheSize: 300 * 1024 * 1024,
                                      overrideFreshAge: const Duration(
                                        days: 14,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                        IgnorePointer(
                          child: Center(child: _CenterPin(accent: _accent)),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: _MyLocationButton(
                            active: _isMyLocation,
                            onTap: _goToMyLocation,
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: Column(
                            children: [
                              _ZoomButton(label: '+', onTap: _zoomIn),
                              const SizedBox(height: 4),
                              _ZoomButton(label: '−', onTap: _zoomOut),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _accent.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_on,
                            size: 14,
                            color: _accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PINNED $_label'.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                  color: _accent,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _pinnedAddress,
                                style: AppTextStyles.textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w500),
                              ),
                              if (!_isMyLocation) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '${_center.latitude.toStringAsFixed(4)}°N, ${_center.longitude.toStringAsFixed(4)}°E',
                                  style: AppTextStyles.textTheme.labelSmall
                                      ?.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                        fontSize: 10,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _confirm,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: _confirmed
                            ? const Color(0xFF4ADE80)
                            : _accent,
                        foregroundColor: AppColors.onPrimaryLime,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_confirmed) const Icon(Icons.check, size: 18),
                          if (_confirmed) const SizedBox(width: 8),
                          Text(
                            _confirmed
                                ? 'Location Set'
                                : 'Confirm ${widget.field == MapPinField.pickup ? 'Pickup' : 'Drop-off'} Pin',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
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
}

class _CenterPin extends StatelessWidget {
  const _CenterPin({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: accent,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF0F0F0F), width: 2),
            boxShadow: [
              BoxShadow(color: accent.withValues(alpha: 0.5), blurRadius: 12),
            ],
          ),
          child: Center(
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFF0F0F0F),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        Container(width: 2, height: 14, color: accent),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.25),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _MyLocationButton extends StatelessWidget {
  const _MyLocationButton({required this.active, required this.onTap});
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? Colors.white.withValues(alpha: 0.15)
          : const Color(0xD9111111),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: 1.5,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.navigation, size: 12, color: Colors.white),
              SizedBox(width: 6),
              Text(
                'My location',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xD9111111),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}
