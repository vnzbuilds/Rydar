import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/features/auth/supabase_login_sheet.dart';
import 'package:rydar/state/auth_state.dart';

/// Prompts logged-out users to sign in before cloud-backed data is saved.
abstract final class AuthSignInPrompt {
  static bool isLoggedIn(Ref ref) {
    if (!ref.read(supabaseReadyProvider)) return false;
    return ref.read(authUserProvider).valueOrNull != null;
  }

  static bool isLoggedInWidget(WidgetRef ref) {
    if (!ref.read(supabaseReadyProvider)) return false;
    return ref.read(authUserProvider).valueOrNull != null;
  }

  static Widget accountCard({
    required BuildContext context,
    required String title,
    required String message,
    String actionLabel = 'Sign in',
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryLime.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryLime.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTextStyles.textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(
            message,
            style: AppTextStyles.textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () => SupabaseLoginSheet.show(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryLime,
                foregroundColor: AppColors.onPrimaryLime,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }

  static Widget historyBanner(BuildContext context, WidgetRef ref) {
    if (isLoggedInWidget(ref) || !ref.read(supabaseReadyProvider)) {
      return const SizedBox.shrink();
    }
    return accountCard(
      context: context,
      title: 'Sign in to back up ride history',
      message:
          'Ride activity is saved on this device. Sign in to sync it across devices.',
    );
  }
}
