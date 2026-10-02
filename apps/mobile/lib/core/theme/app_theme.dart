import 'package:flutter/material.dart';
import 'colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: MatchaColors.obsidian,
      colorScheme: const ColorScheme.dark(
        primary: MatchaColors.matchaLime,
        secondary: MatchaColors.softMint,
        surface: MatchaColors.surfaceCharcoal,
        background: MatchaColors.obsidian,
        error: MatchaColors.alertDanger,
        onPrimary: MatchaColors.obsidian,
        onSecondary: MatchaColors.obsidian,
        onSurface: MatchaColors.textPrimary,
        onBackground: MatchaColors.textPrimary,
        onError: Colors.white,
      ),
      cardTheme: CardTheme(
        color: MatchaColors.surfaceCharcoal,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: MatchaColors.borderSubtle, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: MatchaColors.obsidian,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: MatchaColors.textPrimary),
        titleTextStyle: TextStyle(
          color: MatchaColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MatchaColors.matchaLime,
          foregroundColor: MatchaColors.obsidian,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
