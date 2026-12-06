import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../widgets/glass.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

class _Slide {
  const _Slide(this.icon, this.title, this.body, this.colors);
  final IconData icon;
  final String title, body;
  final List<Color> colors;
}

const _slides = [
  _Slide(Icons.home_work_rounded, 'Instant Property Valuation',
      'Get an AI-powered price estimate for homes across Pakistan in seconds.',
      [Color(0xFFD5F0E8), Color(0xFF9ED8C6)]),
  _Slide(Icons.insights_rounded, 'Know the Market',
      'Explore price trends and top areas in Lahore, Islamabad, Karachi and more.',
      [Color(0xFFE3F3EE), Color(0xFFA9DCCB)]),
  _Slide(Icons.bookmark_added_rounded, 'Save & Compare',
      'Save listings, keep your valuation history and compare properties side by side.',
      [Color(0xFFDDF3EC), Color(0xFF8FD3BF)]),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _finish() {
    context.read<AppState>().completeOnboarding();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _next() {
    if (_page == _slides.length - 1) {
      _finish();
    } else {
      _ctrl.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _slides.length - 1;
    return GlassScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: Text('Skip', style: ts(15, w: FontWeight.w600, color: AppColors.primary)),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _ctrl,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    final s = _slides[i];
                    return Column(
                      children: [
                        Container(
                          height: 300,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: s.colors,
                            ),
                          ),
                          child: Icon(s.icon, size: 120, color: AppColors.primaryDark.withOpacity(0.85)),
                        ),
                        const SizedBox(height: 32),
                        Text(s.title, textAlign: TextAlign.center, style: ts(26, w: FontWeight.w700)),
                        const SizedBox(height: 12),
                        Text(s.body, textAlign: TextAlign.center, style: ts(15, color: context.muted, height: 1.45)),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? AppColors.primary : context.line,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: last ? 'Get Started' : 'Next', onPressed: _next),
            ],
          ),
        ),
      ),
    );
  }
}
