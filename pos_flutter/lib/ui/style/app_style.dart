import 'package:flutter/material.dart';

class AppStyle {
  // Colors - Professional High Contrast
  static const Color primaryBlue = Color(0xFF003366);
  static const Color secondaryBlue = Color(0xFF00509E);
  static const Color accentBlue = Color(0xFF007BFF);
  static const Color backgroundGray = Color(0xFFF8F9FA);
  static const Color textDark = Color(0xFF212529);
  static const Color textMuted = Color(0xFF6C757D);
  static const Color successGreen = Color(0xFF28A745);
  static const Color dangerRed = Color(0xFFDC3545);
  static const Color warningOrange = Color(0xFFFFC107);

  // Touch Targets
  static const double minTouchTarget = 48.0;
  static const double largeTouchTarget = 56.0;

  // Spacing
  static const double spaceXS = 4.0;
  static const double spaceS = 8.0;
  static const double spaceM = 16.0;
  static const double spaceL = 24.0;
  static const double spaceXL = 32.0;

  // Theme Data
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        secondary: secondaryBlue,
        surface: Colors.white,
        background: backgroundGray,
        error: dangerRed,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textDark,
        onBackground: textDark,
      ),
      scaffoldBackgroundColor: backgroundGray,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding:
              const EdgeInsets.symmetric(horizontal: spaceM, vertical: spaceS),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding:
              const EdgeInsets.symmetric(horizontal: spaceM, vertical: spaceS),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          side: const BorderSide(color: primaryBlue, width: 2),
          foregroundColor: primaryBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding:
              const EdgeInsets.symmetric(horizontal: spaceM, vertical: spaceS),
          foregroundColor: primaryBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: textMuted),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: textMuted),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.all(spaceM),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.white,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
            color: textDark, fontWeight: FontWeight.bold, fontSize: 32),
        headlineMedium: TextStyle(
            color: textDark, fontWeight: FontWeight.bold, fontSize: 24),
        titleLarge: TextStyle(
            color: textDark, fontWeight: FontWeight.bold, fontSize: 20),
        bodyLarge: TextStyle(color: textDark, fontSize: 16),
        bodyMedium: TextStyle(color: textDark, fontSize: 14),
      ),
    );
  }
}
