import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

/// Geometry, Radii, Shadows and Spacing Tokens
/// Synchronized with web styles (tokens.css, theme-light.css, theme-dark.css).
abstract final class ThemeTokens {
  ThemeTokens._();

  // ===============================
  // 1. SPACING SCALE
  // ===============================
  static const double s2  = 2.0;
  static const double s4  = 4.0;
  static const double s8  = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;

  // ===============================
  // 2. RADIUS GEOMETRY SCALE
  // ===============================
  static const double rXs   = 4.0;
  static const double rSm   = 8.0;
  static const double rMd   = 12.0;
  static const double rLg   = 16.0;
  static const double rXl   = 20.0;
  static const double r2Xl  = 24.0;
  static const double rFull = 9999.0;

  // Aliases for backward compatibility
  static const double r4  = rXs;
  static const double r8  = rSm;
  static const double r12 = rMd;
  static const double r16 = rLg;
  static const double r20 = rXl;
  static const double r24 = r2Xl;

  static final BorderRadius borderRadiusXs   = BorderRadius.circular(rXs);
  static final BorderRadius borderRadiusSm   = BorderRadius.circular(rSm);
  static final BorderRadius borderRadiusMd   = BorderRadius.circular(rMd);
  static final BorderRadius borderRadiusLg   = BorderRadius.circular(rLg);
  static final BorderRadius borderRadiusXl   = BorderRadius.circular(rXl);
  static final BorderRadius borderRadius2Xl  = BorderRadius.circular(r2Xl);
  static final BorderRadius borderRadiusFull = BorderRadius.circular(rFull);

  // Legacy aliases
  static BorderRadius get borderRadiusS => borderRadiusXs;
  static BorderRadius get borderRadiusM => borderRadiusSm;
  static BorderRadius get borderRadiusL => borderRadiusMd;
  static BorderRadius get borderRadiusXL => borderRadiusLg;

  // ===============================
  // 3. ANIMATION DURATIONS
  // ===============================
  static const Duration durationFast   = Duration(milliseconds: 120);
  static const Duration durationNormal = Duration(milliseconds: 200);
  static const Duration durationSlow   = Duration(milliseconds: 300);
  static const Curve easeSpring        = Cubic(0.16, 1.0, 0.3, 1.0);

  // ===============================
  // 4. SHADOW SCALES (Web Matched)
  // ===============================
  static const List<BoxShadow> shadowXs = [
    BoxShadow(
      color: Color(0x0A000000), // rgba(0, 0, 0, 0.04)
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> shadowSm = [
    BoxShadow(
      color: Color(0x0F000000), // rgba(0, 0, 0, 0.06)
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x0A000000), // rgba(0, 0, 0, 0.04)
      blurRadius: 2,
      offset: Offset(0, 1),
      spreadRadius: -1,
    ),
  ];

  static const List<BoxShadow> shadowMd = [
    BoxShadow(
      color: Color(0x12000000), // rgba(0, 0, 0, 0.07)
      blurRadius: 6,
      offset: Offset(0, 4),
      spreadRadius: -1,
    ),
    BoxShadow(
      color: Color(0x0A000000), // rgba(0, 0, 0, 0.04)
      blurRadius: 4,
      offset: Offset(0, 2),
      spreadRadius: -2,
    ),
  ];

  static const List<BoxShadow> shadowLg = [
    BoxShadow(
      color: Color(0x14000000), // rgba(0, 0, 0, 0.08)
      blurRadius: 15,
      offset: Offset(0, 10),
      spreadRadius: -3,
    ),
    BoxShadow(
      color: Color(0x08000000), // rgba(0, 0, 0, 0.03)
      blurRadius: 6,
      offset: Offset(0, 4),
      spreadRadius: -4,
    ),
  ];

  static const List<BoxShadow> shadowBrand = [
    BoxShadow(
      color: Color(0x3819C37D), // rgba(25, 195, 125, 0.22)
      blurRadius: 14,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> shadowBrandLg = [
    BoxShadow(
      color: Color(0x5219C37D), // rgba(25, 195, 125, 0.32)
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}
