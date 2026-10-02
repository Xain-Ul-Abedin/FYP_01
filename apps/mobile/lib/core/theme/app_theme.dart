import 'package:flutter/material.dart';
import 'colors.dart';
import 'typography.dart';

class AppTheme {
  AppTheme._();

  /// Default Light Theme (Matcha Sage / Flat Clean Aesthetic with Lexend)
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: MatchaColors.lightBg,
      textTheme: AppTypography.lightTextTheme,
      colorScheme: const ColorScheme.light(
        primary: MatchaColors.pillDark,
        secondary: MatchaColors.matchaDeep,
        tertiary: MatchaColors.matchaPrimary,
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
      appBarTheme: AppBarTheme(
        backgroundColor: MatchaColors.lightBg,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: MatchaColors.lightTextPrimary),
        titleTextStyle: AppTypography.lightTextTheme.titleLarge,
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
          textStyle: AppTypography.lightTextTheme.labelLarge,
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
        labelStyle: AppTypography.lightTextTheme.bodySmall,
        hintStyle: AppTypography.lightTextTheme.bodySmall,
      ),
    );
  }

  /// Dark Theme (Matcha Noir with Professional Subdued Olive-Sage Accents & Lexend)
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: MatchaColors.obsidian,
      textTheme: AppTypography.darkTextTheme,
      colorScheme: const ColorScheme.dark(
        primary: MatchaColors.darkMatchaPrimary,
        secondary: MatchaColors.darkMatchaAccent,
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
      appBarTheme: AppBarTheme(
        backgroundColor: MatchaColors.obsidian,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: MatchaColors.darkTextPrimary),
        titleTextStyle: AppTypography.darkTextTheme.titleLarge,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MatchaColors.darkMatchaPrimary,
          foregroundColor: MatchaColors.obsidian,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          textStyle: AppTypography.darkTextTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MatchaColors.surfaceCharcoal,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MatchaColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MatchaColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MatchaColors.darkMatchaPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MatchaColors.alertDanger, width: 1.5),
        ),
        labelStyle: AppTypography.darkTextTheme.bodySmall,
        hintStyle: AppTypography.darkTextTheme.bodySmall,
      ),
    );
  }
}
