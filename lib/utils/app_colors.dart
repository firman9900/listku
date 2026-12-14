import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1F6E3D);
  static const Color primaryDark = Color(0xFF124726);
  static const Color primaryLight = Color(0xFFE7F5EC);
  static const Color secondary = Color(0xFF34A853);
  static const Color accentMint = Color(0xFFD1FAE5);

  static const Color background = Color(0xFFF5F7F5);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF2F5F3);
  static const Color border = Color(0xFFE3EAE5);

  static const Color textPrimary = Color(0xFF13221A);
  static const Color textSecondary = Color(0xFF5F6F65);

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEE2E2);

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: const Color(0xFF0F291A).withValues(alpha: 0.05),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get heroShadow => [
        BoxShadow(
          color: primaryDark.withValues(alpha: 0.26),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ];
}
