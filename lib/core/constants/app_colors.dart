import 'package:flutter/material.dart';

/// App color palette based on design system
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF8BA888); // Salbeigrün
  static const Color primaryLight = Color(0xFFA8C4A5);
  static const Color primaryDark = Color(0xFF6E8A6B);

  // Secondary Colors
  static const Color secondary = Color(0xFFE8DCC4); // Warmbeige
  static const Color secondaryLight = Color(0xFFF5EFE0);
  static const Color secondaryDark = Color(0xFFD4C9A8);

  // Accent Colors
  static const Color accent = Color(0xFFD4866A); // Terracotta
  static const Color accentLight = Color(0xFFE5A992);
  static const Color accentDark = Color(0xFFBF6F51);

  // Status Colors (Ampelsystem)
  static const Color statusGood = Color(0xFF4CAF50); // Grün: > 3 Monate
  static const Color statusWarning = Color(0xFFFFA726); // Gelb: 1-3 Monate
  static const Color statusCritical = Color(0xFFEF5350); // Rot: < 1 Monat

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color mediumGray = Color(0xFFE0E0E0);
  static const Color darkGray = Color(0xFF757575);
  static const Color almostBlack = Color(0xFF212121);
  static const Color black = Color(0xFF000000);

  // Background Colors
  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Error & Validation
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color info = Color(0xFF1976D2);
}
