import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import 'coming_soon_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'saved_screen.dart';
import 'valuation_form_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.select<AppState, int>((s) => s.tab);
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: [
          const HomeScreen(),
          const ValuationFormScreen(),
          // Placeholders: replaced by real screens in Week 6 (Insights, Profile).
          const ComingSoonScreen(title: 'Insights', icon: Icons.bar_chart_rounded, week: 6),
          // Week 5: History and Saved are reachable from the Profile placeholder until Week 6.
          ComingSoonScreen(
            title: 'Profile',
            icon: Icons.person_rounded,
            week: 6,
            showLogout: true,
            actions: [
              ComingSoonAction('Valuation history', (_) => const HistoryScreen()),
              ComingSoonAction('Saved items', (_) => const SavedScreen()),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(index: tab, onTap: context.read<AppState>().setTab),
    );
  }
}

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
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onTap(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: i == index ? context.softFill : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              i == index ? _items[i].$2 : _items[i].$1,
                              size: 24,
                              color: i == index ? AppColors.primary : context.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _items[i].$3,
                            style: ts(11,
                                w: i == index ? FontWeight.w600 : FontWeight.w500,
                                color: i == index ? AppColors.primary : context.muted),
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
