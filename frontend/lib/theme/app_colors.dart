import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF5FBAB6);
  static const Color gradientStart = Color(0xFF4AA9A7);
  static const Color gradientEnd = Color(0xFF6CCDC8);
  static const Color fadedPrimaryBackground = Color(0xFFE6F5F4);
  static const Color pageBackground = Color(0xFFF4FBFA);
  static const Color cardBackground = Colors.white;

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

