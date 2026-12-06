import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../widgets/glass.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/property_widgets.dart';
import 'result_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final items = app.history;
    return GlassScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 14),
              child: ScreenHeader(
                title: 'Valuation History',
                trailing: items.isEmpty
                    ? null
                    : CircleIconButton(
                        icon: Icons.delete_outline_rounded,
                        onTap: () async {
                          final ok = await confirmDialog(context,
                              title: 'Clear history?',
                              message: 'All your past valuations will be removed.',
                              confirmLabel: 'Clear',
                              danger: true);
                          if (ok && context.mounted) context.read<AppState>().clearHistory();
                        },
                      ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const EmptyState(
                      icon: Icons.history_rounded,
                      title: 'No valuations yet',
                      message: 'Your valuations will appear here after you run one.')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final r = items[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Dismissible(
                            key: ValueKey(r.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(18)),
                              child: const Icon(Icons.delete_rounded, color: Colors.white),
                            ),
                            onDismissed: (_) => context.read<AppState>().deleteValuation(r.id),
                            child: ValuationTile(
                              record: r,
                              onTap: () => Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => ResultScreen(record: r))),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
