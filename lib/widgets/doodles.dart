import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Hand-drawn illustrations, painted rather than pulled from an icon font, so
/// the empty states have a personality the rest of the app shares.
///
/// Every doodle is built from the same primitives — rounded paper shapes, a
/// two-dot-and-arc face, and four-point sparkles — which is what makes them
/// read as one family.
enum Doodle { notes, search, cloud, stack }

class DoodleArt extends StatelessWidget {
  const DoodleArt({
    super.key,
    required this.doodle,
    this.size = 132,
    this.color,
    this.accent,
  });

  final Doodle doodle;
  final double size;
  final Color? color;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _DoodlePainter(
          doodle: doodle,
          ink: color ?? scheme.onSurface.withValues(alpha: 0.62),
          accent: accent ?? scheme.primary,
          paper: scheme.surfaceContainerLow,
        ),
      ),
    );
  }
}

class _DoodlePainter extends CustomPainter {
  const _DoodlePainter({
    required this.doodle,
    required this.ink,
    required this.accent,
    required this.paper,
  });

  final Doodle doodle;
  final Color ink;
  final Color accent;
  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    // Everything is authored on a 100x100 grid and scaled to fit.
    canvas.scale(size.width / 100, size.height / 100);
    switch (doodle) {
      case Doodle.notes:
        _notes(canvas);
      case Doodle.search:
        _search(canvas);
      case Doodle.cloud:
        _cloud(canvas);
      case Doodle.stack:
        _stack(canvas);
    }
  }

  Paint get _line => Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _fill(Color c) => Paint()..color = c;

  /// Two dots and a smile — the face that makes every doodle friendly.
  void _face(Canvas canvas, Offset centre, double scale, {bool happy = true}) {
    final eye = Paint()..color = ink;
    canvas.drawCircle(centre.translate(-5 * scale, -2 * scale), 1.7 * scale, eye);
    canvas.drawCircle(centre.translate(5 * scale, -2 * scale), 1.7 * scale, eye);

    final mouth = Path();
    if (happy) {
      mouth.moveTo(centre.dx - 4 * scale, centre.dy + 4 * scale);
      mouth.quadraticBezierTo(
        centre.dx,
        centre.dy + 8 * scale,
        centre.dx + 4 * scale,
        centre.dy + 4 * scale,
      );
    } else {
      mouth.moveTo(centre.dx - 4 * scale, centre.dy + 7 * scale);
      mouth.quadraticBezierTo(
        centre.dx,
        centre.dy + 3 * scale,
        centre.dx + 4 * scale,
        centre.dy + 7 * scale,
      );
    }
    canvas.drawPath(
      mouth,
      _line
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );

    // Blush.
    final blush = Paint()..color = accent.withValues(alpha: 0.35);
    canvas.drawCircle(centre.translate(-9 * scale, 2 * scale), 2.4 * scale, blush);
    canvas.drawCircle(centre.translate(9 * scale, 2 * scale), 2.4 * scale, blush);
  }

  /// A four-point sparkle — the app's recurring "delight" mark.
  void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.18, c.dy - r * 0.18, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.18, c.dy + r * 0.18, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.18, c.dy + r * 0.18, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.18, c.dy - r * 0.18, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, _fill(color));
  }

  RRect _paperRect(double l, double t, double w, double h) =>
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l, t, w, h),
        const Radius.circular(7),
      );

  /// A note with a face — used when there is nothing written yet.
  void _notes(Canvas canvas) {
    canvas.save();
    canvas.translate(52, 48);
    canvas.rotate(0.12);
    canvas.translate(-52, -48);
    canvas.drawRRect(_paperRect(30, 22, 46, 54), _fill(paper));
    canvas.drawRRect(_paperRect(30, 22, 46, 54), _line);
    canvas.restore();

    _face(canvas, const Offset(53, 50), 1.15);
    _sparkle(canvas, const Offset(20, 26), 7, accent);
    _sparkle(canvas, const Offset(84, 66), 5, accent.withValues(alpha: 0.7));
  }

  /// A magnifier with a face — shown when a search finds nothing.
  void _search(Canvas canvas) {
    canvas.drawCircle(const Offset(45, 42), 24, _fill(paper));
    canvas.drawCircle(const Offset(45, 42), 24, _line);
    canvas.drawLine(const Offset(63, 60), const Offset(80, 78), _line);
    _face(canvas, const Offset(45, 42), 1.25, happy: false);
    _sparkle(canvas, const Offset(80, 22), 6, accent);
  }

  /// A cloud with a flat face — the offline / error state.
  void _cloud(Canvas canvas) {
    final path = Path()
      ..addOval(Rect.fromCircle(center: const Offset(38, 48), radius: 17))
      ..addOval(Rect.fromCircle(center: const Offset(58, 44), radius: 21))
      ..addOval(Rect.fromCircle(center: const Offset(72, 54), radius: 14))
      ..addRRect(_paperRect(30, 50, 50, 18));
    canvas.drawPath(path, _fill(paper));
    canvas.drawPath(path, _line..strokeWidth = 3.2);
    _face(canvas, const Offset(54, 50), 1.2, happy: false);
    // Rain.
    for (var i = 0; i < 3; i++) {
      final x = 40.0 + i * 14;
      canvas.drawLine(
        Offset(x, 74),
        Offset(x - 3, 84),
        _line..strokeWidth = 2.6,
      );
    }
  }

  /// Overlapping papers — the sign-in wordmark.
  void _stack(Canvas canvas) {
    final layers = [
      (-0.22, const Offset(-16, 4), accent.withValues(alpha: 0.55)),
      (0.18, const Offset(16, 2), accent.withValues(alpha: 0.75)),
      (0.0, Offset.zero, paper),
    ];
    for (final (angle, offset, colour) in layers) {
      canvas.save();
      canvas.translate(50 + offset.dx, 50 + offset.dy);
      canvas.rotate(angle);
      canvas.translate(-50, -50);
      canvas.drawRRect(_paperRect(30, 22, 40, 52), _fill(colour));
      canvas.drawRRect(_paperRect(30, 22, 40, 52), _line);
      canvas.restore();
    }
    // Ruled lines on the front sheet.
    final rule = Paint()
      ..color = ink.withValues(alpha: 0.55)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final y = 38.0 + i * 11;
      canvas.drawLine(Offset(38, y), Offset(i == 2 ? 54 : 62, y), rule);
    }
    _sparkle(canvas, const Offset(80, 20), 7, accent);
  }

  @override
  bool shouldRepaint(_DoodlePainter old) =>
      old.doodle != doodle ||
      old.ink != ink ||
      old.accent != accent ||
      old.paper != paper;
}

/// Deterministic per-item jitter, so the scattered look is stable across
/// rebuilds instead of dancing every frame.
double jitterFor(String seed, {double spread = 1}) {
  var h = 7;
  for (final unit in seed.codeUnits) {
    h = (h * 31 + unit) & 0x7fffffff;
  }
  return ((h % 1000) / 1000 - 0.5) * 2 * spread;
}

/// A short, friendly relative time — "just now", "3h ago", "12 Mar".
String friendlyTime(DateTime? time) {
  if (time == null) return 'saving…';
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'yesterday';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${time.day} ${months[time.month - 1]}';
}

/// Radians of tilt for a note card. Small enough to feel hand-placed rather
/// than broken.
double tiltFor(String id) => jitterFor(id, spread: math.pi / 130);
