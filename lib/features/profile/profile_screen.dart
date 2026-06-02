import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/state/profile_state.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final notifier = ref.read(profileProvider.notifier);

    return Stack(
      children: [
        Positioned(
          top: -60,
          right: -40,
          child: _Halo(size: 280, alpha: 0.07),
        ),
        Positioned(
          bottom: 100,
          left: -60,
          child: _Halo(size: 220, alpha: 0.04),
        ),
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            if (onBack != null) ...[
              TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Back'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onSurfaceVariant,
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              'Profile',
              style: AppTextStyles.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _AccountCard(profile: profile, onToggleLogin: notifier.toggleLogin),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'SAVED PLACES',
              style: AppTextStyles.textTheme.labelSmall?.copyWith(
                letterSpacing: 1.3,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _SavedPlaceCard(
              title: 'Home',
              icon: Icons.home_outlined,
              location: profile.homeLocation,
              onEdit: () => _editLocation(context, profile.homeLocation, notifier.updateHome),
            ),
            const SizedBox(height: AppSpacing.sm),
            _SavedPlaceCard(
              title: 'Work',
              icon: Icons.work_outline,
              location: profile.workLocation,
              onEdit: () => _editLocation(context, profile.workLocation, notifier.updateWork),
            ),
            const SizedBox(height: AppSpacing.lg),
            _AppInfoCard(),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLime,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.change_history_rounded,
                    size: 12,
                    color: AppColors.onPrimaryLime,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'RYDAR · Smart Ride Comparison',
                  style: AppTextStyles.textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _editLocation(
    BuildContext context,
    LocationPoint current,
    ValueChanged<LocationPoint> onSave,
  ) async {
    final nameCtrl = TextEditingController(text: current.name);
    final addrCtrl = TextEditingController(text: current.address);
    final result = await showDialog<LocationPoint>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.warmCard,
        title: const Text('Edit saved place'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: AppSpacing.sm),
            TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'Address')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.pop(
                context,
                current.copyWith(name: nameCtrl.text.trim(), address: addrCtrl.text.trim()),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) onSave(result);
  }
}

class _SavedPlaceCard extends StatelessWidget {
  const _SavedPlaceCard({
    required this.title,
    required this.icon,
    required this.location,
    required this.onEdit,
  });

  final String title;
  final IconData icon;
  final LocationPoint location;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 16, color: AppColors.onSurface),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: AppTextStyles.textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  location.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 16),
            color: AppColors.onSurfaceVariant,
            splashRadius: 18,
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.profile, required this.onToggleLogin});

  final ProfileState profile;
  final VoidCallback onToggleLogin;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.07)),
      ),
      child: profile.isLoggedIn
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primaryLime.withValues(alpha: 0.15),
                        child: Text(
                          profile.userName.substring(0, 1).toUpperCase(),
                          style: AppTextStyles.textTheme.titleLarge?.copyWith(
                            color: AppColors.primaryLime,
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.userName,
                              style: AppTextStyles.textTheme.labelLarge?.copyWith(fontSize: 16),
                            ),
                            Text(
                              profile.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.textTheme.labelSmall?.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLime.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Verified',
                                style: AppTextStyles.textTheme.labelSmall?.copyWith(
                                  color: AppColors.primaryLime,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _AccountAction(label: 'Ride History'),
                _AccountAction(label: 'Notifications'),
                TextButton.icon(
                  onPressed: onToggleLogin,
                  icon: const Icon(Icons.logout, size: 16, color: Color(0xFFFF5050)),
                  label: const Text('Sign Out'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFFF5050),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                    alignment: Alignment.centerLeft,
                  ),
                ),
              ],
            )
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_outline, size: 28, color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Not signed in', style: AppTextStyles.textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Sign in to save your trips and preferences',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: onToggleLogin,
                    icon: const Icon(Icons.login, size: 16),
                    label: const Text('Sign In'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryLime,
                      foregroundColor: AppColors.onPrimaryLime,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _AccountAction extends StatelessWidget {
  const _AccountAction({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color.fromRGBO(255, 220, 120, 0.07)),
        ),
      ),
      child: ListTile(
        title: Text(label, style: AppTextStyles.textTheme.bodySmall),
        trailing: const Icon(Icons.chevron_right, size: 16, color: AppColors.onSurfaceVariant),
      ),
    );
  }
}

class _AppInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const rows = [
      ('App Version', '1.0.0-beta'),
      ('Terms of Service', null),
      ('Privacy Policy', null),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.07)),
      ),
      child: Column(
        children: [
          for (final row in rows)
            Container(
              decoration: BoxDecoration(
                border: row == rows.last
                    ? null
                    : const Border(
                        bottom: BorderSide(color: Color.fromRGBO(255, 220, 120, 0.07)),
                      ),
              ),
              child: ListTile(
                title: Text(row.$1, style: AppTextStyles.textTheme.bodySmall),
                trailing: row.$2 != null
                    ? Text(
                        row.$2!,
                        style: AppTextStyles.textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      )
                    : const Icon(Icons.chevron_right, size: 16, color: AppColors.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.size, required this.alpha});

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
