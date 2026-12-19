import 'package:flutter/material.dart';

/// Single source of truth for the yellow and red theme.
/// Swap these for the exact hex values from your Figma file.
class AppColors {
  static const red = Color(0xFFE8312A);
  static const yellow = Color(0xFFFFE63B);
  static const ink = Color(0xFF1B1B1B);
  static const muted = Color(0xFF6B6B6B);
  static const field = Color(0xFFE4E4E4);
}

class AppTheme {
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.red,
      onPrimary: Colors.white,
      secondary: AppColors.yellow,
      onSecondary: AppColors.ink,
      surface: Colors.white,
      onSurface: AppColors.ink,
      error: AppColors.red,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.white,
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        bodyMedium: TextStyle(fontSize: 15),
        bodySmall: TextStyle(fontSize: 12),
      ).apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
      filledButtonTheme: FilledButtonThemeData(style: redButton),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.field,
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        floatingLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: AppColors.red, width: 1.5),
        ),
      ),
    );
  }

  /// Primary action: red fill, white text (LOGIN, SAVE, Enroll learners...).
  static final ButtonStyle redButton = FilledButton.styleFrom(
    backgroundColor: AppColors.red,
    foregroundColor: Colors.white,
    minimumSize: const Size.fromHeight(48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );

  /// Used on red cards (Check In / Check Out): yellow fill, dark text.
  static final ButtonStyle yellowButton = FilledButton.styleFrom(
    backgroundColor: AppColors.yellow,
    foregroundColor: AppColors.ink,
    minimumSize: const Size.fromHeight(44),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
  );
}