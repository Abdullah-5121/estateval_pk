import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/fx.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';
import 'verify_email_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1900), _go);
  }

  void _go() {
    if (!mounted) return;
    final s = context.read<AppState>();
    final Widget next = !s.onboardingSeen
        ? const OnboardingScreen()
        : (s.loggedIn ? (s.needsEmailVerification ? const VerifyEmailScreen() : const MainShell()) : const LoginScreen());
    Navigator.of(context).pushReplacement(fadeRoute(next));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF12967D), Color(0xFF04191A)],
            ),
          ),
          child: Stack(children: [
          Positioned(
            top: -90,
            right: -70,
            child: Pulse(child: Container(width: 260, height: 260, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accent.withValues(alpha: 0.16)))),
          ),
          Positioned(
            bottom: -110,
            left: -80,
            child: Pulse(child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.violet.withValues(alpha: 0.18)))),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.7, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutBack,
                  builder: (c, v, child) =>
                      Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.scale(scale: v, child: child)),
                  child: Column(
                    children: [
                      const Floating(child: BrandMark(size: 108)),
                      const SizedBox(height: 20),
                      Text('EstateVal PK', style: ts(34, w: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text("Know your property's true worth", style: ts(15, color: AppColors.mint)),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Text('Powered by Machine Learning',
                      style: ts(12, w: FontWeight.w500, color: const Color(0xFF8CC9BB))),
                ),
              ],
            ),
          ),
          ]),
        ),
      ),
    );
  }
}
