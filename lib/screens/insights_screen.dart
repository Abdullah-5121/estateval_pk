import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/constants.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';
import 'compare_screen.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});
  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  String _city = 'Lahore';

  /// SAMPLE series derived from placeholder rates - replace with real data.
  List<double> _series(String city) {
    final rates = kAreaRate[city]!.values;
    final base = rates.reduce((a, b) => a + b) / rates.length;
    return List.generate(12, (i) => base * (0.86 + 0.012 * i + 0.01 * math.sin(i * 1.7)));
  }

  List<String> _monthLabels() {
    const l = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
    final now = DateTime.now();
    return List.generate(12, (i) => l[DateTime(now.year, now.month - 11 + i).month - 1]);
  }

  @override
  Widget build(BuildContext context) {
    final series = _series(_city);
    final labels = _monthLabels();
    final change = (series.last / series.first - 1) * 100;
    final areas = kAreaRate[_city]!.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = areas.take(4).toList();
    final maxRate = top.first.value;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, kNavSpace + 16),
        children: [
          Text('Market Insights', style: ts(26, w: FontWeight.w700)),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kCities.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => PillChip(
                label: kCities[i],
                selected: _city == kCities[i],
                onTap: () => setState(() => _city = kCities[i]),
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            radius: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Avg price per Marla', style: ts(15, w: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('Last 12 months · sample data', style: ts(12, color: context.muted)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: context.softFill, borderRadius: BorderRadius.circular(10)),
                      child: Text('${change >= 0 ? '▲' : '▼'} ${change.abs().toStringAsFixed(1)}%',
                          style: ts(12, w: FontWeight.w700, color: AppColors.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(formatPkr(series.last), style: ts(20, w: FontWeight.w700, color: AppColors.primary)),
                const SizedBox(height: 14),
                _BarChart(values: series, labels: labels),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            radius: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Top areas by price', style: ts(15, w: FontWeight.w700)),
                const SizedBox(height: 14),
                for (final e in top)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(e.key, style: ts(13, w: FontWeight.w500)),
                            Text('${formatPkr(e.value)} / marla', style: ts(12, color: context.muted)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey('$_city-${e.key}'),
                            tween: Tween(begin: 0, end: e.value / maxRate),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOut,
                            builder: (_, v, __) => Stack(children: [
                              Container(height: 8, color: context.line),
                              FractionallySizedBox(
                                widthFactor: v,
                                child: Container(height: 8, color: AppColors.primary),
                              ),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            gradient: AppColors.hero,
            radius: 20,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CompareScreen())),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Compare two properties', style: ts(15, w: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text('See which one is the better deal', style: ts(12, color: AppColors.mint)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded, color: AppColors.accent),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.values, required this.labels});
  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final maxV = values.reduce(math.max);
    final minV = values.reduce(math.min);
    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 24 + (values[i] - minV) / (maxV - minV + 1) * 76),
                      duration: Duration(milliseconds: 450 + i * 40),
                      curve: Curves.easeOut,
                      builder: (_, h, __) => Container(
                        height: h,
                        decoration: BoxDecoration(
                          color: i == values.length - 1 ? AppColors.primary : AppColors.mint,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(labels[i], style: ts(10, color: context.muted)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
