import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/models/custom_saved_place.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/data/services/location_service.dart';
import 'package:rydar/data/services/place_search_service.dart';
import 'package:rydar/features/route_entry/map_picker_sheet.dart';
import 'package:rydar/shared/widgets/saved_places/new_place_card.dart';
import 'package:rydar/shared/widgets/saved_places/saved_place_dialog_theme.dart';
import 'package:rydar/shared/widgets/auth_sign_in_prompt.dart';
import 'package:rydar/shared/widgets/motion/rydar_sheet_motion.dart';
import 'package:rydar/state/profile_state.dart';

/// Add / edit saved places (Figma: Add Saved Place + Add Custom Place).
abstract final class SavedPlaceDialogs {
  static Future<void> showAddSavedChooser(BuildContext context, WidgetRef ref) async {
    final ok = await AuthSignInPrompt.offerSignIn(
      context,
      ref,
      title: 'Sign up to save places',
      message:
          'Create an account to sync Home, Work, and custom places across devices.',
    );
    if (!ok || !context.mounted) return;

    return RydarSheetMotion.showDialog<void>(
      context: context,
      builder: (ctx) => const _AddSavedPlaceDialog(),
    );
  }

  static Future<void> showCustomPlaceForm(
    BuildContext context,
    WidgetRef ref, {
    String title = 'Add Custom Place',
    String subtitle = 'Save a location you visit often',
    LocationPoint? initial,
    CustomSavedPlace? editing,
    void Function(LocationPoint location)? onSave,
  }) {
    return RydarSheetMotion.showDialog<void>(
      context: context,
      builder: (ctx) => _CustomPlaceFormDialog(
        title: title,
        subtitle: subtitle,
        initial: initial ?? editing?.location,
        onSave: (location) {
          if (onSave != null) {
            onSave(location);
          } else if (editing != null) {
            ref.read(profileProvider.notifier).updateCustomPlace(editing.id, location);
          } else {
            ref.read(profileProvider.notifier).addCustomPlace(location);
          }
        },
      ),
    );
  }

  static Future<void> _pickAndUpdatePreset(
    BuildContext context,
    WidgetRef ref, {
    required bool isHome,
  }) async {
    final picked = await MapPickerSheet.show(context, field: MapPinField.savedPlace);
    if (picked == null || !context.mounted) return;
    final location = picked.copyWith(
      name: isHome ? 'Home' : 'Work',
      address: picked.address,
    );
    if (isHome) {
      ref.read(profileProvider.notifier).updateHome(location);
    } else {
      ref.read(profileProvider.notifier).updateWork(location);
    }
  }

  static Future<void> _pickAndUpdateCustom(
    BuildContext context,
    WidgetRef ref,
    CustomSavedPlace place,
  ) async {
    final picked = await MapPickerSheet.show(context, field: MapPinField.savedPlace);
    if (picked == null || !context.mounted) return;
    ref.read(profileProvider.notifier).updateCustomPlace(
      place.id,
      place.location.copyWith(
        address: picked.address,
        latitude: picked.latitude,
        longitude: picked.longitude,
      ),
    );
  }

  static Future<bool> _confirmDeleteCustom(BuildContext context, CustomSavedPlace place) {
    return RydarSheetMotion.showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.warmCard,
        title: const Text('Remove place?'),
        content: Text('Delete "${place.location.name}" from your saved places?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF5050)),
            child: const Text('Remove'),
          ),
        ],
      ),
    ).then((v) => v ?? false);
  }

  static Future<LocationPoint?> pickFromMapForForm(BuildContext context) {
    return MapPickerSheet.show(context, field: MapPinField.savedPlace);
  }
}

/// Reads [profileProvider] — same list as Set Route chips + Profile tab.
class _AddSavedPlaceDialog extends ConsumerWidget {
  const _AddSavedPlaceDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final notifier = ref.read(profileProvider.notifier);

