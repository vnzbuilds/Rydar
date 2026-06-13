import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/mock/mock_locations.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/models/payment_method.dart';
import 'package:rydar/data/models/ride_mode.dart';
import 'package:rydar/data/services/location_service.dart';
import 'package:rydar/data/services/place_search_service.dart';
import 'package:rydar/features/route_entry/map_picker_sheet.dart';
import 'package:rydar/features/route_entry/pickup_point_picker_sheet.dart';
import 'package:rydar/data/services/ncr_places_index.dart';
import 'package:rydar/shared/widgets/location_input.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/shared/widgets/saved_places/saved_place_dialogs.dart';
import 'package:rydar/shared/widgets/shell_page_header.dart';
import 'package:rydar/state/profile_state.dart';
import 'package:rydar/state/ride_session.dart';

class RouteEntryScreen extends ConsumerStatefulWidget {
  const RouteEntryScreen({super.key});

  @override
  ConsumerState<RouteEntryScreen> createState() => _RouteEntryScreenState();
}

enum _RouteField { pickup, dropoff }

class _RouteEntryScreenState extends ConsumerState<RouteEntryScreen> {
  late final TextEditingController _pickup;
  late final TextEditingController _dropoff;
  late final FocusNode _pickupFocus;
  late final FocusNode _dropoffFocus;
  final _placeSearch = PlaceSearchService();
  final _locationService = LocationService();

  List<LocationPoint> _pickupSuggestions = [];
  List<LocationPoint> _dropoffSuggestions = [];
  var _pickupSearching = false;
  var _dropoffSearching = false;
  var _pickupSearchedEmpty = false;
  var _dropoffSearchedEmpty = false;
  Timer? _searchDebounce;
  var _applyingSelection = false;
  var _locatingPickup = false;
  _RouteField? _activeField;

