import 'package:flutter/animation.dart';

class AppAnimations {
  AppAnimations._();

  static const Curve defaultCurve = Curves.easeOut;
  static const Curve exitCurve = Curves.easeIn;
  static const Curve bounceCurve = Curves.easeOutBack;

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration page = Duration(milliseconds: 400);
  static const Duration counter = Duration(milliseconds: 600);

  static const Duration staggerBase = Duration(milliseconds: 50);
}
