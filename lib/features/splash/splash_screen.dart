import 'package:flutter/material.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/shared/widgets/background/rydar_ambient_background.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';
import 'package:rydar/shared/widgets/rydar_logo_mark.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  void _goToPermissions() {
    Navigator.pushReplacementNamed(context, AppRoutes.locationPermission);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C0A),
      body: RydarAmbientBackground(
        style: AmbientBackgroundStyle.splash,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 11,
                child: StaggeredEntrance(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48),
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryLime.withValues(
                              alpha: 0.35,
                            ),
                            blurRadius: 48,
                          ),
                          BoxShadow(
                            color: AppColors.primaryLime.withValues(
                              alpha: 0.12,
                            ),
                            blurRadius: 96,
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: const RydarLogoMark(
                        size: 88,
                        borderRadius: 24,
                        showBackground: false,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'RYDAR',
                      style: AppTextStyles.textTheme.displayLarge?.copyWith(
                        color: AppColors.onSurface,
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.6,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'SMART RIDE COMPARISON',
                      style: AppTextStyles.textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 2.2,
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
              Expanded(
                flex: 10,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Container(
                      width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0E100E).withValues(alpha: 0.82),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        border: Border(
                          top: BorderSide(
                            color: AppColors.primaryLime.withValues(alpha: 0.12),
                          ),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.marginMobile,
                          24,
                          AppSpacing.marginMobile,
                          AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 24,
                          ),
                          child: StaggeredEntrance(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: AppTextStyles.textTheme.headlineMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    fontSize: constraints.maxHeight < 220
                                        ? 24
                                        : 28,
                                    height: 1.2,
                                    color: AppColors.onSurface,
                                  ),
                                  children: const [
                                    TextSpan(text: 'Compare rides with\n'),
                                    TextSpan(
                                      text: 'confidence',
                                      style: TextStyle(
                                        color: AppColors.primaryLime,
                                      ),
                                    ),
                                    TextSpan(text: '.'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'See Angkas, JoyRide, and Move It fares side by side before you open any provider app.',
                                style: AppTextStyles.textTheme.bodyMedium
                                    ?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontSize: 14,
                                  height: 1.55,
                                ),
                              ),
                              SizedBox(
                                height: constraints.maxHeight < 220 ? 16 : 28,
                              ),
                              FilledButton(
                                onPressed: _goToPermissions,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(54),
                                  backgroundColor: AppColors.primaryLime,
                                  foregroundColor: AppColors.onPrimaryLime,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  'Get Started',
                                  style: AppTextStyles.textTheme.labelLarge
                                      ?.copyWith(
                                    color: AppColors.onPrimaryLime,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextButton(
                                onPressed: _goToPermissions,
                                child: Text(
                                  'I already have an account',
                                  style: AppTextStyles.textTheme.labelLarge
                                      ?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
