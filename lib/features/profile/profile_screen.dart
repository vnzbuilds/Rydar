import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/data/models/custom_saved_place.dart';
import 'package:rydar/data/models/location_point.dart';
import 'package:rydar/features/auth/supabase_login_sheet.dart';
import 'package:rydar/shared/widgets/auth_sign_in_prompt.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/shared/widgets/saved_places/new_place_card.dart';
import 'package:rydar/shared/widgets/saved_places/saved_place_dialogs.dart';
import 'package:rydar/shared/widgets/shell_page_header.dart';
import 'package:rydar/shared/widgets/rydar_logo_mark.dart';
import 'package:rydar/state/auth_state.dart';
import 'package:rydar/state/main_shell_state.dart';
import 'package:rydar/state/profile_state.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final notifier = ref.read(profileProvider.notifier);
    final authUser = ref.watch(authUserProvider).valueOrNull;
    final supabaseReady = ref.watch(supabaseReadyProvider);
    final isLoggedIn = supabaseReady ? authUser != null : profile.isLoggedIn;
    final displayName =
        supabaseReady ? (authUser?.displayName ?? 'Rydar user') : profile.userName;
    final displayEmail =
        supabaseReady ? (authUser?.email ?? '') : profile.email;

    return Stack(
      children: [
        Positioned(top: -60, right: -40, child: _Halo(size: 280, alpha: 0.07)),
        Positioned(
          bottom: 100,
          left: -60,
          child: _Halo(size: 220, alpha: 0.04),
        ),
        SingleChildScrollView(
          padding: ShellPageHeader.scrollPadding(bottom: 24),
          child: StaggeredEntrance(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ShellPageHeader(title: 'Profile'),
              const SizedBox(height: AppSpacing.lg),
              _AccountCard(
                isLoggedIn: isLoggedIn,
                userName: displayName,
                email: displayEmail,
                supabaseReady: supabaseReady,
                onSignIn: () => SupabaseLoginSheet.show(context),
                onRideHistory: () => ref.read(mainShellTabProvider.notifier).state =
                    MainShellTab.history,
                onSignOut: () async {
                  if (supabaseReady) {
                    await ref.read(authServiceProvider).signOut();
                  } else {
                    notifier.toggleLogin();
                  }
                },
              ),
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
                onEdit: () => _editSavedPlace(
                  context,
                  ref,
                  title: profile.homeLocation == null ? 'Set Home' : 'Update Home',
                  subtitle: 'Save your home address',
                  placeLabel: 'Home',
                  initial: profile.homeLocation?.copyWith(name: 'Home'),
                  onSave: (loc) =>
                      notifier.updateHome(loc.copyWith(name: 'Home')),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _SavedPlaceCard(
                title: 'Work',
                icon: Icons.work_outline,
                location: profile.workLocation,
                onEdit: () => _editSavedPlace(
                  context,
                  ref,
                  title: profile.workLocation == null ? 'Set Work' : 'Update Work',
                  subtitle: 'Save your work address',
                  placeLabel: 'Work',
                  initial: profile.workLocation?.copyWith(name: 'Work'),
                  onSave: (loc) =>
                      notifier.updateWork(loc.copyWith(name: 'Work')),
                ),
              ),
              if (profile.customPlaces.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'CUSTOM PLACES',
                  style: AppTextStyles.textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.3,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final place in profile.customPlaces) ...[
                  _CustomPlaceCard(
                    place: place,
                    onEdit: () => SavedPlaceDialogs.showCustomPlaceForm(
                      context,
                      ref,
                      title: 'Edit Place',
                      subtitle: 'Update this saved location',
                      editing: place,
                    ),
                    onDelete: () => _confirmDelete(context, ref, place),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
              const SizedBox(height: AppSpacing.sm),
              NewPlaceCard(
                onTap: () => _addCustomPlace(context, ref),
              ),
              const SizedBox(height: AppSpacing.lg),
              _AppInfoCard(),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const RydarLogoMark(
                    size: 20,
                    borderRadius: 6,
                    showBackground: false,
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
        ),
      ],
    );
  }

  Future<void> _editSavedPlace(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String subtitle,
    required String placeLabel,
    LocationPoint? initial,
    required void Function(LocationPoint location) onSave,
  }) async {
    final ok = await AuthSignInPrompt.offerSignIn(
      context,
      ref,
      title: 'Sign up to save $placeLabel',
      message:
          'Create an account to sync $placeLabel and other saved places across devices.',
    );
    if (!ok || !context.mounted) return;
    await SavedPlaceDialogs.showCustomPlaceForm(
      context,
      ref,
      title: title,
      subtitle: subtitle,
      initial: initial,
      onSave: onSave,
    );
  }

  Future<void> _addCustomPlace(BuildContext context, WidgetRef ref) async {
    final ok = await AuthSignInPrompt.offerSignIn(
      context,
      ref,
      title: 'Sign up to save places',
      message:
          'Create an account to keep Home, Work, and custom places synced in the cloud.',
    );
    if (!ok || !context.mounted) return;
    await SavedPlaceDialogs.showCustomPlaceForm(context, ref);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CustomSavedPlace place,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.warmCard,
        title: const Text('Remove place?'),
        content: Text(
          'Delete "${place.location.name}" from your saved places?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF5050),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) {
      ref.read(profileProvider.notifier).removeCustomPlace(place.id);
    }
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
  final LocationPoint? location;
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
                  location?.address.isNotEmpty == true
                      ? location!.address
                      : 'Not set',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textTheme.bodySmall?.copyWith(
                    color: location?.address.isNotEmpty == true
                        ? null
                        : AppColors.onSurfaceVariant,
                  ),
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

class _CustomPlaceCard extends StatelessWidget {
  const _CustomPlaceCard({
    required this.place,
    required this.onEdit,
    required this.onDelete,
  });

  final CustomSavedPlace place;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
            child: const Icon(
              Icons.place_outlined,
              size: 16,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.location.name.toUpperCase(),
                  style: AppTextStyles.textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  place.location.address,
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
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 16),
            color: const Color(0xFFFF5050),
            splashRadius: 18,
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.isLoggedIn,
    required this.userName,
    required this.email,
    required this.supabaseReady,
    required this.onSignIn,
    required this.onRideHistory,
    required this.onSignOut,
  });

  final bool isLoggedIn;
  final String userName;
  final String email;
  final bool supabaseReady;
  final VoidCallback onSignIn;
  final VoidCallback onRideHistory;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color.fromRGBO(255, 220, 120, 0.07)),
      ),
      child: isLoggedIn
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primaryLime.withValues(
                          alpha: 0.15,
                        ),
                        child: Text(
                          userName.isNotEmpty
                              ? userName.substring(0, 1).toUpperCase()
                              : '?',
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
                              userName,
                              style: AppTextStyles.textTheme.labelLarge
                                  ?.copyWith(fontSize: 16),
                            ),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.textTheme.labelSmall
                                  ?.copyWith(color: AppColors.onSurfaceVariant),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLime.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Verified',
                                style: AppTextStyles.textTheme.labelSmall
                                    ?.copyWith(color: AppColors.primaryLime),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _AccountAction(label: 'Ride History', onTap: onRideHistory),
                TextButton.icon(
                  onPressed: onSignOut,
                  icon: const Icon(
                    Icons.logout,
                    size: 16,
                    color: Color(0xFFFF5050),
                  ),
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
                    child: const Icon(
                      Icons.person_outline,
                      size: 28,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Not signed in',
                    style: AppTextStyles.textTheme.labelLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    supabaseReady
                        ? 'Sign in to sync saved places and ride history'
                        : 'Sign in to save your trips and preferences',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: onSignIn,
                    icon: const Icon(Icons.login, size: 16),
                    label: const Text('Sign In'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryLime,
                      foregroundColor: AppColors.onPrimaryLime,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _AccountAction extends StatelessWidget {
  const _AccountAction({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color.fromRGBO(255, 220, 120, 0.07)),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(label, style: AppTextStyles.textTheme.bodySmall),
        trailing: const Icon(
          Icons.chevron_right,
          size: 16,
          color: AppColors.onSurfaceVariant,
        ),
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
                        bottom: BorderSide(
                          color: Color.fromRGBO(255, 220, 120, 0.07),
                        ),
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
                    : const Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: AppColors.onSurfaceVariant,
                      ),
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
