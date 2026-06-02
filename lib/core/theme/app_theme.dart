import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const ink = Color(0xFFF2F5F7);
  static const muted = Color(0xFF858C98);
  static const canvas = Color(0xFF07090F);
  static const surface = Color(0xFF10131B);
  static const surface2 = Color(0xFF151923);
  static const coral = Color(0xFFF97316);
  static const coralGlow = Color(0xFFFF9445);
  static const rose = Color(0xFFFF5E7E);
  static const aqua = Color(0xFF23CFA4);
  static const coralSoft = Color(0xFF321B10);
  static const sage = Color(0xFF23CFA4);
  static const sand = Color(0xFF151923);
  static const line = Color(0xFF202734);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: coral,
      brightness: Brightness.dark,
      primary: coral,
      secondary: sage,
      surface: surface,
    );

    final body = GoogleFonts.interTightTextTheme();
    final display = GoogleFonts.spaceGroteskTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: canvas,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface2,
        contentTextStyle: body.bodyMedium?.copyWith(color: ink),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      textTheme: body.copyWith(
        displaySmall: display.displaySmall?.copyWith(
          color: ink,
          fontWeight: FontWeight.w800,
          height: .98,
          letterSpacing: 0,
        ),
        headlineSmall: display.headlineSmall?.copyWith(
          color: ink,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
        titleLarge: display.titleLarge?.copyWith(
          color: ink,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
        titleMedium: display.titleMedium?.copyWith(
          color: ink,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
        bodyMedium: body.bodyMedium?.copyWith(color: ink, height: 1.35),
        bodySmall: body.bodySmall?.copyWith(color: muted, height: 1.35),
        labelLarge: body.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: line),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface2,
        selectedColor: coralSoft,
        side: const BorderSide(color: line),
        labelStyle: const TextStyle(
          color: ink,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      searchBarTheme: SearchBarThemeData(
        backgroundColor: const WidgetStatePropertyAll(surface),
        hintStyle: const WidgetStatePropertyAll(TextStyle(color: muted)),
        side: const WidgetStatePropertyAll(BorderSide(color: line)),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: coral,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: coral,
        unselectedItemColor: muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
