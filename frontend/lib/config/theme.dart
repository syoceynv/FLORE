import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const Color primary = Color(0xFFB83A6B);
  static const Color background = Color(0xFFFFF8F6);
  static const Color sage = Color(0xFF6B8F71);
  static const Color text = Color(0xFF3A2A2F);
  static const Color muted = Color(0xFF8A7A7F);
  static const Color border = Color(0xFFEBD9DD);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
  );
}
