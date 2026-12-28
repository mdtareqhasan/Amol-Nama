import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/paper_theme.dart';

/// Reusable Islamic decorations drawn in code (crisp at any density, no
/// photo assets): subtle geometric pattern, pointed-arch frames, a mosque
/// silhouette, crescent + lantern and botanical corners. The matching PNG
/// artwork lives in `assets/images/` (see tool/generate_ui_assets.py) and is
/// used for the large hero illustrations.

/// Very low-contrast geometric Islamic pattern painted behind content.
class IslamicPatternPainter extends CustomPainter {
  const IslamicPatternPainter({
    this.color = PaperPalette.emerald,
    this.opacity = 0.055,
  });

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: opacity);
    const step = 44.0;
    final r = step * 0.42;
    for (var row = 0; row * step < size.height + step; row++) {
      for (var col = 0; col * step < size.width + step; col++) {
        final cx = col * step + (row.isOdd ? step / 2 : 0);
        final cy = row * step;
        final diamond = Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r, cy)
          ..lineTo(cx, cy + r)
          ..lineTo(cx - r, cy)
          ..close();
        canvas.drawPath(diamond, paint);
        final inner = r * 0.55;
        final square = Path()
          ..moveTo(cx - inner, cy - inner)
          ..lineTo(cx + inner, cy - inner)
          ..lineTo(cx + inner, cy + inner)
          ..lineTo(cx - inner, cy + inner)
          ..close();
        canvas.drawPath(square, paint);
      }
    }
  }

  @override
  bool shouldRepaint(IslamicPatternPainter old) =>
      old.color != color || old.opacity != opacity;
}

/// Full-bleed subtle pattern layer. Keep behind content only.
class IslamicPattern extends StatelessWidget {
  const IslamicPattern({super.key, this.opacity = 0.055, this.color});

  final double opacity;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: IslamicPatternPainter(
        color: color ?? PaperPalette.emerald,
        opacity: opacity,
      ),
      child: const SizedBox.expand(),
    );
  }
}

/// Pointed-arch outline (double line, antique gold) — frame for heroes,
/// motivation cards and empty states.
class ArchPainter extends CustomPainter {
  const ArchPainter({this.color = PaperPalette.antiqueGold, this.innerColor});

  final Color color;
  final Color? innerColor;

  Path _arch(Size size, double inset) {
    final h = size.height - inset * 2;
    final left = inset;
    final top = inset + h * 0.06;
    final apex = Offset(size.width / 2, top);
    final topY = top + h * 0.30;
    return Path()
      ..moveTo(left, inset + h)
      ..lineTo(left, topY)
      ..quadraticBezierTo(left, top + h * 0.08, apex.dx, apex.dy)
      ..quadraticBezierTo(
        size.width - left,
        top + h * 0.08,
        size.width - left,
        topY,
      )
      ..lineTo(size.width - left, inset + h);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _arch(size, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = color.withValues(alpha: 0.75),
    );
    canvas.drawPath(
      _arch(size, size.width * 0.045),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = (innerColor ?? PaperPalette.softGold).withValues(alpha: 0.9),
    );
    final dot = Paint()..color = color.withValues(alpha: 0.8);
    canvas.drawCircle(Offset(size.width / 2, size.height * 0.035), 2.4, dot);
  }

  @override
  bool shouldRepaint(ArchPainter old) =>
      old.color != color || old.innerColor != innerColor;
}

/// Flat mosque silhouette: central dome, side domes, two minarets, crescent
/// finial. Used small (empty states, cards) and medium (splash fallback).
class MosquePainter extends CustomPainter {
  const MosquePainter({
    this.color = PaperPalette.emerald,
    this.windowColor = PaperPalette.cream,
  });

  final Color color;
  final Color windowColor;

  void _dome(Canvas canvas, Offset base, double w, double h, Paint paint) {
    final rect = Rect.fromCenter(
      center: Offset(base.dx, base.dy - h * 0.35),
      width: w,
      height: h * 1.5,
    );
    canvas.drawArc(rect, math.pi, math.pi, true, paint);
    final finial = Path()
      ..moveTo(base.dx - w * 0.035, base.dy - h * 1.08)
      ..lineTo(base.dx, base.dy - h * 1.28)
      ..lineTo(base.dx + w * 0.035, base.dy - h * 1.08)
      ..close();
    canvas.drawPath(finial, paint);
  }

