import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF8B2332);
  static const Color primaryDark = Color(0xFF6B1825);
  static const Color accent = Color(0xFFE63946);

  // Background Colors
  static const Color background = Color(0xFF1A0E13);
  static const Color backgroundLight = Color(0xFF371C28);
  static const Color cardBackground = Color(0xFF3D2B33);

  // Text Colors
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textGray = Color(0xFFB0B0B0);
  static const Color textDark = Color(0xFF666666);

  // Input Colors
  static const Color inputBackground = Color(0xFF2D1B23);
  static const Color inputBorder = Color(0xFF4D3B43);
  static const Color inputFocused = Color(0xFF8B2332);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE63946);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF29B6F6);

  // Social Login Colors
  static const Color facebook = Color(0xFF1877F2);
  static const Color google = Color(0xFFFFFFFF);
  static const Color apple = Color(0xFF000000);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF8B2332),
      Color(0xFF1A0E13),
    ],

  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF5D1D22), // Dark reddish
      Color(0xFF121212), // Almost black
    ],
    stops: [0.2, 0.9],
  );
}