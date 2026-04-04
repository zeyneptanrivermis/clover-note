import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightBackground,
    fontFamily: GoogleFonts.inter().fontFamily,
    colorScheme: ColorScheme.light(
      primary: AppColors.lightPrimary,
      surface: AppColors.lightSurface,
      error: AppColors.statusError,
      onPrimary: AppColors.white,
      onSurface: AppColors.lightHeading,
      secondary: AppColors.brandPrimary,
    ),
    textTheme: GoogleFonts.interTextTheme(
      const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.lightHeading,
          fontWeight: FontWeight.bold,
          fontSize: 32,
        ),
        headlineMedium: TextStyle(
          color: AppColors.lightHeading,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
        titleLarge: TextStyle(
          color: AppColors.lightHeading,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
        bodyLarge: TextStyle(
          color: AppColors.lightBody,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: AppColors.lightBody,
          fontSize: 14,
        ),
        labelLarge: TextStyle(
          color: AppColors.lightSubtle,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    dividerColor: AppColors.lightBorder,
    cardTheme: CardThemeData(
      color: AppColors.lightSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppColors.lightBorder, width: 1),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.lightPrimary),
      ),
      labelStyle: const TextStyle(color: AppColors.lightSubtle, fontSize: 14),
      hintStyle: const TextStyle(color: AppColors.lightSubtle, fontSize: 14),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.lightBackground,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.lightHeading),
      titleTextStyle: GoogleFonts.inter(
        color: AppColors.lightHeading,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,
    fontFamily: GoogleFonts.inter().fontFamily,
    colorScheme: ColorScheme.dark(
      primary: AppColors.darkPrimary,
      surface: AppColors.darkSurface,
      error: AppColors.statusError,
      onPrimary: AppColors.white,
      onSurface: AppColors.darkHeading,
      secondary: AppColors.brandPrimary,
    ),
    textTheme: GoogleFonts.interTextTheme(
      const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.darkHeading,
          fontWeight: FontWeight.bold,
          fontSize: 32,
        ),
        headlineMedium: TextStyle(
          color: AppColors.darkHeading,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
        titleLarge: TextStyle(
          color: AppColors.darkHeading,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
        bodyLarge: TextStyle(
          color: AppColors.darkBody,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: AppColors.darkBody,
          fontSize: 14,
        ),
        labelLarge: TextStyle(
          color: AppColors.darkSubtle,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    dividerColor: AppColors.darkBorder,
    cardTheme: CardThemeData(
      color: AppColors.darkSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppColors.darkBorder, width: 1),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.darkBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.darkPrimary),
      ),
      labelStyle: const TextStyle(color: AppColors.darkSubtle, fontSize: 14),
      hintStyle: const TextStyle(color: AppColors.darkSubtle, fontSize: 14),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkBackground,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.darkHeading),
      titleTextStyle: GoogleFonts.inter(
        color: AppColors.darkHeading,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}










