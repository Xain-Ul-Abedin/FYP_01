import 'package:flutter/material.dart';
import 'colors.dart';

class AppTheme {
  AppTheme._();

  /// Default Light Theme (Matcha Sage / Flat Clean Aesthetic)
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: MatchaColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: MatchaColors.pillDark,
        secondary: MatchaColors.matchaDeep,
        tertiary: MatchaColors.matchaLime,
        surface: MatchaColors.lightCard,
        error: MatchaColors.alertDanger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: MatchaColors.lightTextPrimary,
        onError: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: MatchaColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: MatchaColors.lightBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: MatchaColors.lightBg,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: MatchaColors.lightTextPrimary),
        titleTextStyle: TextStyle(
          color: MatchaColors.lightTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MatchaColors.pillDark,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MatchaColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MatchaColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MatchaColors.pillDark, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MatchaColors.alertDanger, width: 1.5),
        ),
        labelStyle: const TextStyle(color: MatchaColors.lightTextSecondary, fontSize: 14),
        hintStyle: const TextStyle(color: MatchaColors.lightTextMuted, fontSize: 14),
      ),
    );
  }

  /// Dark Theme (Matcha Noir)
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: MatchaColors.obsidian,
      colorScheme: const ColorScheme.dark(
        primary: MatchaColors.matchaLime,
        secondary: MatchaColors.softMint,
        surface: MatchaColors.surfaceCharcoal,
        error: MatchaColors.alertDanger,
        onPrimary: MatchaColors.obsidian,
        onSecondary: MatchaColors.obsidian,
        onSurface: MatchaColors.darkTextPrimary,
        onError: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: MatchaColors.surfaceCharcoal,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: MatchaColors.darkBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: MatchaColors.obsidian,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: MatchaColors.darkTextPrimary),
        titleTextStyle: TextStyle(
          color: MatchaColors.darkTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MatchaColors.matchaLime,
          foregroundColor: MatchaColors.obsidian,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }
}
