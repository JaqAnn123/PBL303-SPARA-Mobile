import 'package:flutter/material.dart';

class AppColors {

  static const Color darkTeal    = Color(0xFF1B4F4A);
  static const Color primary     = Color(0xFF126A64);
  static const Color midTeal     = Color(0xFF1D6C64);
  static const Color navDark     = Color(0xFF061917);

  static const Color accentTeal  = Color(0xFF0F7F73);
  static const Color lightTeal   = Color(0xFF0E7C70);

  static const Color tealDecor   = Color(0xFF20A99A);

  static const LinearGradient headerGradient = LinearGradient(
    colors: [darkTeal, accentTeal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient loginGradient = LinearGradient(
    colors: [darkTeal, midTeal],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const Color backgroundWhite = Color(0xFFFBF7EE);
  static const Color pageBackground  = Color(0xFFF5F4EE);
  static const Color cardBackground  = Colors.white;

  static const Color textDark  = Color(0xFF202B2D);
  static const Color textGrey  = Color(0xFF5F6B6D);

  static const Color warning = Color(0xFF7A5600);
  static const Color error   = Color(0xFFC62828);
  static const Color success  = Color(0xFF2E7D32);

  static const Color warningBg = Color(0xFFFFC107);
  static const Color errorBg   = Color(0xFFFDECEA);
  static const Color successBg = Color(0xFFE8F5E9);
}