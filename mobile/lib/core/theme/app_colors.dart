import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  // ===============================
  // LIGHT MODE – Soft Minimal
  // ===============================
  static const Color lightBackground = Color(0xFFF4F6F4); // warm soft white
  static const Color lightSurface = Color(0xFFEDEFEA); // subtle grey surface
  static const Color lightPrimary = Color(0xFF1C352D); // primary green
  static const Color lightSecondary = Color(0xFF9AA39A); // muted sage-grey
  static const Color lightHeading = Color(0xFF1F2421); // charcoal grey
  static const Color lightBody = Color(0xFF4B524C); // medium muted grey
  static const Color lightSubtle = Color(0xFF8A918C); // soft grey
  static const Color lightBorder = Color(0xFFD6DBD6); // light border grey

  // ===============================
  // DARK MODE – Soft Charcoal
  // ===============================
  static const Color darkBackground = Color(0xFF161A17); // soft charcoal
  static const Color darkSurface = Color(0xFF161A17); // elevated dark
  static const Color darkPrimary = Color(0xFFA6B28B); // dark green for contrast
  static const Color darkSecondary = Color(0xFF5F6A63); // muted green-grey
  static const Color darkHeading = Color(0xFFE8ECE8); // soft off-white
  static const Color darkBody = Color(0xFFB7BDB7); // light grey text
  static const Color darkSubtle = Color(0xFF7A817B); // subdued grey
  static const Color darkBorder = Color(0xFF2C332E); // subtle border

  // ===============================
  // Brand & States (Softened)
  // ===============================
  static const Color brandOlive = Color(0xFF1C352D);
  static const Color lightGreen = Color(0xFFA6B28B);

  static const Color success = Color(0xFF6F9F6F); // toned-down green
  static const Color error = Color(0xFFB76E6E); // muted red
  static const Color warning = Color(0xFFB89B5E); // soft amber

  // ===============================
  // Common / Legacy Getters (Fixing Errors)
  // ===============================
  static const Color textPrimary = Color(0xFFE8ECE8); // darkHeading
  static const Color textSecondary = Color(0xFF8A918C); // lightSubtle
  static const Color bgDarkPrimary = Color(0xFF161A17); // darkBackground
  static const Color bgDarkSecondary = Color(0xFF161A17); // darkSurface
  static const Color primaryBlue = Color(0xFF4A90E2); // Standard blue
  static const Color accentPurple = Colors.purple;

  // Status Aliases
  static const Color statusError = error;
  static const Color statusWarning = warning;
  static const Color statusSuccess = success;

  // ===============================
  // Legacy / Optional Gradient
  // ===============================
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkPrimary, Color(0xFF1C352D)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [darkBackground, Color(0xFF101312)],
  );
}
