import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const ink = Color(0xFFF7F3EA);
  static const muted = Color(0xFF9AA0A6);
  static const canvas = Color(0xFF080A0D);
  static const surface = Color(0xFF111419);
  static const surface2 = Color(0xFF181C22);
  static const surface3 = Color(0xFF222832);
  static const coral = Color(0xFFFF6B35);
  static const coralGlow = Color(0xFFFFA15C);
  static const rose = Color(0xFFE85D75);
  static const aqua = Color(0xFF40D6B3);
  static const coralSoft = Color(0xFF291812);
  static const sage = Color(0xFF40D6B3);
  static const sand = Color(0xFFF0D9A6);
  static const line = Color(0xFF2A3038);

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
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        titleTextStyle: display.titleMedium?.copyWith(
          color: ink,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface2,
        contentTextStyle: body.bodyMedium?.copyWith(color: ink),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
          borderRadius: BorderRadius.circular(8),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      searchBarTheme: SearchBarThemeData(
        backgroundColor: const WidgetStatePropertyAll(surface),
        hintStyle: const WidgetStatePropertyAll(TextStyle(color: muted)),
        side: const WidgetStatePropertyAll(BorderSide(color: line)),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: coral,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
