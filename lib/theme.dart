import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Core Colors
  static const Color primary = Color(0xFF7C3AED); // Electric Purple
  static const Color cyanAccent = Color(0xFF06B6D4); // Cyan
  static const Color error = Color(0xFFEF4444); // Red

  // Dark Mode Colors
  static const Color backgroundDark = Color(0xFF0C0C1D); // Deep Navy
  static const Color surfaceDark = Color(0xFF16162A);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Light Mode Colors (White and Blue Grey)
  static const Color backgroundLight = Color(0xFFF8FAFC); // Very Light Blue Grey
  static const Color surfaceLight = Colors.white;
  static const Color textSecondaryLight = Color(0xFF64748B); // Slate
  static const Color textPrimaryLight = Color(0xFF0F172A);

  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color getBackground(BuildContext context) => isDark(context) ? backgroundDark : backgroundLight;
  static Color getSurface(BuildContext context) => isDark(context) ? surfaceDark : surfaceLight;
  static Color getTextSecondary(BuildContext context) => isDark(context) ? textSecondaryDark : textSecondaryLight;
  static Color getTextPrimary(BuildContext context) => isDark(context) ? Colors.white : textPrimaryLight;
  static Color getBorder(BuildContext context) => isDark(context) ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: cyanAccent,
        surface: surfaceDark,
        error: error,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundDark,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: cyanAccent,
        surface: surfaceLight,
        error: error,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData.light().textTheme).copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textPrimaryLight,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          color: textSecondaryLight,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundLight,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimaryLight),
        titleTextStyle: TextStyle(color: textPrimaryLight, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceLight,
        selectedItemColor: primary,
        unselectedItemColor: textSecondaryLight,
      ),
    );
  }
}
