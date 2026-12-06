import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/property.dart';

/// Illustrated "photo" for a listing, drawn in code (no image files, works offline).
/// The scene depends on the property type (house / flat / plot), the city colours,
/// the size, and a seed from the listing id so every listing looks different.
class PropertyArt extends StatelessWidget {
  const PropertyArt({super.key, required this.listing, this.height = 170, this.variant = 0, this.child});
  final Listing listing;
  final double height;
  final int variant;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ArtPainter(
            seed: listing.id.hashCode + variant * 7919,
            type: listing.type,
            city: listing.city,
            marla: listing.marla,
          ),
          child: child ?? const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter({required this.seed, required this.type, required this.city, required this.marla});
  final int seed;
  final String type, city;
  final double marla;

  static const _skies = [
    [Color(0xFF63B8E8), Color(0xFFDDF3FF)], // day
    [Color(0xFFFF8F6B), Color(0xFFFFE0B0)], // sunset
    [Color(0xFF8DB4F5), Color(0xFFFFE6D6)], // morning
    [Color(0xFF1C2A5E), Color(0xFF6575B8)], // dusk
  ];

  Color get _roof {
    switch (city) {
      case 'Lahore':
        return const Color(0xFFB5523B);
      case 'Islamabad':
        return const Color(0xFF3F6B5B);
      case 'Karachi':
        return const Color(0xFF2F6FB0);
      default:
        return const Color(0xFF8A5A3C);
    }
  }

  Color get _grass {
    switch (city) {
      case 'Karachi':
        return const Color(0xFF7DB86A);
      case 'Islamabad':
        return const Color(0xFF3E9E5A);
      default:
        return const Color(0xFF58AE5B);
    }
  }

