import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/glass.dart';
import '../models/valuation.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/fx.dart';
import 'compare_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.record});
  final ValuationRecord record;

  void _share(BuildContext context) {
    final i = record.input, r = record.result;
    final text = 'EstateVal PK estimate\n'
        '${i.area}, ${i.city}\n'
        '${i.summary}\n'
        'Estimated value: ${formatPkrLong(r.price)} '
        '(range ${formatCompact(r.low)} - ${formatCompact(r.high)})'
        '${r.isPlaceholder ? '\n(Demo estimate)' : ''}';
    Clipboard.setData(ClipboardData(text: text));
    toast(context, 'Summary copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppState>();
    final i = record.input, r = record.result;
    final pct = r.vsAreaPct;
    final higher = pct >= 0;

    return GlassScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeader(
                title: 'Valuation Result',
                trailing: CircleIconButton(icon: Icons.share_outlined, onTap: () => _share(context)),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: AppColors.danger, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${i.area}, ${i.city}', style: ts(14, w: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(i.summary, style: ts(12, color: context.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: stagger(1),
                child: AppCard(
                gradient: AppColors.hero,
                radius: 24,
                shadow: true,
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      Text('ESTIMATED VALUE', style: ts(12, w: FontWeight.w600, color: AppColors.mint)),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: CountUp(
                          value: r.price,
                          duration: const Duration(milliseconds: 1400),
                          builder: (_, v) => Text(formatPkrLong(v), style: ts(34, w: FontWeight.w800, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Model confidence', style: ts(12, color: AppColors.mint)),
                          Text('${(r.confidence * 100).round()}%', style: ts(12, w: FontWeight.w700, color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: r.confidence.clamp(0.0, 1.0)),
                          duration: const Duration(milliseconds: 1200),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, __) => LinearProgressIndicator(
                            value: v,
                            minHeight: 8,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ),
              const SizedBox(height: 14),
              AppCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Price range', style: ts(13, w: FontWeight.w500, color: context.muted)),
                        Text('${formatCompact(r.low)} — ${formatCompact(r.high)}', style: ts(13, w: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _RangeBar(result: r),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Per Marla', style: ts(12, color: context.muted)),
                          const SizedBox(height: 2),
                          Text(formatPkr(r.pricePerMarla), style: ts(16, w: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('vs Area avg', style: ts(12, color: context.muted)),
                          const SizedBox(height: 2),
                          Text('${higher ? '▲' : '▼'} ${pct.abs().toStringAsFixed(0)}% ${higher ? 'higher' : 'lower'}',
                              style: ts(16, w: FontWeight.w700, color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (r.isPlaceholder) ...[
                const SizedBox(height: 14),
                AppCard(
                  color: context.softFill,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Offline estimate - the model server could not be reached, so this uses the built-in area-rate formula. Try again when online.',
                          style: ts(12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: record.saved ? 'Saved' : 'Save',
                      icon: record.saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      onPressed: () => context.read<AppState>().toggleValuationSaved(record),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Compare',
                      outlined: true,
                      icon: Icons.compare_arrows_rounded,
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => CompareScreen(initial: record))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Center(
                child: Text('Estimates are indicative and not a formal valuation.',
                    style: ts(11, color: context.muted)),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text('Model: ${record.result.modelName}', style: ts(11, color: context.muted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.result});
  final PredictionResult result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    return LayoutBuilder(builder: (c, cons) {
      final w = cons.maxWidth;
      double pos(double x) => ((x - r.price * 0.75) / (r.price * 0.5)).clamp(0.0, 1.0);
      final l = pos(r.low) * w, h = pos(r.high) * w, m = pos(r.price) * w;
      return SizedBox(
        height: 18,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 5,
              child: Container(height: 8, decoration: BoxDecoration(color: context.line, borderRadius: BorderRadius.circular(4))),
            ),
            Positioned(
              left: l,
              top: 5,
              child: Container(
                width: (h - l).clamp(0.0, w),
                height: 8,
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            Positioned(
              left: m - 9,
              top: 0,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                  border: Border.all(color: context.surface, width: 3),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
