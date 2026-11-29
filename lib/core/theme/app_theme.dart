import 'package:flutter/material.dart';

class AppColors {
  static const Color amaMaroon = Color(0xFF7E102C);
  static const Color amaMaroonLight = Color(0xFFF4E4E8);
  static const Color scaffoldBg = Color(0xFFF0F2F5);
  static const Color virtualBlue = Color(0xFF1976D2);
  static const Color successGreen = Color(0xFF2E7D32);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.amaMaroon,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.amaMaroon,
        primary: AppColors.amaMaroon,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.scaffoldBg,
    );
  }
}