  @override
  void paint(Canvas canvas, Size s) {
    final r = math.Random(seed);
    final w = s.width, h = s.height;
    final sky = _skies[seed.abs() % _skies.length];
    final night = seed.abs() % _skies.length == 3;

    // sky
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: sky)
            .createShader(Offset.zero & s),
    );

    // stars (dusk only)
    if (night) {
      final star = Paint()..color = Colors.white.withValues(alpha: 0.8);
      for (var i = 0; i < 14; i++) {
        canvas.drawCircle(Offset(r.nextDouble() * w, r.nextDouble() * h * 0.45), 0.8 + r.nextDouble() * 1.2, star);
      }
    }

    // sun / moon with glow
    final sun = Offset(w * (0.14 + 0.72 * r.nextDouble()), h * (0.20 + 0.12 * r.nextDouble()));
    final sunColor = night ? const Color(0xFFF4F1D8) : const Color(0xFFFFF1B0);
    canvas.drawCircle(
      sun,
      h * 0.22,
      Paint()
        ..shader = RadialGradient(colors: [sunColor.withValues(alpha: 0.55), sunColor.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: sun, radius: h * 0.22)),
    );
    canvas.drawCircle(sun, h * 0.075, Paint()..color = sunColor);

    // clouds
    final cloud = Paint()..color = Colors.white.withValues(alpha: night ? 0.18 : 0.75);
    for (var i = 0; i < 2; i++) {
      final cx = w * (0.1 + 0.6 * r.nextDouble()), cy = h * (0.12 + 0.2 * r.nextDouble());
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: w * 0.2, height: h * 0.06), cloud);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.05, cy - h * 0.025), width: w * 0.12, height: h * 0.06), cloud);
    }

    // far hills
    final groundY = h * 0.76;
    final hills = Path()..moveTo(0, groundY);
    hills.cubicTo(w * 0.15, h * (0.52 + 0.08 * r.nextDouble()), w * 0.32, h * 0.62, w * 0.5, h * 0.64);
    hills.cubicTo(w * 0.7, h * 0.66, w * 0.82, h * (0.5 + 0.08 * r.nextDouble()), w, h * 0.6);
    hills.lineTo(w, groundY);
    hills.close();
    canvas.drawPath(hills, Paint()..color = _grass.withValues(alpha: 0.45));

    // ground
    final groundRect = Rect.fromLTWH(0, groundY, w, h - groundY);
    canvas.drawRect(
      groundRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_grass, Color.lerp(_grass, const Color(0xFF1E5A38), 0.55)!],
        ).createShader(groundRect),
    );

    if (type == 'Flat') {
      _flat(canvas, s, r, groundY, night);
    } else if (type == 'Plot') {
      _plot(canvas, s, r, groundY);
    } else {
      _house(canvas, s, r, groundY, night);
    }
  }

  void _tree(Canvas c, double x, double groundY, double size) {
    c.drawRect(Rect.fromLTWH(x - size * 0.06, groundY - size * 0.45, size * 0.12, size * 0.45),
        Paint()..color = const Color(0xFF6B4A32));
    final leaf = Paint()..color = const Color(0xFF2F8F4E);
    c.drawCircle(Offset(x, groundY - size * 0.62), size * 0.3, leaf);
    c.drawCircle(Offset(x - size * 0.2, groundY - size * 0.48), size * 0.22, Paint()..color = const Color(0xFF3AA25C));
    c.drawCircle(Offset(x + size * 0.2, groundY - size * 0.5), size * 0.22, Paint()..color = const Color(0xFF278046));
  }

  void _house(Canvas c, Size s, math.Random r, double groundY, bool night) {
    final w = s.width, h = s.height;
    final big = marla >= 10;
    final bw = w * (big ? 0.46 : 0.38);
    final storeys = big ? 2 : 1;
    final sh = h * 0.2;
    final bh = sh * storeys;
    final x = w * 0.5 - bw / 2 + (r.nextDouble() - 0.5) * w * 0.06;
    final top = groundY - bh;

    _tree(c, x - w * 0.09, groundY + 2, h * 0.5);
    if (marla >= 7) _tree(c, x + bw + w * 0.08, groundY + 2, h * 0.42);

    // garage block for 1 kanal and above
    if (marla >= 20) {
      final gw = bw * 0.36, gh = sh * 0.9;
      final gx = x + bw;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(gx, groundY - gh, gw, gh), const Radius.circular(3)),
          Paint()..color = const Color(0xFFEFE6D6));
      c.drawRect(Rect.fromLTWH(gx - 3, groundY - gh - 7, gw + 6, 8), Paint()..color = _roof);
      c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(gx + gw * 0.12, groundY - gh * 0.72, gw * 0.76, gh * 0.72), const Radius.circular(3)),
          Paint()..color = const Color(0xFF8C98A6));
    }

    // wall
    final wall = Paint()..color = const Color(0xFFF7F0E4);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, top, bw, bh), const Radius.circular(4)), wall);
    // side shade
    c.drawRect(Rect.fromLTWH(x + bw * 0.78, top, bw * 0.22, bh), Paint()..color = Colors.black.withValues(alpha: 0.06));

    // roof
    final roof = Path()
      ..moveTo(x - 9, top + 1)
      ..lineTo(x + bw / 2, top - h * 0.17)
      ..lineTo(x + bw + 9, top + 1)
      ..close();
    c.drawPath(roof, Paint()..color = _roof);
    c.drawPath(
        Path()
          ..moveTo(x + bw / 2, top - h * 0.17)
          ..lineTo(x + bw + 9, top + 1)
          ..lineTo(x + bw / 2, top + 1)
          ..close(),
        Paint()..color = Colors.black.withValues(alpha: 0.12));
    // chimney
    c.drawRect(Rect.fromLTWH(x + bw * 0.74, top - h * 0.17, bw * 0.08, h * 0.11), Paint()..color = const Color(0xFF9A6B55));

    // windows
    final glass = Paint()..color = night ? const Color(0xFFFFE08A) : const Color(0xFF9DD4F2);
    final frame = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    void window(double wx, double wy, double ww, double wh) {
      final rect = Rect.fromLTWH(wx, wy, ww, wh);
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)), glass);
      c.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)), frame);
      c.drawLine(Offset(wx + ww / 2, wy), Offset(wx + ww / 2, wy + wh), frame);
    }

    final ww = bw * 0.17, wh = sh * 0.46;
    for (var st = 0; st < storeys; st++) {
      final wy = top + st * sh + sh * 0.22;
      window(x + bw * 0.12, wy, ww, wh);
      window(x + bw * 0.71, wy, ww, wh);
      if (st == 0 && storeys == 2) {
        window(x + bw * 0.415, wy, ww, wh);
      }
    }

    // door on the ground floor
    final dw = bw * 0.17, dh = sh * 0.66;
    final dx = x + bw / 2 - dw / 2, dy = groundY - dh;
    if (storeys == 1) {
      c.drawRRect(RRect.fromRectAndCorners(Rect.fromLTWH(dx, dy, dw, dh), topLeft: const Radius.circular(5), topRight: const Radius.circular(5)),
          Paint()..color = const Color(0xFF7A4B2E));
      c.drawCircle(Offset(dx + dw * 0.78, dy + dh * 0.55), 1.8, Paint()..color = const Color(0xFFF4B942));
    } else {
      // porch for two-storey homes
      c.drawRRect(
          RRect.fromRectAndCorners(Rect.fromLTWH(dx - 5, dy, dw + 10, dh), topLeft: const Radius.circular(6), topRight: const Radius.circular(6)),
          Paint()..color = const Color(0xFF7A4B2E));
    }

    // path to the door
    final path = Path()
      ..moveTo(x + bw / 2 - dw * 0.5, groundY)
      ..lineTo(x + bw / 2 + dw * 0.5, groundY)
      ..lineTo(x + bw / 2 + dw * 1.5, s.height)
      ..lineTo(x + bw / 2 - dw * 1.5, s.height)
      ..close();
    c.drawPath(path, Paint()..color = const Color(0xFFE7D9BF).withValues(alpha: 0.9));

    // fence
    final fence = Paint()..color = Colors.white.withValues(alpha: 0.9);
    final fy = groundY + 6;
    for (var fx = w * 0.04; fx < w; fx += w * 0.045) {
      if ((fx - (x + bw / 2)).abs() < dw * 1.4) continue;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(fx, fy, w * 0.016, h * 0.075), const Radius.circular(2)), fence);
    }
  }

  void _flat(Canvas c, Size s, math.Random r, double groundY, bool night) {
    final w = s.width, h = s.height;
    final tw = w * 0.26;
    final tx = w * 0.5 - tw / 2;
    final th = h * 0.6;
    final top = groundY - th;

    // back tower
    c.drawRRect(
      RRect.fromRectAndCorners(Rect.fromLTWH(tx - w * 0.2, groundY - th * 0.7, tw * 0.8, th * 0.7), topLeft: const Radius.circular(4), topRight: const Radius.circular(4)),
      Paint()..color = const Color(0xFFC9D6E6),
    );
    c.drawRRect(
      RRect.fromRectAndCorners(Rect.fromLTWH(tx + tw + w * 0.04, groundY - th * 0.55, tw * 0.75, th * 0.55), topLeft: const Radius.circular(4), topRight: const Radius.circular(4)),
      Paint()..color = const Color(0xFFD7E1EE),
    );

    // main tower
    final body = Rect.fromLTWH(tx, top, tw, th);
    c.drawRRect(
      RRect.fromRectAndCorners(body, topLeft: const Radius.circular(6), topRight: const Radius.circular(6)),
      Paint()
        ..shader = const LinearGradient(colors: [Color(0xFFF1F5FA), Color(0xFFD9E3F0)]).createShader(body),
    );
    c.drawRect(Rect.fromLTWH(tx, top - 8, tw, 8), Paint()..color = _roof);
    // antenna
    c.drawLine(Offset(tx + tw * 0.7, top - 8), Offset(tx + tw * 0.7, top - 22),
        Paint()..color = const Color(0xFF7A8794)..strokeWidth = 2);

    // window grid
    const rows = 7, cols = 3;
    final cw = tw * 0.2, ch = th / (rows + 1) * 0.55;
    for (var i = 0; i < rows; i++) {
      for (var j = 0; j < cols; j++) {
        final lit = night ? r.nextDouble() > 0.35 : r.nextDouble() > 0.8;
        final col = lit ? const Color(0xFFFFE08A) : const Color(0xFF8EC5EB);
        final wx = tx + tw * 0.12 + j * (tw * 0.29);
        final wy = top + th * 0.07 + i * (th / (rows + 0.3));
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(wx, wy, cw, ch), const Radius.circular(2)), Paint()..color = col);
        // balcony line
        c.drawRect(Rect.fromLTWH(wx - 2, wy + ch, cw + 4, 2), Paint()..color = Colors.white.withValues(alpha: 0.9));
      }
    }
    // entrance
    c.drawRRect(
      RRect.fromRectAndCorners(Rect.fromLTWH(tx + tw * 0.38, groundY - th * 0.1, tw * 0.24, th * 0.1), topLeft: const Radius.circular(4), topRight: const Radius.circular(4)),
      Paint()..color = const Color(0xFF3F5A73),
    );

    _tree(c, tx - w * 0.07, groundY + 2, h * 0.4);
    _tree(c, tx + tw + w * 0.1, groundY + 2, h * 0.36);
  }

  void _plot(Canvas c, Size s, math.Random r, double groundY) {
    final w = s.width, h = s.height;
    // plot boundary (perspective quad on the grass)
    final q = Path()
      ..moveTo(w * 0.22, groundY + h * 0.02)
      ..lineTo(w * 0.78, groundY + h * 0.02)
      ..lineTo(w * 0.92, h * 0.97)
      ..lineTo(w * 0.08, h * 0.97)
      ..close();
    c.drawPath(q, Paint()..color = Colors.white.withValues(alpha: 0.18));
    c.drawPath(
      q,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
    // corner pegs
    final peg = Paint()..color = const Color(0xFFF4B942);
    for (final p in [
      Offset(w * 0.22, groundY + h * 0.02),
      Offset(w * 0.78, groundY + h * 0.02),
      Offset(w * 0.92, h * 0.97),
      Offset(w * 0.08, h * 0.97),
    ]) {
      c.drawCircle(p, 4.5, peg);
    }
    // trees in the background
    _tree(c, w * 0.12, groundY + 2, h * 0.42);
    _tree(c, w * 0.88, groundY + 2, h * 0.5);
    _tree(c, w * 0.72, groundY, h * 0.28);

    // FOR SALE sign
    final sx = w * 0.5, sy = groundY + h * 0.02;
    c.drawRect(Rect.fromLTWH(sx - 2, sy - h * 0.22, 4, h * 0.24), Paint()..color = const Color(0xFF6B4A32));
    final board = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(sx, sy - h * 0.27), width: w * 0.24, height: h * 0.15), const Radius.circular(5));
    c.drawRRect(board, Paint()..color = Colors.white);
    c.drawRRect(
        board,
        Paint()
          ..color = _roof
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4);
    final tp = TextPainter(
      text: TextSpan(
        text: 'FOR SALE',
        style: TextStyle(color: _roof, fontSize: math.max(9, h * 0.06), fontWeight: FontWeight.w800, letterSpacing: 0.4),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(sx - tp.width / 2, sy - h * 0.27 - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _ArtPainter old) =>
      old.seed != seed || old.type != type || old.city != city || old.marla != marla;
}