  @override
  void initState() {
    super.initState();
    final session = ref.read(rideSessionProvider);
    final initialPickup =
        MockLocations.isPlaceholderCurrentLocation(session.pickup) &&
            session.dropoff == null
        ? ''
        : session.pickup.displayLabel;
    final initialDropoff = session.dropoff?.displayLabel ?? '';
    _pickup = TextEditingController(text: initialPickup);
    _dropoff = TextEditingController(text: initialDropoff);
    _pickupFocus = FocusNode();
    _dropoffFocus = FocusNode();
    _pickup.addListener(_rebuild);
    _dropoff.addListener(_rebuild);
    _pickupFocus.addListener(_onPickupFocus);
    _dropoffFocus.addListener(_onDropoffFocus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveDefaultPickupIfNeeded();
    });
  }

  Future<void> _resolveDefaultPickupIfNeeded() async {
    final pickup = ref.read(rideSessionProvider).pickup;
    if (!MockLocations.isPlaceholderCurrentLocation(pickup)) return;

    setState(() => _locatingPickup = true);
    try {
      await ref.read(rideSessionProvider.notifier).refreshCurrentLocationPickup(
            _locationService,
          );
      if (!mounted) return;
      final resolved = ref.read(rideSessionProvider).pickup;
      if (!MockLocations.isPlaceholderCurrentLocation(resolved) &&
          !_pickupFocus.hasFocus &&
          _pickup.text.trim().isEmpty) {
        _pickup.text = resolved.displayLabel;
      }
    } finally {
      if (mounted) setState(() => _locatingPickup = false);
    }
  }

  void _onPickupFocus() {
    if (_pickupFocus.hasFocus) {
      final session = ref.read(rideSessionProvider);
      final text = _pickup.text.trim();
      if (text.isNotEmpty && text == session.pickup.displayLabel.trim()) {
        _clearPickupField(restoreCurrentLocation: false);
      } else {
        setState(() {
          _activeField = _RouteField.pickup;
          _dropoffSuggestions = [];
          _dropoffSearching = false;
        });
      }
    }
    _rebuild();
  }

  void _onDropoffFocus() {
    if (_dropoffFocus.hasFocus) {
      final session = ref.read(rideSessionProvider);
      final dropoff = session.dropoff;
      final text = _dropoff.text.trim();
      if (text.isNotEmpty &&
          dropoff != null &&
          text == dropoff.displayLabel.trim()) {
        _clearDropoffField();
      } else {
        setState(() {
          _activeField = _RouteField.dropoff;
          _pickupSuggestions = [];
          _pickupSearching = false;
        });
      }
    }
    _rebuild();
  }

  void _clearPickupField({required bool restoreCurrentLocation}) {
    _searchDebounce?.cancel();
    setState(() {
      _pickup.clear();
      _activeField = _RouteField.pickup;
    });
    ref
        .read(rideSessionProvider.notifier)
        .setPickup(MockLocations.unresolvedCurrentLocation);
    _clearSuggestions(pickup: true, dismissActive: false);
    if (restoreCurrentLocation) {
      _resolveDefaultPickupIfNeeded();
    }
  }

  void _clearDropoffField() {
    _searchDebounce?.cancel();
    setState(() {
      _dropoff.clear();
      _activeField = _RouteField.dropoff;
    });
    ref.read(rideSessionProvider.notifier).clearDropoff();
    _clearSuggestions(pickup: false, dismissActive: false);
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _pickup.removeListener(_rebuild);
    _dropoff.removeListener(_rebuild);
    _pickupFocus.removeListener(_onPickupFocus);
    _dropoffFocus.removeListener(_onDropoffFocus);
    _pickup.dispose();
    _dropoff.dispose();
    _pickupFocus.dispose();
    _dropoffFocus.dispose();
    super.dispose();
  }

  void _scheduleSearch({required bool pickup, required String query}) {
    if (_applyingSelection) return;
    _searchDebounce?.cancel();
    final q = query.trim();
    if (q.length < 2) {
      setState(() {
        if (pickup) {
          _pickupSuggestions = [];
          _pickupSearching = false;
          _pickupSearchedEmpty = false;
        } else {
          _dropoffSuggestions = [];
          _dropoffSearching = false;
          _dropoffSearchedEmpty = false;
        }
      });
      return;
    }

    setState(() {
      _activeField = pickup ? _RouteField.pickup : _RouteField.dropoff;
      if (pickup) {
        _pickupSearching = true;
        _dropoffSuggestions = [];
        _dropoffSearching = false;
      } else {
        _dropoffSearching = true;
        _pickupSuggestions = [];
        _pickupSearching = false;
      }
    });

    _searchDebounce = Timer(const Duration(milliseconds: 400), () async {
      final results = await _placeSearch.search(q);
      if (!mounted) return;
      setState(() {
        if (pickup) {
          _pickupSuggestions = results;
          _pickupSearching = false;
          _pickupSearchedEmpty = results.isEmpty;
        } else {
          _dropoffSuggestions = results;
          _dropoffSearching = false;
          _dropoffSearchedEmpty = results.isEmpty;
        }
      });
    });
  }

  void _clearSuggestions({required bool pickup, bool dismissActive = true}) {
    setState(() {
      if (dismissActive) _activeField = null;
      if (pickup) {
        _pickupSuggestions = [];
        _pickupSearching = false;
        _pickupSearchedEmpty = false;
      } else {
        _dropoffSuggestions = [];
        _dropoffSearching = false;
        _dropoffSearchedEmpty = false;
      }
    });
  }

  void _commitRouteFromFields() {
    final session = ref.read(rideSessionProvider);
    final pickupText = _pickup.text.trim();
    if (pickupText.isNotEmpty && session.pickup.displayLabel != pickupText) {
      ref.read(rideSessionProvider.notifier).setPickup(
            session.pickup.copyWith(
              name: pickupText,
              address: pickupText,
              isCurrentLocation: false,
            ),
          );
    }

    final dropText = _dropoff.text.trim();
    final dropoff = session.dropoff;
    if (dropText.isNotEmpty &&
        (dropoff == null || dropoff.displayLabel != dropText)) {
      ref.read(rideSessionProvider.notifier).setDropoff(
            (dropoff ??
                    const LocationPoint(
                      name: '',
                      address: '',
                      latitude: 0,
                      longitude: 0,
                    ))
                .copyWith(name: dropText, address: dropText),
          );
    }
  }

  Future<bool> _ensureRouteCoordinates() async {
    _commitRouteFromFields();
    var session = ref.read(rideSessionProvider);

    Future<LocationPoint> resolve(LocationPoint point, String query) async {
      if (point.hasCoordinates &&
          !MockLocations.isPlaceholderCurrentLocation(point)) {
        return point;
      }
      final results = await _placeSearch.search(query);
      if (results.isNotEmpty) return results.first;
      if (point.isCurrentLocation) {
        return _locationService.currentLocation();
      }
      throw StateError('Could not locate "$query"');
    }

    try {
      final pickup = await resolve(session.pickup, _pickup.text.trim());
      ref.read(rideSessionProvider.notifier).setPickup(pickup);
      if (!mounted) return false;

      final dropoff = session.dropoff;
      if (dropoff != null) {
        final resolvedDrop = await resolve(dropoff, _dropoff.text.trim());
        ref.read(rideSessionProvider.notifier).setDropoff(resolvedDrop);
      }
      return mounted;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }
  }

  void _applyToField({required bool pickup, required LocationPoint point}) {
    _searchDebounce?.cancel();
    _applyingSelection = true;

    final label = point.displayLabel;

    setState(() {
      if (pickup) {
        _pickup.value = TextEditingValue(
          text: label,
          selection: TextSelection.collapsed(offset: label.length),
        );
        _pickupSuggestions = [];
        _pickupSearching = false;
      } else {
        _dropoff.value = TextEditingValue(
          text: label,
          selection: TextSelection.collapsed(offset: label.length),
        );
        _dropoffSuggestions = [];
        _dropoffSearching = false;
      }
      _activeField = null;
      _applyingSelection = false;
    });

    if (pickup) {
      ref.read(rideSessionProvider.notifier).setPickup(point);
      _pickupFocus.unfocus();
    } else {
      ref.read(rideSessionProvider.notifier).setDropoff(point);
      _dropoffFocus.unfocus();
    }
  }

  void _selectPickup(LocationPoint point) =>
      unawaited(_selectLocation(point, pickup: true));

  void _selectDropoff(LocationPoint point) =>
      unawaited(_selectLocation(point, pickup: false));

  Future<void> _selectLocation(LocationPoint point,
      {required bool pickup}) async {
    final resolved = await _resolvePickupPointIfNeeded(point);
    if (resolved == null || !mounted) return;
    _applyToField(pickup: pickup, point: resolved);
  }

  Future<LocationPoint?> _resolvePickupPointIfNeeded(LocationPoint point) async {
    if (point.isSpecificPickupPoint) return point;
    final needs = await NcrPlacesIndex.needsPickupPointSelection(point);
    if (!needs) return point;
    final venue = await NcrPlacesIndex.matchingVenue(point);
    if (venue == null) return point;
    if (!mounted) return null;
    FocusManager.instance.primaryFocus?.unfocus();
    return PickupPointPickerSheet.show(context, venue: venue);
  }

  void _selectPlaceForFocusedField(LocationPoint point) {
    if (_pickupFocus.hasFocus) {
      _selectPickup(point);
    } else if (_dropoffFocus.hasFocus) {
      _selectDropoff(point);
    } else if (_pickup.text.trim().isEmpty) {
      _selectPickup(point);
    } else {
      _selectDropoff(point);
    }
  }

  Future<void> _openMap(MapPinField field) async {
    final session = ref.read(rideSessionProvider);
    final seed = switch (field) {
      MapPinField.pickup => session.pickup,
      MapPinField.dropoff => session.dropoff,
      MapPinField.savedPlace => null,
    };
    final chosen = await MapPickerSheet.show(
      context,
      field: field,
      seedLocation: seed,
    );
    if (chosen == null) return;
    final resolved = await _resolvePickupPointIfNeeded(chosen);
    if (resolved == null) return;
    if (field == MapPinField.pickup) {
      _applyToField(pickup: true, point: resolved);
    } else {
      _applyToField(pickup: false, point: resolved);
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locatingPickup = true);
    try {
      final location = await _locationService.currentLocation();
      if (!mounted) return;
      _selectPickup(location);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _locatingPickup = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(rideSessionProvider, (previous, next) {
      if (previous?.pickup == next.pickup || _pickupFocus.hasFocus) return;
      if (MockLocations.isPlaceholderCurrentLocation(next.pickup)) return;
      if (!next.pickup.isCurrentLocation) return;
      final fieldEmpty = _pickup.text.trim().isEmpty;
      final wasPlaceholder = previous == null ||
          MockLocations.isPlaceholderCurrentLocation(previous.pickup);
      if (fieldEmpty || wasPlaceholder) {
        _pickup.text = next.pickup.displayLabel;
      }
    });

    final session = ref.watch(rideSessionProvider);
    final profile = ref.watch(profileProvider);
    final recent = session.mostUsedDestinations;
    final mode = session.mode ?? RideMode.motorcycle;
    final canCompare =
        _pickup.text.trim().length > 2 && _dropoff.text.trim().length > 2;
    final showPickupSuggestions =
        _activeField == _RouteField.pickup &&
        (_pickupSuggestions.isNotEmpty ||
            _pickupSearching ||
            _pickupSearchedEmpty);
    final showDropoffSuggestions =
        _activeField == _RouteField.dropoff &&
        (_dropoffSuggestions.isNotEmpty ||
            _dropoffSearching ||
            _dropoffSearchedEmpty);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(top: -60, right: -40, child: _Halo(260, 0.07)),
          Positioned(bottom: 80, left: -60, child: _Halo(200, 0.04)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.marginMobile,
                    ShellPageHeader.topInset,
                    AppSpacing.marginMobile,
                    0,
                  ),
                  child: SizedBox(
                    height: ShellPageHeader.rowHeight,
                    child: Row(
                      children: [
                        _BackButton(onTap: () => Navigator.pop(context)),
                        const SizedBox(width: 12),
                        Text(
                          'Set Route',
                          style: ShellPageHeader.titleStyle(context),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLime.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.primaryLime.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Text(
                            mode.homeCardTitle,
                            style: AppTextStyles.textTheme.bodySmall?.copyWith(
                              color: AppColors.primaryLime,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    child: StaggeredEntrance(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LocationInputCard(
                          pickupController: _pickup,
                          dropoffController: _dropoff,
                          pickupFocus: _pickupFocus,
                          dropoffFocus: _dropoffFocus,
                          pickupSuggestions: _pickupSuggestions,
                          dropoffSuggestions: _dropoffSuggestions,
                          pickupSearching: _pickupSearching,
                          dropoffSearching: _dropoffSearching,
                          showPickupSuggestions: showPickupSuggestions,
                          showDropoffSuggestions: showDropoffSuggestions,
                          pickupNoResults: _pickupSearchedEmpty,
                          dropoffNoResults: _dropoffSearchedEmpty,
                          onPickupChanged: (v) =>
                              _scheduleSearch(pickup: true, query: v),
                          onDropoffChanged: (v) =>
                              _scheduleSearch(pickup: false, query: v),
                          onPickupSuggestion: _selectPickup,
                          onDropoffSuggestion: _selectDropoff,
                          onPickupMap: () => _openMap(MapPinField.pickup),
                          onDropoffMap: () => _openMap(MapPinField.dropoff),
                          onClearPickup: () =>
                              _clearPickupField(restoreCurrentLocation: true),
                          onClearDropoff: () => _clearDropoffField(),
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _ShortcutChip(
                                icon: Icons.navigation,
                                label: _locatingPickup
                                    ? 'Locating...'
                                    : 'Use Current Location',
                                highlighted: true,
                                onTap: _useCurrentLocation,
                              ),
                              const SizedBox(width: 8),
                              if (profile.homeLocation != null)
                                _ShortcutChip(
                                  icon: Icons.home_outlined,
                                  label: 'Home',
                                  onTap: () => _selectPlaceForFocusedField(
                                    profile.homeLocation!,
                                  ),
                                ),
                              if (profile.homeLocation != null &&
                                  profile.workLocation != null)
                                const SizedBox(width: 8),
                              if (profile.workLocation != null)
                                _ShortcutChip(
                                  icon: Icons.work_outline,
                                  label: 'Work',
                                  onTap: () => _selectPlaceForFocusedField(
                                    profile.workLocation!,
                                  ),
                                ),
                              for (final custom in profile.customPlaces) ...[
                                const SizedBox(width: 8),
                                _ShortcutChip(
                                  icon: Icons.place_outlined,
                                  label: custom.location.name,
                                  onTap: () => _selectPlaceForFocusedField(
                                    custom.location,
                                  ),
                                ),
                              ],
                              const SizedBox(width: 8),
                              _ShortcutChip(
                                icon: Icons.add,
                                label: 'Add Saved',
                                onTap: () =>
                                    SavedPlaceDialogs.showAddSavedChooser(
                                      context,
                                      ref,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _PaymentMethodSelector(
                          selected: session.paymentMethod,
                          onChanged: (method) => ref
                              .read(rideSessionProvider.notifier)
                              .setPaymentMethod(method),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 10,
                              color: AppColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'RECENT',
                              style: AppTextStyles.textTheme.labelSmall
                                  ?.copyWith(
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (recent.isEmpty)
                          Text(
                            'No recent destinations yet. Compare a ride to build your list.',
                            style: AppTextStyles.textTheme.bodySmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          )
                        else
                          ...recent
                              .take(5)
                              .map(
                                (loc) => _RecentTile(
                                  label: loc.name,
                                  onTap: () => _selectPlaceForFocusedField(loc),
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
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: canCompare
                  ? () async {
                      final ok = await _ensureRouteCoordinates();
                      if (!ok || !context.mounted) return;
                      Navigator.pushNamed(context, AppRoutes.searching);
                    }
                  : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: canCompare
                    ? AppColors.primaryLime
                    : AppColors.warmCard,
                foregroundColor: canCompare
                    ? AppColors.onPrimaryLime
                    : const Color(0xFF555555),
                disabledBackgroundColor: AppColors.warmCard,
                disabledForegroundColor: const Color(0xFF555555),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Compare Rides',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodSelector extends StatelessWidget {
  const _PaymentMethodSelector({
    required this.selected,
    required this.onChanged,
  });

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Pay with',
          style: AppTextStyles.textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        _methodPill(PaymentMethod.cash, Icons.payments_outlined),
        const SizedBox(width: 6),
        _methodPill(PaymentMethod.card, Icons.credit_card),
      ],
    );
  }

  Widget _methodPill(PaymentMethod method, IconData icon) {
    final active = selected == method;
    return Material(
      color: active
          ? AppColors.primaryLime.withValues(alpha: 0.16)
          : AppColors.warmCard,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: () => onChanged(method),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? AppColors.primaryLime.withValues(alpha: 0.38)
                  : AppColors.warmBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: active
                    ? AppColors.primaryLime
                    : AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Text(
                method.displayName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: active
                      ? AppColors.primaryLime
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warmCard,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 36,
          height: 36,
          child: Icon(Icons.arrow_back, size: 18),
        ),
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo(this.size, this.alpha);
  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              AppColors.primaryLime.withValues(alpha: alpha),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  const _ShortcutChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted
          ? AppColors.primaryLime.withValues(alpha: 0.1)
          : AppColors.warmCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: highlighted
                  ? AppColors.primaryLime.withValues(alpha: 0.25)
                  : AppColors.warmBorder,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 12,
                  color: highlighted
                      ? AppColors.primaryLime
                      : AppColors.onSurface,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: highlighted
                        ? AppColors.primaryLime
                        : AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.location_on_outlined,
                size: 11,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
