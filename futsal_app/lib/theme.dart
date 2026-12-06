import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF0A130F);
  static const surface = Color(0xFF12201A);
  static const card = Color(0xFF17281F);
  static const lime = Color(0xFFC6FF00);
  static const green = Color(0xFF00E676);
  static const muted = Color(0xFF8DA597);
  static const danger = Color(0xFFFF5252);
  static const amber = Color(0xFFFFC107);
  static const blue = Color(0xFF64B5F6);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.dark(
    primary: AppColors.lime,
    onPrimary: Colors.black,
    secondary: AppColors.green,
    surface: AppColors.surface,
    onSurface: Colors.white,
    error: AppColors.danger,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.lime,
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? Colors.black : AppColors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: s.contains(WidgetState.selected) ? AppColors.lime : AppColors.muted,
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.card,
      contentTextStyle: TextStyle(color: Colors.white),
    ),
  );
}
