import 'package:flutter/material.dart';
import 'package:rydar/app/routes.dart';
import 'package:rydar/core/constants/app_colors.dart';
import 'package:rydar/core/constants/app_spacing.dart';
import 'package:rydar/core/constants/app_text_styles.dart';
import 'package:rydar/shared/widgets/motion/staggered_entrance.dart';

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
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _PerspectiveGridPainter()),
          ),
          Positioned(
            top: -100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 440,
                height: 440,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryLime.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                    stops: const [0, 0.58],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 340,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryLime.withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                    stops: const [0, 0.65],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 4),
                StaggeredEntrance(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLime,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryLime.withValues(
                              alpha: 0.30,
                            ),
                            blurRadius: 48,
                          ),
                          BoxShadow(
                            color: AppColors.primaryLime.withValues(
                              alpha: 0.10,
                            ),
                            blurRadius: 96,
                          ),
                        ],
                      ),
                      child: const Center(child: _BrandGlyph()),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'RYDAR',
                      style: AppTextStyles.textTheme.displayLarge?.copyWith(
                        color: AppColors.onSurface,
                        fontSize: 58,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.8,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'SMART RIDE COMPARISON',
                      style: AppTextStyles.textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 2.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Container(
                      width: 40,
                      height: 1.5,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLime.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      width: 235,
                      child: Text(
                        'Compare rides across all providers.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 14.5,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(flex: 3),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.marginMobile,
                  ),
                  child: StaggeredEntrance(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton(
                        onPressed: _goToPermissions,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(58),
                          backgroundColor: AppColors.primaryLime,
                          foregroundColor: AppColors.onPrimaryLime,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Get Started',
                          style:
                              AppTextStyles.textTheme.labelLarge?.copyWith(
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
                          style: AppTextStyles.textTheme.labelLarge?.copyWith(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma Make splash perspective grid.
class _PerspectiveGridPainter extends CustomPainter {
  const _PerspectiveGridPainter();

  static const _offsets = [-160.0, -96.0, -40.0, 0.0, 40.0, 96.0, 160.0];
  static const _horizontals = [340.0, 420.0, 500.0, 580.0, 660.0, 740.0];

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 375;
    final sy = size.height / 820;

    final radial = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1;
    for (final offset in _offsets) {
      canvas.drawLine(
        Offset((187 + offset) * sx, 820 * sy),
        Offset((187 + offset * 0.1) * sx, 220 * sy),
        radial,
      );
    }

    final horizontal = Paint()
      ..color = Colors.white.withValues(alpha: 0.025)
      ..strokeWidth = 1;
    for (final y in _horizontals) {
      canvas.drawLine(
        Offset(0, y * sy),
        Offset(size.width, y * sy),
        horizontal,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BrandGlyph extends StatelessWidget {
  const _BrandGlyph();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: const Size(46, 46), painter: _BrandGlyphPainter());
  }
}

class _BrandGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = AppColors.onPrimaryLime;
    final triangle = Path()
      ..moveTo(size.width * 0.16, size.height * 0.80)
      ..lineTo(size.width * 0.43, size.height * 0.23)
      ..lineTo(size.width * 0.64, size.height * 0.61)
      ..lineTo(size.width * 0.77, size.height * 0.41)
      ..lineTo(size.width * 0.89, size.height * 0.80)
      ..close();

    canvas.drawPath(triangle, fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
