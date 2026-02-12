import 'package:flutter/animation.dart';

class AppAnimations {
  // Durations
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);

  // Curves
  static const Curve standard = Curves.easeInOut;
  static const Curve entrance = Curves.easeOut;
  static const Curve exit = Curves.easeIn;

  AppAnimations._();
}
