import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color skyBlue = Color(0xFF7BA9D6);
  static const Color sageGreen = Color(0xFF87B39F);

  // Neutral Colors
  static const Color darkCharcoal = Color(0xFF2C3A42);
  static const Color mediumGray = Color(0xFF6B7A82);
  static const Color lightGray = Color(0xFFD9E5EC); // alias for lightBlueGray
  static const Color lightBlueGray = Color(0xFFD9E5EC);
  static const Color paleSky = Color(0xFFE8F2F9);
  static const Color paleBackground = Color(0xFFFAFBFC); // Very light blue-gray background
  static const Color softMint = Color(0xFFEDF5F1); // Light sage green background
  static const Color white = Color(0xFFFFFFFF);
  static const Color backgroundGray = Color(0xFFF5F7F9);
  static const Color borderGray = Color(0xFFE0E4E8);

  // Accent Colors
  static const Color warmTan = Color(0xFFD4A574);

  // Semantic Colors
  static const Color success = sageGreen;
  static const Color warning = Color(0xFFD4A574);
  static const Color error = Color(0xFFC85C5C);
  static const Color errorRed = Color(0xFFC85C5C); // alias for error
  static const Color info = skyBlue;

  // Derived Colors for States
  static const Color skyBlueDark = Color(0xFF6B9AC7); // hover state
  static const Color skyBlueDarker = Color(0xFF5A89B7); // active state

  AppColors._(); // Private constructor to prevent instantiation
}
