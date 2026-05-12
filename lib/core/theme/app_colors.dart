import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ---- 背景层级（OLED 暗色） ----
  static const Color background = Color(0xFF0A0A0A);
  static const Color surface = Color(0xFF121212);
  static const Color surfaceElevated = Color(0xFF1A1A1A);
  static const Color surfaceOverlay = Color(0xFF242424);

  // ---- 主色系（青蓝霓虹） ----
  static const Color primary = Color(0xFF00B4D8);
  static const Color primaryLight = Color(0xFF48CAE4);
  static const Color primaryDark = Color(0xFF0077B6);
  static const Color primaryMuted = Color(0x1A00B4D8);

  // ---- 强调 ----
  static const Color accent = Color(0xFFFFB800);
  static const Color accentLight = Color(0xFFFFD166);

  // ---- 文字 ----
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textHint = Color(0xFF6B6B6B);
  static const Color textOnPrimary = Color(0xFF0A0A0A);

  // ---- 状态色（霓虹） ----
  static const Color success = Color(0xFF00FF88);
  static const Color warning = Color(0xFFFFB800);
  static const Color error = Color(0xFFFF3366);
  static const Color info = Color(0xFF00B4D8);

  // ---- 边框 ----
  static const Color border = Color(0xFF2A2A2A);
  static const Color borderLight = Color(0xFF1E1E1E);
  static const Color borderGlow = Color(0x3300B4D8);

  // ---- 阴影（发光） ----
  static const Color shadow = Color(0x40000000);
  static const Color glowPrimary = Color(0x1A00B4D8);

  // ---- 渐变 ----
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryDark, primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [surfaceElevated, surface],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
