import 'package:flutter/animation.dart';

class AppAnimations {
  AppAnimations._();

  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve bounceCurve = Curves.easeOutBack;

  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 180);
  static const Duration slow = Duration(milliseconds: 280);
  static const Duration page = Duration(milliseconds: 350);
  static const Duration counter = Duration(milliseconds: 500);

  static const Duration staggerBase = Duration(milliseconds: 40);
}
