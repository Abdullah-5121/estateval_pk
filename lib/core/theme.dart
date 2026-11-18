import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colour tokens copied from the EstateVal PK Figma file.
class AppColors {
  AppColors._();
  static const primary = Color(0xFF0E7C66);
  static const primaryDark = Color(0xFF0A2E28);
  static const primarySoft = Color(0xFFDDF3EC);
  static const accent = Color(0xFFF4B942);
  static const danger = Color(0xFFD64545);
  static const warning = Color(0xFFB7791F);
  static const mint = Color(0xFFBFE3DA);
  static const heroTop = Color(0xFF12967D);

  static const bgLight = Color(0xFFF5F8F7);
  static const surfaceLight = Colors.white;
  static const textLight = Color(0xFF12201D);
  static const mutedLight = Color(0xFF6B7C78);
  static const lineLight = Color(0xFFE3EAE8);

  static const bgDark = Color(0xFF0B1513);
  static const surfaceDark = Color(0xFF12201D);
  static const textDark = Color(0xFFEAF2EF);
  static const mutedDark = Color(0xFF93A6A1);
  static const lineDark = Color(0xFF1F302C);

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [heroTop, primaryDark],
  );
}

extension AppThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.bgDark : AppColors.bgLight;
  Color get surface => isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
  Color get textColor => isDark ? AppColors.textDark : AppColors.textLight;
  Color get muted => isDark ? AppColors.mutedDark : AppColors.mutedLight;
  Color get line => isDark ? AppColors.lineDark : AppColors.lineLight;
  Color get softFill => isDark ? const Color(0xFF173029) : AppColors.primarySoft;
}

/// Inter text style shortcut. Colour is inherited unless given.
TextStyle ts(double size, {FontWeight w = FontWeight.w400, Color? color, double? height}) =>
    GoogleFonts.inter(fontSize: size, fontWeight: w, color: color, height: height);

class AppTheme {
  AppTheme._();
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    final base = ThemeData(brightness: b, useMaterial3: true);
    final text = dark ? AppColors.textDark : AppColors.textLight;
    final surface = dark ? AppColors.surfaceDark : AppColors.surfaceLight;
    return base.copyWith(
      scaffoldBackgroundColor: dark ? AppColors.bgDark : AppColors.bgLight,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: b)
          .copyWith(primary: AppColors.primary, surface: surface),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(bodyColor: text, displayColor: text),
      dividerColor: dark ? AppColors.lineDark : AppColors.lineLight,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryDark,
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
    );
  }
}
