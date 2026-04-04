import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class ThemeTokens {
  ThemeTokens._();

  // Spacing
  static const double s2 = 2.0;
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;

  // Border Radius
  static const double r4 = 4.0;
  static const double r8 = 8.0;
  static const double r12 = 12.0;
  static const double r16 = 16.0;
  static const double r20 = 20.0;
  static const double r24 = 24.0;
  static const double rFull = 999.0;

  static BorderRadius borderRadiusS = BorderRadius.circular(r4);
  static BorderRadius borderRadiusM = BorderRadius.circular(r8);
  static BorderRadius borderRadiusL = BorderRadius.circular(12.0);
  static BorderRadius borderRadiusXL = BorderRadius.circular(16.0);
  static BorderRadius borderRadiusFull = BorderRadius.circular(rFull);

  // Shadows
  static List<BoxShadow> shadowSm = [
    BoxShadow(
      color: AppColors.black.withOpacity(0.05),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> shadowMd = [
    BoxShadow(
      color: AppColors.black.withOpacity(0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> shadowLg = [
    BoxShadow(
      color: AppColors.black.withOpacity(0.12),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}










