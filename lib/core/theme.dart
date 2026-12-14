import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ألوان التصميم المأخوذة من صفحات HTML الأصلية
class AppColors {
  AppColors._();

  static const green = Color(0xFF0A2E22);
  static const greenDark = Color(0xFF06231A);
  static const greenDeep = Color(0xFF04241B);
  static const greenMid = Color(0xFF13563D);
  static const greenCard = Color(0xFF1C332A);
  static const greenSoft = Color(0xFFE8F2EA);
  static const success = Color(0xFF157347);
  static const successSoft = Color(0xFFEAF8F0);

  static const gold = Color(0xFFD4AA2E);
  static const goldLight = Color(0xFFF0D267);
  static const goldSoft = Color(0xFFF7E9B8);
  static const goldText = Color(0xFF6B5310);

  static const cream = Color(0xFFF7F5EE);
  static const creamCard = Color(0xFFFFFAF0);
  static const border = Color(0xFFE7E0D1);
  static const muted = Color(0xFF63756D);
  static const text = Color(0xFF10231B);

  static const danger = Color(0xFFB4232A);
  static const dangerSoft = Color(0xFFFFE4E1);
  static const dangerDark = Color(0xFF2A1A14);

  static const white = Colors.white;
  static const white10 = Color(0x1AFFFFFF);
  static const white20 = Color(0x33FFFFFF);
  static const white70 = Color(0xB3FFFFFF);
}

class AppTheme {
  AppTheme._();

  static TextStyle display(double size, {Color color = AppColors.text, FontWeight weight = FontWeight.w800}) =>
      GoogleFonts.cairo(fontSize: size, fontWeight: weight, color: color, height: 1.25);

  static TextStyle numbers(double size, {Color color = AppColors.text}) =>
      GoogleFonts.barlowCondensed(fontSize: size, fontWeight: FontWeight.w800, color: color, height: 1.0);

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.green,
        primary: AppColors.green,
        secondary: AppColors.gold,
        surface: AppColors.white,
      ),
      scaffoldBackgroundColor: AppColors.cream,
    );

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return base.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: GoogleFonts.cairo(color: const Color(0xFF9AA39F), fontSize: 14),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.green, width: 1.6)),
        errorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.danger)),
        focusedErrorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.danger, width: 1.6)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.green,
        behavior: SnackBarBehavior.floating,
        contentTextStyle: GoogleFonts.cairo(color: AppColors.white, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerColor: AppColors.border,
    );
  }
}
