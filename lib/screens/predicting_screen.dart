import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../widgets/glass.dart';
import '../models/property.dart';
import '../services/predictor_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'result_screen.dart';

class PredictingScreen extends StatefulWidget {
  const PredictingScreen({super.key, required this.input});
  final PropertyInput input;
  @override
  State<PredictingScreen> createState() => _PredictingScreenState();
}

class _PredictingScreenState extends State<PredictingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _spin =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  Timer? _timer;
  int _step = 0;
  String? _error;
  bool _offline = false;

  static const _steps = ['Location & area factors', 'Property features', 'Running prediction model…'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _spin.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final app = context.read<AppState>();
    final nav = Navigator.of(context);
    setState(() {
      _error = null;
      _offline = false;
      _step = 0;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 550), (_) {
      if (mounted && _step < _steps.length - 1) setState(() => _step++);
    });
    try {
      final minWait = Future<void>.delayed(const Duration(milliseconds: 1800));
      final result = await app.predictOnline(widget.input);
      await minWait;
      if (!mounted) return;
      final rec = app.addValuation(widget.input, result);
      nav.pushReplacement(MaterialPageRoute(builder: (_) => ResultScreen(record: rec)));
    } on ModelOfflineException {
      _timer?.cancel();
      if (mounted) {
        setState(() {
          _offline = true;
          _error = 'Connect to the internet to get a price estimate';
        });
      }
    } catch (_) {
      _timer?.cancel();
      if (mounted) setState(() => _error = 'Could not get an estimate. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.of(context).maybePop()),
              Expanded(
                child: Center(
                  child: _error != null
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                                size: 56, color: _offline ? AppColors.warning : AppColors.danger),
                            const SizedBox(height: 16),
                            Text(_error!, textAlign: TextAlign.center, style: ts(16, w: FontWeight.w700)),
                            if (_offline) ...[
                              const SizedBox(height: 8),
                              Text(
                                'The price model runs online. Check your connection and try again. '
                                'If the server was asleep it can take up to a minute to wake up.',
                                textAlign: TextAlign.center,
                                style: ts(13, color: context.muted),
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(width: 180, child: PrimaryButton(label: 'Try again', onPressed: _run)),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(size: const Size(120, 120), painter: _RingPainter(context.line, false)),
                                  RotationTransition(
                                    turns: _spin,
                                    child: const CustomPaint(
                                        size: Size(120, 120), painter: _RingPainter(AppColors.primary, true)),
                                  ),
                                  const Icon(Icons.home_work_rounded, size: 40, color: AppColors.primary),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text('Analyzing the market…', style: ts(20, w: FontWeight.w700)),
                            const SizedBox(height: 8),
                            Text('Our ML model is estimating your property value',
                                textAlign: TextAlign.center, style: ts(13, color: context.muted)),
                            const SizedBox(height: 24),
                            AppCard(
                              child: Column(
                                children: [
                                  for (var i = 0; i < _steps.length; i++)
                                    Padding(
                                      padding: EdgeInsets.only(bottom: i == _steps.length - 1 ? 0 : 12),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 20,
                                            child: _step > i
                                                ? const Icon(Icons.check_circle_rounded, size: 18, color: AppColors.primary)
                                                : _step == i
                                                    ? const SizedBox(
                                                        width: 16,
                                                        height: 16,
                                                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                                      )
                                                    : Icon(Icons.radio_button_unchecked_rounded, size: 18, color: context.muted),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(_steps[i],
                                              style: ts(14, w: FontWeight.w500, color: _step >= i ? null : context.muted)),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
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

class _RingPainter extends CustomPainter {
  const _RingPainter(this.color, this.arc);
  final Color color;
  final bool arc;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(6);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = color;
    if (arc) {
      canvas.drawArc(rect, -math.pi / 2, 2.4, false, paint);
    } else {
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.color != color || old.arc != arc;
}
