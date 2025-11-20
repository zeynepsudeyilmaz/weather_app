import 'package:flutter/material.dart';
import 'package:weather_app/constants/app_colors.dart';

class AppStyles {
  const AppStyles._();

  static const TextStyle tempLarge = TextStyle(
    fontSize: 100,
    fontWeight: FontWeight.bold,
    color: AppColors.textLight,
  );

  static const TextStyle heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textLight,
  );

  static const TextStyle dateStyle = TextStyle(
    fontSize: 18,
    color: AppColors.textLight,
  );

  static const TextStyle statText = TextStyle(
    fontSize: 16,
    color: AppColors.textLight,
  );
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    color: AppColors.textDark,
  );
}
