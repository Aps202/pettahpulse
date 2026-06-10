import 'package:flutter/material.dart';

class AppColors {
  // Gradient colors - Blueish Green and Brown
  static const Color blueishGreen = Color(0xFF007A3D);
  static const Color brown = Color(0xFF8B4513);
  static const Color lightBrown = Color(0xFFD2B48C);
  
  // Primary colors
  static const Color primary = blueishGreen;
  static const Color secondary = brown;
  static const Color accent = lightBrown;
  
  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
  static const Color error = Color(0xFFB00020);
  
  // Border colors
  static const Color borderColor = Color(0xFFE0E0E0);
  
  // Category colors
  static const Color electronics = Color(0xFF2196F3);
  static const Color clothing = Color(0xFFE91E63);
  static const Color jewelry = Color(0xFFFF9800);
  static const Color spices = Color(0xFF4CAF50);
  static const Color electrical = Color(0xFF9C27B0);
  static const Color kitchen = Color(0xFF795548);
  static const Color sports = Color(0xFF607D8B);
  
  // Background and surface
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  
  // Text colors
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textHint = Color(0xFF999999);
  static const Color textWhite = Color(0xFFFFFFFF);
  
  // Gradient
  static const Gradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [blueishGreen, brown],
  );
  
  // Theme data
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primary,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: secondary,
        surface: surface,  // Changed from background to surface
        onSurface: textPrimary,  // Changed from onBackground to onSurface
        error: error,
        onPrimary: textWhite,
        onSecondary: textWhite,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: textWhite,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: textWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
      ),
    );
  }
  
  static ThemeData get darkTheme {
    return ThemeData(
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: Color(0xFF1E1E1E),  // Changed from background to surface
        onSurface: textWhite,  // Changed from onBackground to onSurface
        error: error,
        onPrimary: textWhite,
        onSecondary: textWhite,
      ),
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        foregroundColor: textWhite,
        elevation: 0,
      ),
    );
  }
}