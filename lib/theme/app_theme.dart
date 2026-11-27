import 'package:flutter/material.dart';

abstract final class AppColors {
  static const green = Color(0xFF0E7A3E);
  static const navy = Color(0xFF0B2A4A);
  static const ink = Color(0xFF14201A);
  static const muted = Color(0xFF66726B);
  static const background = Color(0xFFF2F3F2);
  static const tint = Color(0xFFE4E6E4);
  static const divider = Color(0xFFD9DCD9);
  static const red = Color(0xFFB3321B);
  static const phones = Color(0xFFCFE2F8);
  static const fashion = Color(0xFFF8E0C6);
  static const beauty = Color(0xFFF6CFDB);
  static const home = Color(0xFFCBE9DB);
  static const electronics = Color(0xFFDDD1F2);
  static const sports = Color(0xFFD8ECCF);
  static const groceries = Color(0xFFF5EBC2);
}

abstract final class AppSpacing {
  static const screen = 20.0;
  static const section = 24.0;
  static const grid = 14.0;
}

abstract final class AppRadius {
  static const tile = 16.0;
  static const button = 12.0;
  static const image = 10.0;
  static const smallButton = 10.0;
}

abstract final class AppTheme {
  static const ink = AppColors.ink;
  static const mutedInk = AppColors.muted;
  static const forest = AppColors.green;
  static const forestDark = Color(0xFF075C40);
  static const coral = AppColors.red;
  static const paper = AppColors.background;
  static const surface = AppColors.background;
  static const line = AppColors.divider;
  static const divider = AppColors.divider;
  static const greenTint = Color(0xFFE3F3EB);
  static const selectedTint = AppColors.tint;
  static const imagePlaceholder = AppColors.tint;
  static const success = AppColors.green;
  static const error = AppColors.red;
  static const cardRadius = AppRadius.tile;
  static const cardShadow = BoxShadow(color: Colors.transparent);

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.green,
      onPrimary: Colors.white,
      secondary: AppColors.navy,
      onSecondary: Colors.white,
      surface: AppColors.background,
      onSurface: AppColors.ink,
      error: AppColors.red,
      onError: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'SchibstedGrotesk',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
        bodyLarge: TextStyle(fontSize: 15, color: AppColors.ink),
        bodyMedium: TextStyle(fontSize: 14, color: AppColors.ink),
        bodySmall: TextStyle(fontSize: 13, color: AppColors.muted),
        labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.tint,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
      splashFactory: InkSparkle.splashFactory,
      dividerColor: AppColors.divider,
    );
  }

  static ThemeData get receiptLight {
    const legacyInk = Color(0xFF202923);
    const legacyMuted = Color(0xFF68736B);
    const legacyGreen = Color(0xFF176B4D);
    const legacyPaper = Color(0xFFF7F6F1);
    const legacySurface = Color(0xFFFFFEFB);
    const legacyLine = Color(0xFFE7E8E1);
    const legacyError = Color(0xFFB5473B);
    final scheme = ColorScheme.fromSeed(
      seedColor: legacyGreen,
      brightness: Brightness.light,
      primary: legacyGreen,
      onPrimary: Colors.white,
      surface: legacySurface,
      onSurface: legacyInk,
      error: legacyError,
    );
    return light.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: legacyPaper,
      appBarTheme: const AppBarTheme(
        backgroundColor: legacyPaper,
        foregroundColor: legacyInk,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 34,
          height: 1.12,
          fontWeight: FontWeight.w700,
          color: legacyInk,
        ),
        headlineSmall: TextStyle(
          fontSize: 26,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: legacyInk,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: legacyInk,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: legacyInk,
        ),
        bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: legacyInk),
        bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: legacyInk),
        bodySmall: TextStyle(fontSize: 12, height: 1.4, color: legacyMuted),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: legacySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: legacyLine),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: legacySurface,
        hintStyle: const TextStyle(color: legacyMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: legacyLine),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: legacyLine),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: legacyGreen, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: legacyGreen,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      dividerColor: legacyLine,
    );
  }
}
