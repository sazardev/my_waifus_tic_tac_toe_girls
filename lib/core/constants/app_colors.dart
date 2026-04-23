import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFFF8FAB);
  static const Color primaryDark = Color(0xFFE0607A);
  static const Color primaryLight = Color(0xFFFFD6E0);
  static const Color secondary = Color(0xFFB39DDB);
  static const Color accent = Color(0xFFFF6B9D);

  // Backgrounds
  static const Color bgDark = Color(0xFF1A0A15);
  static const Color bgMedium = Color(0xFF2D1022);
  static const Color bgLight = Color(0xFFFFF0F5);
  static const Color surface = Color(0xFFFFEBF2);
  static const Color cardBg = Color(0xFFFFF5F8);

  // Text
  static const Color textDark = Color(0xFF3D0C20);
  static const Color textMedium = Color(0xFF7D3551);
  static const Color textLight = Color(0xFFB87090);
  static const Color textOnDark = Color(0xFFFFF0F5);

  // Coins
  static const Color gold = Color(0xFFFFD700);
  static const Color goldDark = Color(0xFFC8A000);

  // Status
  static const Color success = Color(0xFF66C7A5);
  static const Color danger = Color(0xFFFF6B6B);
  static const Color locked = Color(0xFF9E9E9E);

  // Gradients
  static const Gradient mainGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2D1022), Color(0xFF1A0A15), Color(0xFF0D0520)],
  );

  static const Gradient pinkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFF8FAB), Color(0xFFFF4D77)],
  );

  static const Gradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x33FF8FAB), Color(0x1AFF4D77)],
  );
}

bool isTablet(BuildContext context) =>
    MediaQuery.of(context).size.shortestSide >= 600;

double responsiveValue(BuildContext context, {required double mobile, required double tablet}) =>
    isTablet(context) ? tablet : mobile;

