import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

/// App Theme Data (Light & Dark)
/// Synchronized with web styles (theme-light.css, theme-dark.css).
abstract final class AppTheme {
  AppTheme._();

  // ===============================
  // LIGHT THEME
  // ===============================
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.pureWhite,
    fontFamily: GoogleFonts.inter().fontFamily,
    colorScheme: const ColorScheme.light(
      primary: AppColors.brandPrimary,
      surface: AppColors.pureWhite,
      error: AppColors.errorPrimary,
      onPrimary: AppColors.pureWhite,
      onSurface: AppColors.pureBlack,
      secondary: AppColors.brand600,
    ),
    textTheme: TextTheme(
      headlineLarge: AppTextStyles.h1,
      headlineMedium: AppTextStyles.h2,
      titleLarge: AppTextStyles.h3,
      titleMedium: AppTextStyles.h4,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      bodySmall: AppTextStyles.bodySmall,
      labelLarge: AppTextStyles.label,
    ),
    dividerColor: AppColors.n200,
    dividerTheme: const DividerThemeData(
      color: AppColors.n200,
      thickness: 1,
      space: 1,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.pureWhite,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppColors.n200, width: 1),
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.pureWhite,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.n200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.n200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.brandPrimary, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.n500, fontSize: 14),
      hintStyle: const TextStyle(color: AppColors.n400, fontSize: 14),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.pureWhite,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: const IconThemeData(color: AppColors.pureBlack),
      titleTextStyle: GoogleFonts.outfit(
        color: AppColors.pureBlack,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
  );

  // ===============================
  // DARK THEME (True OLED Black Canvas)
  // ===============================
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.surfaceCanvasDark, // #000000 True OLED Black
    fontFamily: GoogleFonts.inter().fontFamily,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.brandPrimary,
      surface: AppColors.surfaceCardDark, // #121214
      error: AppColors.errorPrimary,
      onPrimary: AppColors.pureWhite,
      onSurface: AppColors.pureWhite,
      secondary: AppColors.brand400,
    ),
    textTheme: TextTheme(
      headlineLarge: AppTextStyles.h1.copyWith(color: AppColors.pureWhite),
      headlineMedium: AppTextStyles.h2.copyWith(color: AppColors.pureWhite),
      titleLarge: AppTextStyles.h3.copyWith(color: AppColors.pureWhite),
      titleMedium: AppTextStyles.h4.copyWith(color: AppColors.pureWhite),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(color: AppColors.pureWhite),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(color: AppColors.n400),
      bodySmall: AppTextStyles.bodySmall.copyWith(color: AppColors.n500),
      labelLarge: AppTextStyles.label.copyWith(color: AppColors.n400),
    ),
    dividerColor: AppColors.borderDefaultDark,
    dividerTheme: const DividerThemeData(
      color: AppColors.borderDefaultDark,
      thickness: 1,
      space: 1,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surfaceCardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppColors.borderDefaultDark, width: 1),
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceCardDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderDefaultDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderDefaultDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.brandPrimary, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.n400, fontSize: 14),
      hintStyle: const TextStyle(color: AppColors.n500, fontSize: 14),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surfaceCanvasDark,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: const IconThemeData(color: AppColors.pureWhite),
      titleTextStyle: GoogleFonts.outfit(
        color: AppColors.pureWhite,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
  );
}
