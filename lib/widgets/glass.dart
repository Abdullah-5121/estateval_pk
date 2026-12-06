import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Extra space the floating bottom bar needs at the end of scrolling tab pages.
const double kNavSpace = 104;

/// Soft gradient + colour blobs behind every screen. Static, so it is painted once
/// (it sits in its own repaint layer and does not repaint while content scrolls).
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key});

  Widget _blob(Alignment at, double size, Color color, double alpha) => Align(
        alignment: at,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return RepaintBoundary(
      child: SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? const [Color(0xFF06100E), Color(0xFF0A1A1F), Color(0xFF0D1426)]
                  : const [Color(0xFFE2F6EE), Color(0xFFE8F1FB), Color(0xFFF2EFFF)],
            ),
          ),
          child: Stack(
            children: [
              _blob(const Alignment(-1.1, -0.85), 380, AppColors.primaryBright, dark ? 0.34 : 0.30),
              _blob(const Alignment(1.2, -0.15), 340, AppColors.violet, dark ? 0.26 : 0.16),
              _blob(const Alignment(-0.7, 1.15), 400, AppColors.accent, dark ? 0.14 : 0.20),
              _blob(const Alignment(1.0, 0.95), 300, AppColors.sky, dark ? 0.18 : 0.14),
            ],
          ),
        ),
      ),
    );
  }
}

/// Scaffold with the glass background. Same idea as [Scaffold] with fewer options.
class GlassScaffold extends StatelessWidget {
  const GlassScaffold({super.key, required this.body, this.bottomNavigationBar, this.extendBody = false});
  final Widget body;
  final Widget? bottomNavigationBar;
  final bool extendBody;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: AuroraBackground()),
        Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: extendBody,
          body: body,
          bottomNavigationBar: bottomNavigationBar,
        ),
      ],
    );
  }
}

/// The glass look: translucent fill, light border, soft shadow. Optional real blur
/// (use it only for a few static surfaces such as the bottom bar and dialogs).
BoxDecoration glassDecoration(BuildContext context, {double radius = 20, bool shadow = false, Color? fill}) {
  final dark = context.isDark;
  return BoxDecoration(
    color: fill ?? context.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: context.glassBorder),
    boxShadow: shadow
        ? [
            BoxShadow(
              color: (dark ? Colors.black : AppColors.primaryDark).withValues(alpha: dark ? 0.35 : 0.10),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ]
        : null,
  );
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 24,
    this.padding = EdgeInsets.zero,
    this.sigma = 18,
  });
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double sigma;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: dark ? const Color(0x33101C19) : const Color(0xB3FFFFFF),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: context.glassBorder),
          ),
          child: child,
        ),
      ),
    );
  }
}
