import 'package:flutter/material.dart';

class AppTextStyles {
  AppTextStyles._();

  static const _headingFont = 'JetBrains Mono';
  static const _bodyFont = 'IBM Plex Sans';
  static const _monoFont = 'JetBrains Mono';

  // ---- 标题 ----
  static TextStyle h1 = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -1.0,
  );

  static TextStyle h2 = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.5,
  );

  static TextStyle h3 = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.3,
  );

  // ---- 正文 ----
  static TextStyle bodyLarge = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.55,
    letterSpacing: -0.1,
  );

  static TextStyle bodyMedium = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.55,
    letterSpacing: -0.05,
  );

  static TextStyle bodySmall = const TextStyle(
    fontFamily: _bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  // ---- 标签 ----
  static TextStyle labelLarge = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.5,
  );

  static TextStyle labelSmall = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.8,
  );

  // ---- 等宽数据 ----
  static TextStyle monoData = const TextStyle(
    fontFamily: _monoFont,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -1.5,
  );

  static TextStyle monoLabel = const TextStyle(
    fontFamily: _monoFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
    letterSpacing: 0.3,
  );

  // ---- 特殊 ----
  static TextStyle overline = const TextStyle(
    fontFamily: _headingFont,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 1.5,
  );
}
