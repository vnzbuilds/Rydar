import 'package:flutter/material.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';

enum RydarNavItem { home, history, profile }

/// Bottom nav: lime circle behind active icon, muted inactive.
class RydarBottomNav extends StatelessWidget {
  const RydarBottomNav({
    super.key,
    required this.current,
    required this.onTap,
  });

  final RydarNavItem current;
  final ValueChanged<RydarNavItem> onTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 12 + bottomInset),
      child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.warmCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color.fromRGBO(255, 220, 120, 0.07),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavButton(
                icon: Icons.home_rounded,
                semanticLabel: 'Home',
                active: current == RydarNavItem.home,
                onTap: () => onTap(RydarNavItem.home),
              ),
              _NavButton(
                icon: Icons.history,
                semanticLabel: 'History',
                active: current == RydarNavItem.history,
                onTap: () => onTap(RydarNavItem.history),
              ),
              _NavButton(
                icon: Icons.person_outline,
                semanticLabel: 'Profile',
                active: current == RydarNavItem.profile,
                onTap: () => onTap(RydarNavItem.profile),
              ),
            ],
          ),
        ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.semanticLabel,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      selected: active,
      child: Tooltip(
        message: semanticLabel,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? AppColors.primaryLime : Colors.transparent,
              ),
              child: Icon(
                icon,
                size: active ? 18 : 20,
                color: active
                    ? AppColors.onPrimaryLime
                    : const Color(0xFF666666),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
