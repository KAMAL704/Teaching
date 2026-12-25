import 'package:flutter/material.dart';

/// Brand palette for Smart Coaching.
/// Navy blue primary, violet secondary, clean neutral surfaces.
class AppColors {
  const AppColors._();

  // Brand
  static const Color navy = Color(0xFF0F294A);
  static const Color navyLight = Color(0xFF1D4373);
  static const Color navyDark = Color(0xFF081A30);
  static const Color violet = Color(0xFF6C5CE7);
  static const Color violetSoft = Color(0xFFEDE9FE);

  // Role accent colors to visually distinguish each dashboard
  static const Color studentAccent = Color(0xFF0EA5E9); // Sky Blue
  static const Color teacherAccent = Color(0xFF6C5CE7); // Violet
  static const Color adminAccent = Color(0xFF0F294A); // Deep Navy

  // Semantic
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // Light surfaces
  static const Color lightBackground = Color(0xFFF6F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF2F8);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0A1220);
  static const Color darkSurface = Color(0xFF111C2F);
  static const Color darkSurfaceVariant = Color(0xFF19263D);
  static const Color darkBorder = Color(0xFF24344D);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
}

