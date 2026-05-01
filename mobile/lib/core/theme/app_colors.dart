import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  // ===============================
  // 1. RAW COLORS (Direct Static Const)
  // ===============================

  // Brand  — muted forest green, replaces the garish #22C55E
  static const Color brandPrimary      = Color(0xFF5E9E74);
  static const Color brandPrimaryHover = Color(0xFF4D8861);
  static const Color brandPrimarySoft  = Color(0xFFE8F5EE);

  // Neutral
  static const Color n0   = Color(0xFFFFFFFF);
  static const Color n50  = Color(0xFFF9FAFB);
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

  // Success / Error / Warning
  static const Color successPrimary = Color(0xFF22C55E);
  static const Color successSoft    = Color(0xFFDCFCE7);
  static const Color errorPrimary   = Color(0xFFEF4444);
  static const Color errorSoft      = Color(0xFFFEE2E2);
  static const Color warningPrimary = Color(0xFFF59E0B);
  static const Color warningSoft    = Color(0xFFFEF3C7);

  // ===============================
  // 2. DARK MODE PALETTE
  // ===============================
  //
  // Rule: background=chaosBlack, card=darkShell, text=white, accent=brandPrimary.
  // Named greens below are brand palette constants — available for explicit use
  // but NOT used broadly as text or border colors.
  //
  //   chaosBlack  #0F1110  → page background
  //   darkShell   #181B1A  → card / sheet surface (grayish, distinct from bg)
  //   darkMatte   #1F2322  → elevated surface
  //   darkStroke  #272C2A  → border / divider (neutral gray)
  //
  // Brand palette reference constants (accent use only):
  //   kuroGreen   #152A1C  → subtle green bg for selected/active states
  //   wineBottleGreen #294833
  //   cactus      #596E56
  //   oatmeal     #C8C1B1
  //   sage        #8FA98B

  static const Color chaosBlack      = Color(0xFF0F1110);
  static const Color darkShell       = Color(0xFF181B1A);
  static const Color darkMatte       = Color(0xFF1F2322);
  static const Color darkStroke      = Color(0xFF272C2A);

  // Brand palette reference constants
  static const Color kuroGreen       = Color(0xFF152A1C);
  static const Color wineBottleGreen = Color(0xFF294833);
  static const Color cactus          = Color(0xFF596E56);
  static const Color oatmeal         = Color(0xFFC8C1B1);
  static const Color sage            = Color(0xFF8FA98B);

  // ===============================
  // 3. SEMANTIC THEME TOKENS
  // ===============================
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Backgrounds
  static Color bgPrimary(BuildContext context) =>
      isDark(context) ? chaosBlack : n0;
  static Color bgSecondary(BuildContext context) =>
      isDark(context) ? darkShell : n50;
  static Color bgTertiary(BuildContext context) =>
      isDark(context) ? darkMatte : n100;

  // Text — dark mode: everything white
  static Color textPrimary(BuildContext context) =>
      isDark(context) ? n0 : n900;
  static Color textSecondary(BuildContext context) =>
      isDark(context) ? n0 : n600;
  static Color textTertiary(BuildContext context) =>
      isDark(context) ? n0 : n400;

  // Borders — neutral gray only
  static Color borderPrimary(BuildContext context) =>
      isDark(context) ? darkStroke : n200;
  static Color borderSecondary(BuildContext context) =>
      isDark(context) ? darkShell : n100;

  // Actions — brandPrimary is the one green
  static Color actionPrimary(BuildContext context) => brandPrimary;
  static Color actionPrimaryHover(BuildContext context) =>
      isDark(context) ? brandPrimaryHover : brandPrimaryHover;
  // Soft green bg for selected/active chips — very subtle, still uses a green tint
  static Color actionPrimarySoft(BuildContext context) =>
      isDark(context) ? kuroGreen : brandPrimarySoft;

  // ===============================
  // 4. GRADIENTS
  // ===============================
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5E9E74), Color(0xFF6FAF87)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5E9E74), Color(0xFF4D8861)],
  );

  // ===============================
  // 5. LEGACY ALIASES (Backward Compatibility)
  //    Cards/surfaces → neutral near-black (darkShell).
  //    Green palette constants available for explicit accent use.
  // ===============================
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color darkBackground  = chaosBlack;

  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color darkSurface  = darkShell;       // near-black, not green

  static const Color lightPrimary = brandPrimary;
  static const Color darkPrimary  = brandPrimary;

  static const Color lightHeading = Color(0xFF111827);
  static const Color darkHeading  = n0;

  static const Color lightBody   = Color(0xFF4B5563);
  static const Color darkBody    = n0;

  static const Color lightSubtle = Color(0xFF9CA3AF);
  static const Color darkSubtle  = n0;

  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color darkBorder  = darkStroke;

  static const Color bgDarkSecondary = darkShell;
  static const Color bgDarkPrimary   = chaosBlack;

  static const Color statusError   = errorPrimary;
  static const Color statusWarning = warningPrimary;
  static const Color statusSuccess = successPrimary;

  static const Color lightGreen = brandPrimary;

  // Semantic Aliases
  static const Color brandHeading = n900;
  static const Color brandBody    = n600;
  static const Color brandSubtle  = n400;

  // Final Abstracted Utilities
  static const Color white       = n0;
  static const Color black       = n950;
  static const Color transparent = Colors.transparent;

  // Additional Semantic Aliases
  static const Color brandLight = Color(0xFFF1F5FF);
  static const Color grey50  = n50;
  static const Color grey100 = n100;
  static const Color grey200 = n200;
  static const Color grey300 = n300;
  static const Color grey400 = n400;
  static const Color grey500 = n500;
  static const Color grey600 = n600;
  static const Color grey700 = n700;
  static const Color grey800 = n800;
  static const Color grey900 = n900;

  // Error / Success / Warning short-form
  static const Color error   = errorPrimary;
  static const Color success = successPrimary;
  static const Color warning = warningPrimary;

  // Opacity Variants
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
