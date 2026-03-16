import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Core palette — deep navy medical feel
  static const Color background     = Color(0xFF0B0F1A);
  static const Color surface        = Color(0xFF131929);
  static const Color surfaceAlt     = Color(0xFF1C2438);
  static const Color accent         = Color(0xFF4FC3F7); // sky blue
  static const Color accentGlow     = Color(0x334FC3F7);
  static const Color textPrimary    = Color(0xFFECF0FF);
  static const Color textSecondary  = Color(0xFF8A94B0);

  // Severity colours
  static const Color severityNone     = Color(0xFF4CAF50); // green
  static const Color severityVeryMild = Color(0xFFFFEB3B); // yellow
  static const Color severityMild     = Color(0xFFFF9800); // orange
  static const Color severityModerate = Color(0xFFF44336); // red

  static Color severityColor(int level) {
    switch (level) {
      case 0:  return severityNone;
      case 1:  return severityVeryMild;
      case 2:  return severityMild;
      case 3:  return severityModerate;
      default: return textSecondary;
    }
  }

  static ThemeData get theme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          surface: surface,
          onPrimary: background,
          onSurface: textPrimary,
        ),
        textTheme: GoogleFonts.dmSansTextTheme(
          const TextTheme(
            displayLarge: TextStyle(color: textPrimary),
            displayMedium: TextStyle(color: textPrimary),
            headlineLarge: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 28,
            ),
            headlineMedium: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 22,
            ),
            titleLarge: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
            bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
            bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
            labelLarge: TextStyle(
              color: background,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ).apply(
          bodyColor: textPrimary,
          displayColor: textPrimary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: GoogleFonts.dmSans(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF2A3350), width: 1),
          ),
          margin: EdgeInsets.zero,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: background,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.dmSans(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          iconTheme: const IconThemeData(color: textPrimary),
        ),
        useMaterial3: true,
      );
}