import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  // ===============================
  // 1. RAW COLORS (Direct Static Const)
  // ===============================
  
  // Brand
  static const Color brandPrimary = Color(0xFF22C55E);
  static const Color brandPrimaryHover = Color(0xFF16A34A);
  static const Color brandPrimarySoft = Color(0xFFDCFCE7);

  // Neutral
  static const Color n0 = Color(0xFFFFFFFF);
  static const Color n50 = Color(0xFFF9FAFB);
  static const Color n100 = Color(0xFFF3F4F6);
  static const Color n200 = Color(0xFFE5E7EB);
  static const Color n300 = Color(0xFFD1D5DB);
  static const Color n400 = Color(0xFF9CA3AF);
  static const Color n500 = Color(0xFF6B7280);
  static const Color n600 = Color(0xFF4B5563);
  static const Color n700 = Color(0xFF374151);
  static const Color n800 = Color(0xFF1F2937);
  static const Color n900 = Color(0xFF111827);
  static const Color n950 = Color(0xFF0B0F0C);

  // Success
  static const Color successPrimary = Color(0xFF22C55E);
  static const Color successSoft = Color(0xFFDCFCE7);

  // Error
  static const Color errorPrimary = Color(0xFFEF4444);
  static const Color errorSoft = Color(0xFFFEE2E2);

  // Warning
  static const Color warningPrimary = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);

  // ===============================
  // 2. SEMANTIC THEME TOKENS
  // ===============================
  static bool isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  static Color bgPrimary(BuildContext context) => isDark(context) ? n950 : n0;
  static Color bgSecondary(BuildContext context) => isDark(context) ? n900 : n50;
  static Color bgTertiary(BuildContext context) => isDark(context) ? n800 : n100;

  static Color textPrimary(BuildContext context) => isDark(context) ? n0 : n900;
  static Color textSecondary(BuildContext context) => isDark(context) ? n400 : n600;
  static Color textTertiary(BuildContext context) => isDark(context) ? n500 : n400;

  static Color borderPrimary(BuildContext context) => isDark(context) ? n700 : n200;
  static Color borderSecondary(BuildContext context) => isDark(context) ? n800 : n100;

  static Color actionPrimary(BuildContext context) => brandPrimary;
  static Color actionPrimaryHover(BuildContext context) => isDark(context) ? const Color(0xFF4ADE80) : brandPrimaryHover;
  static Color actionPrimarySoft(BuildContext context) => isDark(context) ? const Color(0xFF052E16) : brandPrimarySoft;

  // ===============================
  // 3. GRADIENTS
  // ===============================
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF22C55E), Color(0xFF4ADE80)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
  );

  // ===============================
  // 4. LEGACY ALIASES (Backward Compatibility)
  // ===============================
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF0B0F0C);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color darkSurface = Color(0xFF111827);
  static const Color lightPrimary = Color(0xFF22C55E);
  static const Color darkPrimary = Color(0xFF22C55E);
  static const Color lightHeading = Color(0xFF111827);
  static const Color lightBody = Color(0xFF4B5563);
  static const Color lightSubtle = Color(0xFF9CA3AF);
  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color darkHeading = Color(0xFFFFFFFF);
  static const Color darkBody = Color(0xFF9CA3AF);
  static const Color darkSubtle = Color(0xFF6B7280);
  static const Color darkBorder = Color(0xFF374151);

  static const Color statusError = Color(0xFFEF4444);
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusSuccess = Color(0xFF22C55E);
  static const Color lightGreen = Color(0xFF22C55E); 
  static const Color bgDarkSecondary = Color(0xFF111827); 
  static const Color bgDarkPrimary = Color(0xFF0B0F0C);
  
  // Aliases previously accessed via nested objects
  static const Color error = errorPrimary;
  static const Color success = successPrimary;
  static const Color warning = warningPrimary;

  // Semantic Aliases
  static const Color brandHeading = n900;
  static const Color brandBody = n600;
  static const Color brandSubtle = n400;

  // Final Absracted Utilities
  static const Color white = n0;
  static const Color black = n950;
  static const Color transparent = Colors.transparent;

  // Additional Semantic Aliases
  static const Color brandLight = Color(0xFFF1F5FF);
  static const Color grey50 = n50;
  static const Color grey100 = n100;
  static const Color grey200 = n200;
  static const Color grey300 = n300;
  static const Color grey400 = n400;
  static const Color grey500 = n500;
  static const Color grey600 = n600;
  static const Color grey700 = n700;
  static const Color grey800 = n800;
  static const Color grey900 = n900;

  // Opacity Variants (Mappings from original Colors.whiteXX/blackXX)
  static const Color white10 = Colors.white10;
  static const Color white12 = Colors.white12;
  static const Color white24 = Colors.white24;
  static const Color white38 = Colors.white38;
  static const Color white54 = Colors.white54;
  static const Color white60 = Colors.white60;
  static const Color white70 = Colors.white70;

  static const Color black12 = Colors.black12;
  static const Color black26 = Colors.black26;
  static const Color black38 = Colors.black38;
  static const Color black45 = Colors.black45;
  static const Color black54 = Colors.black54;
  static const Color black87 = Colors.black87;
}









