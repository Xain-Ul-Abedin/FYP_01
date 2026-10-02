import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

/// Lexend Typography Token Specification
class AppTypography {
  AppTypography._();

  static TextTheme get lightTextTheme {
    return GoogleFonts.lexendTextTheme().copyWith(
      displayLarge: GoogleFonts.lexend(fontSize: 32, fontWeight: FontWeight.w800, color: MatchaColors.lightTextPrimary, letterSpacing: -1.0),
      displayMedium: GoogleFonts.lexend(fontSize: 28, fontWeight: FontWeight.w800, color: MatchaColors.lightTextPrimary, letterSpacing: -0.8),
      displaySmall: GoogleFonts.lexend(fontSize: 24, fontWeight: FontWeight.w700, color: MatchaColors.lightTextPrimary, letterSpacing: -0.5),
      headlineMedium: GoogleFonts.lexend(fontSize: 20, fontWeight: FontWeight.w700, color: MatchaColors.lightTextPrimary, letterSpacing: -0.4),
      titleLarge: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.w700, color: MatchaColors.lightTextPrimary),
      titleMedium: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.w600, color: MatchaColors.lightTextPrimary),
      titleSmall: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w600, color: MatchaColors.lightTextSecondary),
      bodyLarge: GoogleFonts.lexend(fontSize: 15, fontWeight: FontWeight.w500, color: MatchaColors.lightTextPrimary),
      bodyMedium: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w400, color: MatchaColors.lightTextSecondary, height: 1.4),
      bodySmall: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.w400, color: MatchaColors.lightTextMuted),
      labelLarge: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
      labelMedium: GoogleFonts.lexend(fontSize: 11, fontWeight: FontWeight.w800, color: MatchaColors.lightTextSecondary, letterSpacing: 1.0),
      labelSmall: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.w700, color: MatchaColors.lightTextMuted),
    );
  }

  static TextTheme get darkTextTheme {
    return GoogleFonts.lexendTextTheme().copyWith(
      displayLarge: GoogleFonts.lexend(fontSize: 32, fontWeight: FontWeight.w800, color: MatchaColors.darkTextPrimary, letterSpacing: -1.0),
      displayMedium: GoogleFonts.lexend(fontSize: 28, fontWeight: FontWeight.w800, color: MatchaColors.darkTextPrimary, letterSpacing: -0.8),
      displaySmall: GoogleFonts.lexend(fontSize: 24, fontWeight: FontWeight.w700, color: MatchaColors.darkTextPrimary, letterSpacing: -0.5),
      headlineMedium: GoogleFonts.lexend(fontSize: 20, fontWeight: FontWeight.w700, color: MatchaColors.darkTextPrimary, letterSpacing: -0.4),
      titleLarge: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.w700, color: MatchaColors.darkTextPrimary),
      titleMedium: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.w600, color: MatchaColors.darkTextPrimary),
      titleSmall: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w600, color: MatchaColors.darkTextSecondary),
      bodyLarge: GoogleFonts.lexend(fontSize: 15, fontWeight: FontWeight.w500, color: MatchaColors.darkTextPrimary),
      bodyMedium: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w400, color: MatchaColors.darkTextSecondary, height: 1.4),
      bodySmall: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.w400, color: MatchaColors.darkTextMuted),
      labelLarge: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w700, color: MatchaColors.obsidian),
      labelMedium: GoogleFonts.lexend(fontSize: 11, fontWeight: FontWeight.w800, color: MatchaColors.matchaLime, letterSpacing: 1.0),
      labelSmall: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.w700, color: MatchaColors.darkTextMuted),
    );
  }
}
