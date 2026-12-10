import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colour tokens. 2.0 uses a "glass" look: translucent panels over a soft gradient background.
class AppColors {
  AppColors._();
  static const primary = Color(0xFF0E7C66);
  static const primaryBright = Color(0xFF17B08F);
  static const primaryDark = Color(0xFF0A2E28);
  static const primarySoft = Color(0xFFDDF3EC);
  static const accent = Color(0xFFF4B942);
  static const danger = Color(0xFFD64545);
  static const warning = Color(0xFFB7791F);
  static const mint = Color(0xFFBFE3DA);
  static const heroTop = Color(0xFF12967D);
  static const violet = Color(0xFF6C5CE7);
  static const sky = Color(0xFF3B9BE0);

  static const bgLight = Color(0xFFE6F5EF);
  static const surfaceLight = Colors.white;
  static const textLight = Color(0xFF0F1F1B);
  static const mutedLight = Color(0xFF5B6E69);
  static const lineLight = Color(0x1A0F2A24);

  static const bgDark = Color(0xFF07110F);
  static const surfaceDark = Color(0xFF11201C);
  static const textDark = Color(0xFFEFF7F4);
  static const mutedDark = Color(0xFF9DB3AD);
  static const lineDark = Color(0x1FFFFFFF);

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF17B08F), Color(0xFF0E7C66), Color(0xFF0A4D52)],
  );

  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF19B895), Color(0xFF0E7C66)],
  );
}

extension AppThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.bgDark : AppColors.bgLight;

  /// Glass panel fill (translucent). Use [solid] where an opaque colour is needed.
  Color get surface => isDark ? const Color(0x14FFFFFF) : const Color(0x73FFFFFF);
  Color get solid => isDark ? AppColors.surfaceDark : Colors.white;
  Color get glassBorder => isDark ? const Color(0x26FFFFFF) : const Color(0xCCFFFFFF);
  Color get textColor => isDark ? AppColors.textDark : AppColors.textLight;
  Color get muted => isDark ? AppColors.mutedDark : AppColors.mutedLight;
  Color get line => isDark ? AppColors.lineDark : AppColors.lineLight;
  Color get softFill => isDark ? const Color(0x2612967D) : const Color(0x240E7C66);
}

/// Inter text style shortcut. Colour is inherited unless given.
TextStyle ts(double size, {FontWeight w = FontWeight.w400, Color? color, double? height}) =>
    GoogleFonts.inter(fontSize: size, fontWeight: w, color: color, height: height);

/// Soft slide + fade used for every screen change.
class SoftPageTransitions extends PageTransitionsBuilder {
  const SoftPageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}

class AppTheme {
  AppTheme._();
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    final base = ThemeData(brightness: b, useMaterial3: true);
    final text = dark ? AppColors.textDark : AppColors.textLight;
    final solid = dark ? AppColors.surfaceDark : AppColors.surfaceLight;
    return base.copyWith(
      scaffoldBackgroundColor: dark ? AppColors.bgDark : AppColors.bgLight,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: b)
          .copyWith(primary: AppColors.primary, surface: solid),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(bodyColor: text, displayColor: text),
      dividerColor: dark ? AppColors.lineDark : AppColors.lineLight,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: SoftPageTransitions(),
        TargetPlatform.iOS: SoftPageTransitions(),
        TargetPlatform.windows: SoftPageTransitions(),
        TargetPlatform.macOS: SoftPageTransitions(),
        TargetPlatform.linux: SoftPageTransitions(),
      }),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF1B3A33) : AppColors.primaryDark,
        contentTextStyle: GoogleFonts.inter(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: solid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: solid,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
    );
  }
}
