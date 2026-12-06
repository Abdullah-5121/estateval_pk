import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The multicolour Google "G", drawn in code (no image asset needed).
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: CustomPaint(painter: _GPainter()));
}

class _GPainter extends CustomPainter {
  static const _blue = Color(0xFF4285F4), _red = Color(0xFFEA4335), _yellow = Color(0xFFFBBC05), _green = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final stroke = w * 0.2;
    final rect = Rect.fromCircle(center: s.center(Offset.zero), radius: w / 2 - stroke / 2);
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    const d = math.pi / 180;
    canvas.drawArc(rect, -135 * d, 90 * d, false, p(_red)); // top
    canvas.drawArc(rect, 135 * d, 90 * d, false, p(_yellow)); // left
    canvas.drawArc(rect, 45 * d, 90 * d, false, p(_green)); // bottom
    canvas.drawArc(rect, 0, 45 * d, false, p(_blue)); // right, down to the bar
    // blue bar of the G
    final y = s.height / 2;
    canvas.drawRect(Rect.fromLTRB(w * 0.5, y - stroke / 2, w - stroke / 2 + w * 0.02, y + stroke / 2), Paint()..color = _blue);
  }

  @override
  bool shouldRepaint(_GPainter o) => false;
}
