import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get baseStyle =>
      GoogleFonts.inter(color: AppColors.lightHeading);

  static TextStyle get h1 => baseStyle.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static TextStyle get h2 => baseStyle.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    height: 1.2,
    letterSpacing: -0.3,
  );

  static TextStyle get h3 => baseStyle.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static TextStyle get bodyLarge => baseStyle.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.lightBody,
    height: 1.5,
  );

  static TextStyle get bodyMedium => baseStyle.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.lightBody,
    height: 1.5,
  );

  static TextStyle get bodySmall => baseStyle.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.lightSubtle,
    height: 1.5,
  );

  static TextStyle get button => baseStyle.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static TextStyle get label => baseStyle.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.lightSubtle,
  );
}









