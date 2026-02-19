import 'package:flutter/material.dart';

/// NoteShare Dark Mode Color Palette
/// Centralized color definitions for the entire application.
/// DO NOT use raw hex values outside this file.

abstract final class AppColors {
  AppColors._();

  // ===============================
  // BACKGROUND
  // ===============================

  /// Main application background (#0F172A)
  static const Color bgDarkPrimary = Color(0xFF0F172A);

  /// Cards, modals, input fields (#1E293B)
  static const Color bgDarkSecondary = Color(0xFF1E293B);

  // ===============================
  // BRAND COLORS
  // ===============================

  /// Primary brand blue (#3B82F6)
  static const Color primaryBlue = Color(0xFF3B82F6);

  /// Accent purple (AI features, premium) (#8B5CF6)
  static const Color accentPurple = Color(0xFF8B5CF6);

  /// Blue → Purple gradient
  static const LinearGradient brandGradient = LinearGradient(
    colors: [
      primaryBlue,
      accentPurple,
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // ===============================
  // TEXT
  // ===============================

  /// Main text color (#F8FAFC)
  static const Color textPrimary = Color(0xFFF8FAFC);

  /// Secondary / helper text (#94A3B8)
  static const Color textSecondary = Color(0xFF94A3B8);

  // ===============================
  // BORDERS
  // ===============================

  /// Divider & border color (#334155)
  static const Color borderColor = Color(0xFF334155);

  // ===============================
  // STATUS COLORS
  // ===============================

  /// Success state (#10B981)
  static const Color statusSuccess = Color(0xFF10B981);

  /// Error state (#EF4444)
  static const Color statusError = Color(0xFFEF4444);

  /// Warning state (#F59E0B)
  static const Color statusWarning = Color(0xFFF59E0B);
}
