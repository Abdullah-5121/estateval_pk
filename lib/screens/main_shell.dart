import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/glass.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'profile_screen.dart';
import 'valuation_form_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.select<AppState, int>((s) => s.tab);
    return GlassScaffold(
      extendBody: true,
      body: IndexedStack(
        index: tab,
        children: const [HomeScreen(), ValuationFormScreen(), InsightsScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: _BottomNav(index: tab, onTap: context.read<AppState>().setTab),
    );
  }
}

/// Floating glass pill. The selected item grows a gradient capsule with its label.
class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.price_change_outlined, Icons.price_change_rounded, 'Valuate'),
    (Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'Insights'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        child: GlassPanel(
          radius: 32,
          sigma: 22,
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  flex: i == index ? 5 : 3,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      FocusManager.instance.primaryFocus?.unfocus(); // close the keyboard when switching tabs
                      if (i != index) HapticFeedback.selectionClick();
                      onTap(i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: i == index ? AppColors.brand : null,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: i == index
                            ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 5))]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                            child: Icon(
                              i == index ? _items[i].$2 : _items[i].$1,
                              key: ValueKey(i == index),
                              size: 24,
                              color: i == index ? Colors.white : context.muted,
                            ),
                          ),
                          if (i == index)
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: Text(
                                  _items[i].$3,
                                  maxLines: 1,
                                  overflow: TextOverflow.fade,
                                  softWrap: false,
                                  style: ts(13, w: FontWeight.w700, color: Colors.white),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
