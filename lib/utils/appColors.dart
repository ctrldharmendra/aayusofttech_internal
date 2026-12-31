import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Base & Ambient Gradient Colors
  static const Color appBarBg = Color.fromARGB(47, 233, 233, 233);
  static const Color bgDark = Color(0xFF0B1020);
  static const Color bgMidBright = Color.fromARGB(255, 255, 255, 255);
  static const Color bgMid = Color(0xFF121B33);
  static const Color orbPrimary = Color(0xFF2563EB);
  static const Color orbSecondary = Color(0xFF06B6D4);
  static const Color orbAccent = Color(0xFF6366F1);

  // Liquid Glass Surfaces & Borders
  static final Color glassFill = Colors.white.withValues(alpha: 0.10);
  static final Color glassFillStrong = Colors.white.withValues(alpha: 0.16);
  static final Color glassBorder = const Color.fromARGB(255, 218, 218, 218);
  static final Color glassHighlight = Colors.white.withValues(alpha: 0.35);

  // Text Colors
  static const Color textOnBright2 = Color.fromARGB(255, 36, 36, 36);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textOnBright = Color.fromARGB(255, 37, 37, 37);
  static const Color textMuted = Color(0xFF94A3B8);

  // Brand & Semantic Status Colors
  static const Color primary = Color(0xFF3B82F6);
  static const Color secondary = Color(0xFF22D3EE);
  static const Color success = Color(0xFF10B981);
  static const Color successBg = Color.fromARGB(255, 230, 250, 244);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerBg = Color.fromARGB(255, 255, 234, 234);
}