    return Dialog(
      backgroundColor: AppColors.warmCard,
      shape: SavedPlaceDialogTheme.dialogShape,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SavedPlaceDialogTheme.dialogHeader(
                title: 'Add Saved Place',
                subtitle: 'Choose a place to save',
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ChooserRow(
                        icon: Icons.home_outlined,
                        title: 'Home',
                        subtitle: profile.homeLocation?.address.isNotEmpty == true
                            ? profile.homeLocation!.address
                            : 'Not set',
                        onTap: () async {
                          Navigator.pop(context);
                          await SavedPlaceDialogs.showCustomPlaceForm(
                            context,
                            ref,
                            title: profile.homeLocation == null
                                ? 'Set Home'
                                : 'Update Home',
                            subtitle: 'Save your home address',
                            initial: profile.homeLocation?.copyWith(name: 'Home'),
                            onSave: (loc) =>
                                notifier.updateHome(loc.copyWith(name: 'Home')),
                          );
                        },
                        onMap: () async {
                          Navigator.pop(context);
                          await SavedPlaceDialogs._pickAndUpdatePreset(
                            context,
                            ref,
                            isHome: true,
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      _ChooserRow(
                        icon: Icons.work_outline,
                        title: 'Work',
                        subtitle: profile.workLocation?.address.isNotEmpty == true
                            ? profile.workLocation!.address
                            : 'Not set',
                        onTap: () async {
                          Navigator.pop(context);
                          await SavedPlaceDialogs.showCustomPlaceForm(
                            context,
                            ref,
                            title: profile.workLocation == null
                                ? 'Set Work'
                                : 'Update Work',
                            subtitle: 'Save your work address',
                            initial: profile.workLocation?.copyWith(name: 'Work'),
                            onSave: (loc) =>
                                notifier.updateWork(loc.copyWith(name: 'Work')),
                          );
                        },
                        onMap: () async {
                          Navigator.pop(context);
                          await SavedPlaceDialogs._pickAndUpdatePreset(
                            context,
                            ref,
                            isHome: false,
                          );
                        },
                      ),
                      if (profile.customPlaces.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'CUSTOM PLACES',
                          style: AppTextStyles.textTheme.labelSmall?.copyWith(
                            letterSpacing: 1.2,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final place in profile.customPlaces) ...[
                          _ChooserRow(
                            icon: Icons.place_outlined,
                            title: place.location.name,
                            subtitle: place.location.address,
                            onTap: () async {
                              Navigator.pop(context);
                              await SavedPlaceDialogs.showCustomPlaceForm(
                                context,
                                ref,
                                title: 'Edit Place',
                                subtitle: 'Update this saved location',
                                editing: place,
                              );
                            },
                            onMap: () => SavedPlaceDialogs._pickAndUpdateCustom(
                              context,
                              ref,
                              place,
                            ),
                            onDelete: () async {
                              final ok = await SavedPlaceDialogs._confirmDeleteCustom(
                                context,
                                place,
                              );
                              if (ok) notifier.removeCustomPlace(place.id);
                            },
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                      const SizedBox(height: 4),
                      NewPlaceCard(
                        onTap: () async {
                          Navigator.pop(context);
                          await SavedPlaceDialogs.showCustomPlaceForm(context, ref);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  backgroundColor: SavedPlaceDialogTheme.fieldFill,
                  foregroundColor: AppColors.onSurfaceVariant,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(SavedPlaceDialogTheme.fieldRadius),
                    side: const BorderSide(color: SavedPlaceDialogTheme.fieldBorder),
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChooserRow extends StatelessWidget {
  const _ChooserRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.onMap,
    this.onDelete,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback? onMap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            color: SavedPlaceDialogTheme.fieldFill,
            borderRadius: BorderRadius.circular(SavedPlaceDialogTheme.fieldRadius),
            border: Border.all(color: SavedPlaceDialogTheme.fieldBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: AppColors.onSurface),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.textTheme.labelLarge,
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onMap != null)
                  IconButton(
                    onPressed: onMap,
                    icon: const Icon(Icons.map_outlined, size: 18),
                    color: AppColors.primaryLime,
                    splashRadius: 18,
                  ),
                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    color: const Color(0xFFFF5050),
                    splashRadius: 18,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomPlaceFormDialog extends StatefulWidget {
  const _CustomPlaceFormDialog({
    required this.title,
    required this.subtitle,
    required this.onSave,
    this.initial,
  });

  final String title;
  final String subtitle;
  final LocationPoint? initial;
  final ValueChanged<LocationPoint> onSave;

  @override
  State<_CustomPlaceFormDialog> createState() => _CustomPlaceFormDialogState();
}

class _CustomPlaceFormDialogState extends State<_CustomPlaceFormDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addrCtrl;
  final _placeSearch = PlaceSearchService();
  final _locationService = LocationService();
  double? _lat;
  double? _lng;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _nameCtrl = TextEditingController(text: i?.name ?? '');
    _addrCtrl = TextEditingController(text: i?.address ?? '');
    _lat = i?.latitude;
    _lng = i?.longitude;
    _nameCtrl.addListener(_onChanged);
    _addrCtrl.addListener(_onChanged);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addrCtrl.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  bool get _canSave {
    final name = _nameCtrl.text.trim();
    final addr = _addrCtrl.text.trim();
    return name.length >= 2 && addr.length >= 3;
  }

  Future<void> _openMap() async {
    final picked = await SavedPlaceDialogs.pickFromMapForForm(context);
    if (picked == null || !mounted) return;
    setState(() {
      _addrCtrl.text = picked.address;
      _lat = picked.latitude;
      _lng = picked.longitude;
      if (_nameCtrl.text.trim().isEmpty) {
        _nameCtrl.text = picked.name;
      }
    });
  }

  Future<void> _submit() async {
    if (!_canSave || _saving) return;
    setState(() => _saving = true);

    var lat = _lat;
    var lng = _lng;
    if (lat == null || lng == null) {
      final addr = _addrCtrl.text.trim();
      final results = await _placeSearch.search(addr);
      if (results.isNotEmpty) {
        lat = results.first.latitude;
        lng = results.first.longitude;
      } else {
        try {
          final here = await _locationService.currentLocation();
          lat = here.latitude;
          lng = here.longitude;
        } catch (_) {
          if (!mounted) return;
          setState(() => _saving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Use the map pin to set a location, or allow location access.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
      }
    }

    if (!mounted) return;
    widget.onSave(
      LocationPoint(
        name: _nameCtrl.text.trim(),
        address: _addrCtrl.text.trim(),
        latitude: lat,
        longitude: lng,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.warmCard,
      shape: SavedPlaceDialogTheme.dialogShape,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SavedPlaceDialogTheme.dialogHeader(
              title: widget.title,
              subtitle: widget.subtitle,
            ),
            SavedPlaceDialogTheme.sectionLabel('PLACE NAME'),
            const SizedBox(height: 8),
            TextField(
              controller: _nameCtrl,
              style: AppTextStyles.textTheme.bodySmall,
              decoration: SavedPlaceDialogTheme.field(
                hint: "e.g., Gym, Mom's House, Favorite Cafe",
              ),
            ),
            const SizedBox(height: 16),
            SavedPlaceDialogTheme.sectionLabel('ADDRESS'),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _addrCtrl,
                    style: AppTextStyles.textTheme.bodySmall,
                    decoration: SavedPlaceDialogTheme.field(
                      hint: 'Type address or use map',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SavedPlaceDialogTheme.mapPinButton(onTap: _openMap),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _canSave && !_saving ? _submit : null,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check, size: 18),
              label: const Text('Save Place'),
              style: SavedPlaceDialogTheme.saveButtonStyle(enabled: _canSave),
            ),
          ],
        ),
      ),
    );
  }
}
