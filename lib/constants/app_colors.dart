import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color textDark = Color(0xFF444E72);
  static const Color textFade = Color(0xFF838BAA);
  static const Color textLight = Colors.white;
  static const Color gradiantStart = Color(0xFF47BFDF);
  static const Color gradiantEnd = Color(0xFF4A91FF);
  static const LinearGradient bgGradiant = LinearGradient(
    colors: [gradiantStart, gradiantEnd],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
