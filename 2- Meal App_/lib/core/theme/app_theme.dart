import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // New Premium Colors
  static const Color primaryColor = Color(0xFF10B981); // Emerald Green
  static const Color accentColor = Color(0xFFF59E0B); // Bright Orange
  static const Color backgroundColor = Color(0xFFF8FAFC); // Slate 50
  static const Color textColor = Color(0xFF0F172A); // Slate 900
  static const Color surfaceColor = Colors.white;

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
        surface: surfaceColor,
        onSurface: textColor,
      ),
      textTheme: GoogleFonts.cairoTextTheme().copyWith(
        displayLarge: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.bold),
        displaySmall: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.bold),
        headlineMedium: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.w700),
        titleLarge: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.w700),
        bodyLarge: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.w500),
        bodyMedium: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.normal),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: textColor),
        titleTextStyle: GoogleFonts.cairo(
          color: textColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      useMaterial3: true,
    );
  }
}
