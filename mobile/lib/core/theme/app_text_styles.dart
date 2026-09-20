import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography System
/// Synchronized with web styles (typography.css).
/// Headings: Cabinet Grotesk / Outfit (-0.025em to -0.035em tight tracking, bold/extrabold)
/// Body & UI: Satoshi / Inter (clean, readable sans)
abstract final class AppTextStyles {
  AppTextStyles._();

  // Primary font builders
  static TextStyle headingFont({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.outfit(
        fontSize: fontSize,
        fontWeight: fontWeight ?? FontWeight.w700,
        color: color ?? AppColors.pureBlack,
        height: height,
        letterSpacing: letterSpacing ?? -0.025,
      );

  static TextStyle bodyFont({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight ?? FontWeight.normal,
        color: color ?? AppColors.n600,
        height: height ?? 1.5,
        letterSpacing: letterSpacing,
      );

  // Base backward-compatible style
  static TextStyle get baseStyle => bodyFont();

  // Headings Defaults (typography.css)
  static TextStyle get displayHero => headingFont(
        fontSize: 36,
        fontWeight: FontWeight.w900,
        height: 1.08,
        letterSpacing: -0.035 * 36,
      );

  static TextStyle get h1 => headingFont(
        fontSize: 32, // 2rem
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.025 * 32,
      );

  static TextStyle get h2 => headingFont(
        fontSize: 24, // 1.5rem
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.025 * 24,
      );

  static TextStyle get h3 => headingFont(
        fontSize: 20, // 1.25rem
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.02 * 20,
      );

  static TextStyle get h4 => headingFont(
        fontSize: 18, // 1.125rem
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0,
      );

  // Body & UI Scales
  static TextStyle get bodyLarge => bodyFont(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.n700,
        height: 1.5,
      );

  static TextStyle get bodyMedium => bodyFont(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: AppColors.n600,
        height: 1.5,
      );

  static TextStyle get bodySmall => bodyFont(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: AppColors.n500,
        height: 1.5,
      );

  static TextStyle get proseReading => bodyFont(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: AppColors.n600,
        height: 1.65,
        letterSpacing: -0.005 * 14,
      );

  static TextStyle get button => headingFont(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.pureWhite,
        letterSpacing: 0.2,
      );

  static TextStyle get label => bodyFont(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.n500,
      );
}
