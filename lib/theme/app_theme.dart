import 'package:flutter/material.dart';

/// Shared visual tokens for the MtongaMart shopping experience.
abstract final class AppTheme {
  static const ink = Color(0xFF0B2545);
  static const mutedInk = Color(0xFF5B6B7C);
  static const forest = Color(0xFF0B7A55);
  static const forestDark = Color(0xFF075C40);
  static const coral = Color(0xFFE8A33D);
  static const paper = Color(0xFFF2F4F2);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFD9DEDC);
  static const divider = Color(0xFFE6EAE8);
  static const greenTint = Color(0xFFE3F3EB);
  static const selectedTint = Color(0xFFF3FAF6);
  static const imagePlaceholder = Color(0xFFE3EEE8);
  static const success = Color(0xFF0B7A55);
  static const error = Color(0xFFB5473B);
  static const cardRadius = 24.0;
  static const cardShadow = BoxShadow(
    color: Color(0x0F0B2545),
    blurRadius: 20,
    offset: Offset(0, 6),
  );

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.light,
      primary: forest,
      onPrimary: Colors.white,
      secondary: forest,
      surface: surface,
      onSurface: ink,
      error: error,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -.5,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 34,
          height: 1.12,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.1,
          color: ink,
        ),
        headlineSmall: TextStyle(
          fontSize: 26,
          height: 1.2,
          fontWeight: FontWeight.w800,
          letterSpacing: -.6,
          color: ink,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          height: 1.25,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: mutedInk),
        bodyMedium: TextStyle(fontSize: 15, height: 1.45, color: mutedInk),
        bodySmall: TextStyle(fontSize: 12, height: 1.4, color: mutedInk),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: const TextStyle(color: mutedInk),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: const BorderSide(color: line, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: const BorderSide(color: line, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: const BorderSide(color: forest, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 54),
          backgroundColor: ink,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 54),
          foregroundColor: ink,
          shape: const StadiumBorder(),
          side: const BorderSide(color: ink, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: forest,
        unselectedItemColor: mutedInk,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerColor: line,
    );
  }

  /// Keeps the already approved receipt experience on its original visual theme.
  static ThemeData get receiptLight {
    const legacyInk = Color(0xFF202923);
    const legacyMuted = Color(0xFF68736B);
    const legacyGreen = Color(0xFF176B4D);
    const legacyCoral = Color(0xFFD66A55);
    const legacyPaper = Color(0xFFF7F6F1);
    const legacySurface = Color(0xFFFFFEFB);
    const legacyLine = Color(0xFFE7E8E1);
    const legacyError = Color(0xFFB5473B);
    final scheme = ColorScheme.fromSeed(
      seedColor: legacyGreen,
      brightness: Brightness.light,
      primary: legacyGreen,
      onPrimary: Colors.white,
      secondary: legacyCoral,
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
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: legacyInk,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -.3,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 34,
          height: 1.12,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.1,
          color: legacyInk,
        ),
        headlineSmall: TextStyle(
          fontSize: 26,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -.6,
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
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
          side: const BorderSide(color: legacyLine),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerColor: legacyLine,
    );
  }
}