  void _minaret(Canvas canvas, double x, double baseY, double h, Paint paint) {
    final w = h * 0.075;
    canvas.drawRect(Rect.fromLTWH(x - w / 2, baseY - h, w, h), paint);
    canvas.drawRect(
      Rect.fromLTWH(x - w * 0.95, baseY - h * 0.74, w * 1.9, h * 0.045),
      paint,
    );
    final tip = Path()
      ..moveTo(x - w * 0.85, baseY - h)
      ..lineTo(x, baseY - h * 1.18)
      ..lineTo(x + w * 0.85, baseY - h)
      ..close();
    canvas.drawPath(tip, paint);
    final win = Paint()..color = windowColor;
    for (final f in const <double>[0.62, 0.42]) {
      canvas.drawCircle(Offset(x, baseY - h * f), w * 0.16, win);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final win = Paint()..color = windowColor;
    final cx = size.width / 2;
    final baseY = size.height * 0.92;
    final u = size.width / 400;

    // minarets behind the building
    _minaret(canvas, cx - 178 * u, baseY, 210 * u, paint);
    _minaret(canvas, cx + 178 * u, baseY, 210 * u, paint);
    // wings + side domes
    canvas.drawRect(
      Rect.fromLTWH(cx - 152 * u, baseY - 62 * u, 304 * u, 62 * u),
      paint,
    );
    _dome(canvas, Offset(cx - 104 * u, baseY - 52 * u), 82 * u, 54 * u, paint);
    _dome(canvas, Offset(cx + 104 * u, baseY - 52 * u), 82 * u, 54 * u, paint);
    // central block + main dome
    canvas.drawRect(
      Rect.fromLTWH(cx - 74 * u, baseY - 98 * u, 148 * u, 98 * u),
      paint,
    );
    _dome(canvas, Offset(cx, baseY - 90 * u), 132 * u, 108 * u, paint);
    // gold finial dot
    canvas.drawCircle(
      Offset(cx, baseY - 232 * u),
      5 * u,
      Paint()..color = PaperPalette.antiqueGold,
    );
    // arched windows
    for (final dx in const <double>[
      -120.0,
      -84.0,
      -44.0,
      0.0,
      44.0,
      84.0,
      120.0,
    ]) {
      final wx = cx + dx * u;
      final wy = baseY - 34 * u;
      canvas.drawArc(
        Rect.fromLTWH(wx - 8 * u, wy - 20 * u, 16 * u, 20 * u),
        math.pi,
        math.pi,
        true,
        win,
      );
      canvas.drawRect(Rect.fromLTWH(wx - 8 * u, wy, 16 * u, 18 * u), win);
    }
  }

  @override
  bool shouldRepaint(MosquePainter old) =>
      old.color != color || old.windowColor != windowColor;
}

/// Minimal crescent moon with a hanging lantern.
class CrescentLanternPainter extends CustomPainter {
  const CrescentLanternPainter({
    this.color = PaperPalette.antiqueGold,
    this.accent = PaperPalette.emerald,
  });

  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 200;
    final cx = size.width / 2;
    // crescent: outer circle minus offset circle
    final crescent = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, 44 * u), radius: 24 * u));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(cx + 10 * u, 38 * u), radius: 20 * u),
      );
    final moon = Path.combine(PathOperation.difference, crescent, cut);
    canvas.drawPath(moon, Paint()..color = color);
    // chain + ring
    final line = Paint()
      ..color = color
      ..strokeWidth = 1.6 * u
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx, 68 * u), Offset(cx, 96 * u), line);
    canvas.drawCircle(Offset(cx, 104 * u), 7 * u, line);
    // lantern cap, glass body, base
    final body = Paint()..color = accent;
    final cap = Path()
      ..moveTo(cx - 28 * u, 138 * u)
      ..lineTo(cx - 12 * u, 120 * u)
      ..lineTo(cx + 12 * u, 120 * u)
      ..lineTo(cx + 28 * u, 138 * u)
      ..close();
    canvas.drawPath(cap, body);
    canvas.drawRect(
      Rect.fromLTWH(cx - 22 * u, 138 * u, 44 * u, 62 * u),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * u
        ..color = accent,
    );
    canvas.drawCircle(
      Offset(cx, 169 * u),
      9 * u,
      Paint()..color = PaperPalette.softGold,
    );
    final base = Path()
      ..moveTo(cx - 22 * u, 200 * u)
      ..lineTo(cx + 22 * u, 200 * u)
      ..lineTo(cx, 222 * u)
      ..close();
    canvas.drawPath(base, body);
  }

  @override
  bool shouldRepaint(CrescentLanternPainter old) =>
      old.color != color || old.accent != accent;
}

/// Small mosque illustration widget.
class MosqueArt extends StatelessWidget {
  const MosqueArt({
    super.key,
    this.width = 200,
    this.height = 150,
    this.color = PaperPalette.emerald,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: MosquePainter(color: color),
    );
  }
}

/// Soft background stack: paper colour + faint geometric pattern + content.
/// [pattern] adds the Islamic geometric layer; keep it behind interactive
/// content at very low opacity.
class IslamicBackground extends StatelessWidget {
  const IslamicBackground({
    super.key,
    required this.child,
    this.pattern = true,
    this.patternOpacity = 0.05,
    this.color = PaperPalette.background,
  });

  final Widget child;
  final bool pattern;
  final double patternOpacity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Material (not ColoredBox) so ListTiles/SwitchListTiles inside do not
    // trigger the "background hidden by ColoredBox" debug assertion.
    return Material(
      color: color,
      child: Stack(
        children: <Widget>[
          if (pattern)
            Positioned.fill(
              child: IgnorePointer(
                child: IslamicPattern(opacity: patternOpacity),
              ),
            ),
          child,
        ],
      ),
    );
  }
}
