import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for a dark, "secure vault" aesthetic — fitting for an
/// encrypted notes app. Every section uses a clearly bordered box,
/// consistent with a considered, professional dashboard feel.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF10131A);
  static const Color surface = Color(0xFF171B24);
  static const Color border = Color(0xFF262B38);

  static const Color textPrimary = Color(0xFFF3F4F7);
  static const Color textMuted = Color(0xFF8B92A5);

  static const Color gold = Color(0xFFD9A94E); // primary accent / "locked"
  static const Color teal = Color(0xFF4EC9B0); // secondary / "saved"
  static const Color danger = Color(0xFFE05B52); // delete
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.gold,
        brightness: Brightness.dark,
        surface: AppColors.surface,
      ),
    );

    final displayFont = GoogleFonts.outfitTextTheme(base.textTheme);
    final bodyFont = GoogleFonts.interTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: bodyFont.copyWith(
        headlineSmall: displayFont.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: -0.5,
        ),
        titleLarge: displayFont.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        titleMedium: displayFont.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleSmall: displayFont.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: bodyFont.bodyLarge?.copyWith(color: AppColors.textPrimary),
        bodyMedium:
            bodyFont.bodyMedium?.copyWith(color: AppColors.textPrimary),
        bodySmall: bodyFont.bodySmall?.copyWith(color: AppColors.textMuted),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  /// Standard "boxed card" decoration — a clearly bordered, elevated
  /// module. Used consistently so every section reads as distinct.
  static BoxDecoration boxCard({Color? color}) {
    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.25),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }
}
