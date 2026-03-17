import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  // ===============================
  // NEW PALETTE CONSTANTS
  // ===============================
  static const Color creamedAvocado = Color(0xFF6D824D);
  static const Color basilGreen = Color(0xFF4F642B);
  static const Color ceylanite = Color(0xFF374A1E);
  static const Color darkestForest = Color(0xFF253416);
  static const Color midnightPines = Color(0xFF151F0C);
  static const Color whitent = Color(0xFF080B03);

  // ===============================
  // LIGHT MODE
  // ===============================
  static const Color lightBackground = Colors.white;
  static const Color lightSurface = Colors.white; 
  static const Color lightPrimary = darkestForest; // #253416
  static const Color lightSecondary = basilGreen;
  static const Color lightHeading = Color(0xFF1F2421);
  static const Color lightBody = Color(0xFF4B524C);
  static const Color lightSubtle = Color(0xFF8A918C);
  static const Color lightBorder = Color(0xFFE0E4E0);

  // ===============================
  // DARK MODE
  // ===============================
  static const Color darkBackground = whitent; // #080B03
  static const Color darkSurface = midnightPines; 
  static const Color darkPrimary = creamedAvocado; // #6D824D
  static const Color darkSecondary = ceylanite;
  static const Color darkHeading = Color(0xFFE8ECE8);
  static const Color darkBody = Color(0xFFB7BDB7);
  static const Color darkSubtle = Color(0xFF7A817B);
  static const Color darkBorder = Color(0xFF2C332E);

  // ===============================
  // Brand & States
  // ===============================
  static const Color brandOlive = darkestForest;
  static const Color lightGreen = creamedAvocado;

  static const Color success = Color(0xFF6F9F6F);
  static const Color error = Color(0xFFB76E6E);
  static const Color warning = Color(0xFFB89B5E);

  // ===============================
  // Legacy Aliases (DO NOT REMOVE - Used in UI)
  // ===============================
  static const Color textPrimary = darkHeading; 
  static const Color textSecondary = lightSubtle; 
  static const Color bgDarkPrimary = whitent; 
  static const Color bgDarkSecondary = midnightPines; 
  static const Color primaryBlue = Color(0xFF4A90E2); 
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
    colors: [creamedAvocado, darkestForest],
  );
}
