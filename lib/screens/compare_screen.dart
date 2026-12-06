import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/glass.dart';
import '../models/valuation.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, this.initial});
  final ValuationRecord? initial;
  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  ValuationRecord? _a, _b;

  @override
  void initState() {
    super.initState();
    final h = context.read<AppState>().history;
    _a = widget.initial ?? (h.isNotEmpty ? h.first : null);
    for (final r in h) {
      if (r.id != _a?.id) {
        _b = r;
        break;
      }
    }
  }

  String _label(ValuationRecord r) => '${r.input.area} · ${r.input.sizeLabel} · ${formatPkr(r.result.price)}';

  @override
  Widget build(BuildContext context) {
    final history = context.watch<AppState>().history;

    if (history.length < 2) {
      return GlassScaffold(
        body: SafeArea(
          child: Column(
            children: [
              const Padding(padding: EdgeInsets.fromLTRB(24, 8, 24, 0), child: ScreenHeader(title: 'Compare')),
              Expanded(
                child: EmptyState(
                  icon: Icons.compare_arrows_rounded,
                  title: 'Need two valuations',
                  message: 'Run at least two valuations, then compare them side by side.',
                  actionLabel: 'Valuate a property',
                  onAction: () {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    context.read<AppState>().setTab(1);
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    final a = _a, b = _b;
    return GlassScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(title: 'Compare'),
              const SizedBox(height: 16),
              PickerField<ValuationRecord>(
                label: 'Property A',
                value: a,
                items: history,
                display: _label,
                onChanged: (v) => setState(() => _a = v),
              ),
              const SizedBox(height: 12),
              PickerField<ValuationRecord>(
                label: 'Property B',
                value: b,
                items: history,
                display: _label,
                onChanged: (v) => setState(() => _b = v),
              ),
              const SizedBox(height: 20),
              if (a != null && b != null) _table(context, a, b),
            ],
          ),
        ),
      ),
    );
  }

  Widget _table(BuildContext context, ValuationRecord a, ValuationRecord b) {
    final ra = a.result, rb = b.result;
    // Lower "vs area average" = better value relative to its neighbourhood.
    final win = ra.vsAreaPct == rb.vsAreaPct ? 0 : (ra.vsAreaPct < rb.vsAreaPct ? 1 : 2);
    String vs(PredictionResult r) =>
        '${r.vsAreaPct >= 0 ? '▲' : '▼'} ${r.vsAreaPct.abs().toStringAsFixed(0)}%';

    Widget row(String label, String x, String y, {int w = 0}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: Text(label, style: ts(12, color: context.muted))),
              Expanded(
                flex: 4,
                child: Text(x, style: ts(13, w: w == 1 ? FontWeight.w700 : FontWeight.w500, color: w == 1 ? AppColors.primary : null)),
              ),
              Expanded(
                flex: 4,
                child: Text(y, style: ts(13, w: w == 2 ? FontWeight.w700 : FontWeight.w500, color: w == 2 ? AppColors.primary : null)),
              ),
            ],
          ),
        );

    Widget div() => Divider(height: 1, color: context.line);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              const Expanded(flex: 3, child: SizedBox()),
              Expanded(flex: 4, child: Text('A', style: ts(14, w: FontWeight.w700))),
              Expanded(flex: 4, child: Text('B', style: ts(14, w: FontWeight.w700))),
            ]),
          ),
          div(),
          row('Location', '${a.input.area}\n${a.input.city}', '${b.input.area}\n${b.input.city}'),
          div(),
          row('Type', a.input.type, b.input.type),
          div(),
          row('Size', a.input.sizeLabel, b.input.sizeLabel),
          div(),
          row('Bed / Bath', '${a.input.bedrooms} / ${a.input.bathrooms}', '${b.input.bedrooms} / ${b.input.bathrooms}'),
          div(),
          row('Estimated value', formatPkr(ra.price), formatPkr(rb.price)),
          div(),
          row('Per Marla', formatPkr(ra.pricePerMarla), formatPkr(rb.pricePerMarla)),
          div(),
          row('vs Area avg', vs(ra), vs(rb), w: win),
          div(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              win == 0
                  ? 'Both are priced about the same relative to their areas.'
                  : '${win == 1 ? 'Property A' : 'Property B'} is the better value relative to its area average.',
              style: ts(12, w: FontWeight.w600, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
