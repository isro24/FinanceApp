import 'package:flutter/material.dart';

class AppColors {
  // ------- Light Mode ------- //
  // Primary
  static const lightPrimary = Color(0xFF1976D2);
  static const primary = lightPrimary;

  // Background
  static const lightBackground = Color(0xFFF5F5F5);
  static const lightBottomBar = Colors.white;

  // Text
  static const lightText = Color(0xFF1A1A1A);
  static const lightTextPrimary = Colors.black;
  static const lightTextOnPrimary = Colors.white;

  // Icon
  static const lightIcon = Colors.black;
  static const lightIconActive = Color(0xFF1976D2);

  // Card
  static const lightCardGradientStart = Color(0xFF1976D2);
  static const lightCardGradientEnd = Color(0xFF1565C0);

  // ------- Dark Mode ------- //

  // Primary
  static const darkPrimary = Color(0xFF1E1E1E);
  static const darkFab = Color(0xFF42A5F5);

  // Background
  static const darkBackground = Color(0xFF121212);
  static const darkBottomBar = Color(0xFF1E1E1E);

  // Text
  static const darkText = Color(0xFFF5F5F5);
  static const darkTextPrimary = Colors.white;
  static const darkTextOnPrimary = Colors.white;

  // Icon
  static const darkIcon = Colors.grey;
  static const darkIconActive = Color(0xFF64B5F6);

  // Card
  static const darkCardGradientStart = Color(0xFF2C2C2C);
  static const darkCardGradientEnd = Color(0xFF1E1E1E);

  // ------- Other ------- //
  // Divider
  static const divider = Colors.grey;

  // Semantic Colors
  static const income = Color(0xFF4CAF50);
  static const expense = Color(0xFFE53935);
  static const warning = Color(0xFFFFA726);

  // Card
  static const lightCard = Colors.white;
  static const darkCard = Color(0xFF2C2C2C);

  // Budget
  static const budgetGradientStart = Color(0xFF9C27B0);
  static const budgetGradientEnd = Color(0xFF7B1FA2);
  static const successText = Color(0xFF2E7D32);
  static const splashDarkStart = Color(0xFF0F172A);
  static const splashDarkEnd = Color(0xFF1E293B);
  static const splashLightStart = Color(0xFF1E40AF);
  static const splashLightEnd = Color(0xFF3B82F6);

  // Common
  static const white = Colors.white;
  static const white70 = Colors.white70;
  static const white10 = Colors.white10;
  static const white12 = Colors.white12;
  static const black = Colors.black;
  static const black87 = Colors.black87;
  static const black12 = Colors.black12;
  static const transparent = Colors.transparent;
  static const grey = Colors.grey;
  static final lightGrey = Colors.grey.shade200;
  static final inactiveText = Colors.grey.shade600;

  // Shadows
  static Color shadow(BuildContext context) {
    return Colors.black.withAlpha(
      Theme.of(context).brightness == Brightness.dark ? 51 : 13,
    );
  }
}
