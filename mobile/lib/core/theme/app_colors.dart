import 'package:flutter/material.dart';

/// Design Tokens & Color Palette
/// Synchronized with web styles (tokens.css, theme-light.css, theme-dark.css).
abstract final class AppColors {
  AppColors._();

  // ===============================
  // 1. BRAND PALETTE (#19C37D)
  // ===============================
  static const Color brand50           = Color(0xFFEDFCF4);
  static const Color brand100          = Color(0xFFD4F7E5);
  static const Color brand200          = Color(0xFFABEDD0);
  static const Color brand300          = Color(0xFF74DDB3);
  static const Color brand400          = Color(0xFF3EC492);
  static const Color brand500          = Color(0xFF19C37D); // Primary Brand Token
  static const Color brand600          = Color(0xFF0EA365); // Brand Hover
  static const Color brand700          = Color(0xFF0D8152); // Brand Active
  static const Color brand800          = Color(0xFF0F6643);
  static const Color brand900          = Color(0xFF0E5438);
  static const Color brand950          = Color(0xFF052F20);

  static const Color brandPrimary      = brand500;
  static const Color brandPrimaryHover = brand600;
  static const Color brandPrimaryActive= brand700;
  static const Color brandPrimarySoft  = brand50;
  static const Color brandSoftBorder   = brand200;
  static const Color brandRing         = Color(0x3819C37D); // rgba(25, 195, 125, 0.22)

  // ===============================
  // 2. PURE BASES & NEUTRALS (Zinc Scale)
  // ===============================
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color pureBlack = Color(0xFF000000);

  static const Color n0   = pureWhite;
  static const Color n50  = Color(0xFFFAFAFA);
  static const Color n100 = Color(0xFFF4F4F5);
  static const Color n200 = Color(0xFFE4E4E7);
  static const Color n300 = Color(0xFFD4D4D8);
  static const Color n400 = Color(0xFFA1A1AA);
  static const Color n500 = Color(0xFF71717A);
  static const Color n600 = Color(0xFF52525B);
  static const Color n700 = Color(0xFF3F3F46);
  static const Color n800 = Color(0xFF27272A);
  static const Color n900 = Color(0xFF18181B);
  static const Color n950 = Color(0xFF09090B);

  // ===============================
  // 3. STATUS PRIMITIVES
  // ===============================
  static const Color successPrimary = brand500;
  static const Color successSoft    = brand50;
  static const Color errorPrimary   = Color(0xFFEF4444);
  static const Color errorSoft      = Color(0xFFFEF2F2);
  static const Color warningPrimary = Color(0xFFF59E0B);
  static const Color warningSoft    = Color(0xFFFFFBEB);
  static const Color infoPrimary    = Color(0xFF3B82F6);
  static const Color infoSoft       = Color(0xFFEFF6FF);

  // ===============================
  // 4. DARK MODE PALETTE (True OLED Black Canvas)
  // ===============================
  static const Color surfaceCanvasDark  = pureBlack;          // #000000 True OLED Black
  static const Color surfaceSubtleDark  = Color(0xFF0C0C0E);  // #0c0c0e
  static const Color surfaceMutedDark   = Color(0xFF16161A);  // #16161a
  static const Color surfaceCardDark    = Color(0xFF121214);  // #121214
  static const Color surfaceOverlayDark = Color(0xFF1C1C20);  // #1c1c20

  static const Color borderSubtleDark   = Color(0xFF1E1E24);  // #1e1e24
  static const Color borderDefaultDark  = Color(0xFF27272E);  // #27272e
  static const Color borderStrongDark   = Color(0xFF383842);  // #383842

  // Aliases for dark mode surfaces
  static const Color chaosBlack  = surfaceCanvasDark;
  static const Color darkShell   = surfaceCardDark;
  static const Color darkMatte   = surfaceMutedDark;
  static const Color darkStroke  = borderDefaultDark;

  // Brand palette reference constants for accent use
  static const Color kuroGreen       = Color(0xFF152A1C);
  static const Color wineBottleGreen = Color(0xFF294833);
  static const Color cactus          = Color(0xFF596E56);
  static const Color oatmeal         = Color(0xFFC8C1B1);
  static const Color sage            = Color(0xFF8FA98B);

  // ===============================
  // 5. SEMANTIC THEME TOKENS
  // ===============================
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Backgrounds & Surfaces
  static Color bgPrimary(BuildContext context) =>
      isDark(context) ? surfaceCanvasDark : pureWhite;
  static Color bgSecondary(BuildContext context) =>
      isDark(context) ? surfaceSubtleDark : n50;
  static Color bgTertiary(BuildContext context) =>
      isDark(context) ? surfaceMutedDark : n100;
  static Color surfaceCard(BuildContext context) =>
      isDark(context) ? surfaceCardDark : pureWhite;
  static Color surfaceOverlay(BuildContext context) =>
      isDark(context) ? surfaceOverlayDark : pureWhite;

  // Text Hierarchy
  static Color textPrimary(BuildContext context) =>
      isDark(context) ? pureWhite : pureBlack;
  static Color textSecondary(BuildContext context) =>
      isDark(context) ? n400 : n600;
  static Color textTertiary(BuildContext context) =>
      isDark(context) ? n500 : n500;
  static Color textFaint(BuildContext context) =>
      isDark(context) ? n600 : n400;

  // Borders
  static Color borderPrimary(BuildContext context) =>
      isDark(context) ? borderDefaultDark : n200;
  static Color borderSecondary(BuildContext context) =>
      isDark(context) ? borderSubtleDark : n100;

  // Actions
  static Color actionPrimary(BuildContext context) => brandPrimary;
  static Color actionPrimaryHover(BuildContext context) =>
      isDark(context) ? brand400 : brand600;
  static Color actionPrimarySoft(BuildContext context) =>
      isDark(context) ? const Color(0x1F19C37D) : brand50;

  // ===============================
  // 6. GRADIENTS
  // ===============================
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brand500, brand400],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brand500, brand600],
  );

  static const LinearGradient darkBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brand950, n950],
  );

  // ===============================
  // 7. LEGACY ALIASES (Backward Compatibility)
  // ===============================
  static const Color lightBackground = pureWhite;
  static const Color darkBackground  = surfaceCanvasDark;

  static const Color lightSurface = pureWhite;
  static const Color darkSurface  = surfaceCardDark;

  static const Color lightPrimary = brandPrimary;
  static const Color darkPrimary  = brandPrimary;

  static const Color lightHeading = pureBlack;
  static const Color darkHeading  = pureWhite;

  static const Color lightBody   = n600;
  static const Color darkBody    = n400;

  static const Color lightSubtle = n400;
  static const Color darkSubtle  = n500;

  static const Color lightBorder = n200;
  static const Color darkBorder  = borderDefaultDark;

  static const Color bgDarkSecondary = surfaceCardDark;
  static const Color bgDarkPrimary   = surfaceCanvasDark;

  static const Color statusError   = errorPrimary;
  static const Color statusWarning = warningPrimary;
  static const Color statusSuccess = successPrimary;
  static const Color statusInfo    = infoPrimary;

  static const Color lightGreen = brandPrimary;

  static const Color brandHeading = n900;
  static const Color brandBody    = n600;
  static const Color brandSubtle  = n400;

  static const Color white       = pureWhite;
  static const Color black       = n950;
  static const Color transparent = Colors.transparent;

  static const Color brandLight = brand50;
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

  static const Color error   = errorPrimary;
  static const Color success = successPrimary;
  static const Color warning = warningPrimary;
  static const Color info    = infoPrimary;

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
