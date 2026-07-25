import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/shared/widgets/place_suggestions_list.dart';

/// Figma RouteInput card — borderless fields inside warm card.
class LocationInputCard extends StatelessWidget {
  const LocationInputCard({
    super.key,
    required this.pickupController,
    required this.dropoffController,
    this.pickupFocus,
    this.dropoffFocus,
    this.onPickupChanged,
    this.onDropoffChanged,
    this.onPickupMap,
    this.onDropoffMap,
    this.onClearPickup,
    this.onClearDropoff,
    this.pickupSuggestions = const [],
    this.dropoffSuggestions = const [],
    this.pickupSearching = false,
    this.dropoffSearching = false,
    this.onPickupSuggestion,
    this.onDropoffSuggestion,
    this.showPickupSuggestions = false,
    this.showDropoffSuggestions = false,
    this.pickupNoResults = false,
    this.dropoffNoResults = false,
  });

  final TextEditingController pickupController;
  final TextEditingController dropoffController;
  final FocusNode? pickupFocus;
  final FocusNode? dropoffFocus;
  final ValueChanged<String>? onPickupChanged;
  final ValueChanged<String>? onDropoffChanged;
  final VoidCallback? onPickupMap;
  final VoidCallback? onDropoffMap;
  final VoidCallback? onClearPickup;
  final VoidCallback? onClearDropoff;
  final List<LocationPoint> pickupSuggestions;
  final List<LocationPoint> dropoffSuggestions;
  final bool pickupSearching;
  final bool dropoffSearching;
  final ValueChanged<LocationPoint>? onPickupSuggestion;
  final ValueChanged<LocationPoint>? onDropoffSuggestion;
  final bool showPickupSuggestions;
  final bool showDropoffSuggestions;
  final bool pickupNoResults;
  final bool dropoffNoResults;

  static const _warmBorder = AppColors.warmBorder;
  static const _lime = AppColors.primaryLime;
  static const _dropoff = AppColors.dangerRed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _warmBorder),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              _RouteRow(
                dot: _PickupDot(),
                controller: pickupController,
                focusNode: pickupFocus,
                hint: 'Where from?',
                accent: _lime,
                mapBg: _lime.withValues(alpha: 0.12),
                mapBorder: _lime.withValues(alpha: 0.22),
                onChanged: onPickupChanged,
                onMap: onPickupMap,
                onClear: onClearPickup,
                showBottomBorder: pickupSuggestions.isEmpty && !pickupSearching,
              ),
              if (showPickupSuggestions)
                PlaceSuggestionsList(
                  suggestions: pickupSuggestions,
                  loading: pickupSearching,
                  showNoResults: pickupNoResults,
                  onSelect: onPickupSuggestion ?? (_) {},
                ),
              _RouteRow(
                dot: const Icon(Icons.location_on, size: 13, color: _dropoff),
                controller: dropoffController,
                focusNode: dropoffFocus,
                hint: 'Where to?',
                accent: _dropoff,
                mapBg: _dropoff.withValues(alpha: 0.12),
                mapBorder: _dropoff.withValues(alpha: 0.25),
                onChanged: onDropoffChanged,
                onMap: onDropoffMap,
                onClear: onClearDropoff,
                showBottomBorder: false,
              ),
              if (showDropoffSuggestions)
                PlaceSuggestionsList(
                  suggestions: dropoffSuggestions,
                  loading: dropoffSearching,
                  showNoResults: dropoffNoResults,
                  onSelect: onDropoffSuggestion ?? (_) {},
                ),
            ],
          ),
          Positioned(
            left: 22,
            top: 52,
            child: IgnorePointer(
              child: Column(
                children: [
                  for (final c in [
                    _lime,
                    const Color(0xFFB8E030),
                    const Color(0xFFD4A020),
                    const Color(0xFFE86040),
                    _dropoff,
                  ])
                    Container(
                      width: 3,
                      height: 3,
                      margin: const EdgeInsets.only(bottom: 3.5),
                      decoration: BoxDecoration(
                        color: c.withValues(alpha: 0.75),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickupDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: LocationInputCard._lime,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: LocationInputCard._lime.withValues(alpha: 0.53),
            blurRadius: 6,
          ),
        ],
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({
    required this.dot,
    required this.controller,
    this.focusNode,
    required this.hint,
    required this.accent,
    required this.mapBg,
    required this.mapBorder,
    this.onChanged,
    this.onMap,
    this.onClear,
    required this.showBottomBorder,
  });

  final Widget dot;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final Color accent;
  final Color mapBg;
  final Color mapBorder;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onMap;
  final VoidCallback? onClear;
  final bool showBottomBorder;

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: showBottomBorder
            ? const Border(
                bottom: BorderSide(color: AppColors.warmBorder),
              )
            : null,
      ),
      child: Row(
        children: [
          dot,
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              style: AppTextStyles.textTheme.bodyMedium,
              cursorColor: accent,
              spellCheckConfiguration: SpellCheckConfiguration.disabled(),
              decoration: InputDecoration(
                hintText: hint,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintStyle: AppTextStyles.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          if (hasText && onClear != null) ...[
            _ClearButton(onTap: onClear!),
            const SizedBox(width: 6),
          ],
          _SetOnMapButton(
            accent: accent,
            background: mapBg,
            border: mapBorder,
            onTap: onMap,
          ),
        ],
      ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 32,
          height: 32,
          child: Icon(Icons.close, size: 13, color: AppColors.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _SetOnMapButton extends StatelessWidget {
  const _SetOnMapButton({
    required this.accent,
    required this.background,
    required this.border,
    this.onTap,
  });

  final Color accent;
  final Color background;
  final Color border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
          ),
          child: Icon(Icons.map_outlined, size: 16, color: accent),
        ),
      ),
    );
  }
}
