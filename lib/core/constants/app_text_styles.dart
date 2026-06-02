import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rydar/core/constants/app_colors.dart';

abstract final class AppTextStyles {
  static TextTheme textTheme = TextTheme(
    displayLarge: GoogleFonts.inter(
      fontSize: 58,
      fontWeight: FontWeight.w900,
      height: 1,
      letterSpacing: -0.02,
      color: AppColors.onSurface,
    ),
    displaySmall: GoogleFonts.inter(
      fontSize: 32,
      fontWeight: FontWeight.w900,
      height: 1.15,
      letterSpacing: -0.02,
      color: AppColors.onSurface,
    ),
    headlineLarge: GoogleFonts.inter(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      height: 40 / 32,
      letterSpacing: -0.01,
      color: AppColors.onSurface,
    ),
    headlineMedium: GoogleFonts.inter(
      fontSize: 20,
      fontWeight: FontWeight.w800,
      height: 1.2,
      color: AppColors.white,
    ),
    titleLarge: GoogleFonts.inter(
      fontSize: 28,
      fontWeight: FontWeight.w800,
      height: 36 / 28,
      color: AppColors.onSurface,
    ),
    titleMedium: GoogleFonts.inter(
      fontSize: 17,
      fontWeight: FontWeight.w900,
      height: 1.2,
      letterSpacing: -0.02,
      color: AppColors.onSurface,
    ),
    bodyLarge: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w400,
      height: 28 / 18,
      color: AppColors.onSurface,
    ),
    bodyMedium: GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 24 / 16,
      color: AppColors.onSurface,
    ),
    bodySmall: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: AppColors.onSurfaceVariant,
    ),
    labelLarge: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 20 / 14,
      letterSpacing: 0.01,
      color: AppColors.onSurface,
    ),
    labelMedium: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 16 / 12,
      letterSpacing: 0.02,
      color: AppColors.onSurfaceVariant,
    ),
    labelSmall: GoogleFonts.inter(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      height: 1.2,
      letterSpacing: 0.12,
      color: AppColors.onSurfaceVariant,
    ),
  );

  static TextStyle priceDisplay = GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 24 / 20,
    letterSpacing: -0.01,
    color: AppColors.onSurface,
  );

  static TextStyle sectionLabel = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.08,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle brandLogo = GoogleFonts.inter(
    fontSize: 56,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.03,
    color: AppColors.onSurface,
  );
}
