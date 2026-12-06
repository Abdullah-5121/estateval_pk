import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';

/// Full-screen "signing in" experience: blurred glass, a spinning gradient ring around the
/// logo, rotating status lines and, when [success] turns true, a check mark that pops in.
class AuthProgress extends StatefulWidget {
  const AuthProgress({super.key, required this.messages, required this.success, this.successText = 'Welcome!'});
  final List<String> messages;
  final bool success;
  final String successText;

  @override
  State<AuthProgress> createState() => _AuthProgressState();
}

class _AuthProgressState extends State<AuthProgress> with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  late final AnimationController _ok = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  Timer? _timer;
  int _msg = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1800), (_) {
      if (mounted && !widget.success && _msg < widget.messages.length - 1) setState(() => _msg++);
    });
  }

  @override
  void didUpdateWidget(AuthProgress old) {
    super.didUpdateWidget(old);
    if (widget.success && !old.success) {
      _spin.stop();
      _ok.forward();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _spin.dispose();
    _pulse.dispose();
    _ok.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Container(
        color: (dark ? Colors.black : Colors.white).withValues(alpha: dark ? 0.55 : 0.6),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 150,
              height: 150,
              child: AnimatedBuilder(
                animation: Listenable.merge([_spin, _pulse, _ok]),
                builder: (context, _) {
                  final ok = Curves.elasticOut.transform(_ok.value);
                  return Stack(alignment: Alignment.center, children: [
                    CustomPaint(
                      size: const Size(150, 150),
                      painter: _RingPainter(angle: _spin.value * 2 * math.pi, done: _ok.value),
                    ),
                    Transform.scale(
                      scale: 1 + 0.06 * _pulse.value - 0.0 * ok,
                      child: widget.success
                          ? Transform.scale(
                              scale: ok,
                              child: Container(
                                width: 84,
                                height: 84,
                                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.brand),
                                child: const Icon(Icons.check_rounded, color: Colors.white, size: 54),
                              ),
                            )
                          : const BrandMark(size: 72),
                    ),
                  ]);
                },
              ),
            ),
            const SizedBox(height: 28),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (c, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a), child: c),
              ),
              child: Text(
                widget.success ? widget.successText : widget.messages[_msg],
                key: ValueKey(widget.success ? -1 : _msg),
                style: ts(17, w: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 6),
            Text(widget.success ? 'Taking you in…' : 'This only takes a moment', style: ts(13, color: context.muted)),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.angle, required this.done});
  final double angle, done;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 8;
    final rect = Rect.fromCircle(center: c, radius: r);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = AppColors.primary.withValues(alpha: 0.14);
    canvas.drawCircle(c, r, track);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: const [Color(0x0019B895), AppColors.primaryBright, AppColors.accent],
        stops: const [0.0, 0.7, 1.0],
        transform: GradientRotation(angle),
      ).createShader(rect);
    final sweep = done > 0 ? 2 * math.pi * done : math.pi * 1.5;
    canvas.drawArc(rect, angle, sweep, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.angle != angle || o.done != done;
}
