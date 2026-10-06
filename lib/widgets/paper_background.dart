import 'package:flutter/material.dart';

/// The surface the whole app sits on: cream paper with a faint dot grid and
/// two out-of-focus colour washes, so screens never read as flat grey.
class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: theme.colorScheme.surface),
      child: CustomPaint(
        painter: _PaperPainter(
          dot: theme.colorScheme.onSurface.withValues(alpha: 0.055),
          washA: theme.colorScheme.primary.withValues(alpha: 0.10),
          washB: theme.colorScheme.secondary.withValues(alpha: 0.10),
        ),
        child: child,
      ),
    );
  }
}

/// Just the dot grid, for surfaces that already have a colour of their own
/// (the editor paints the note's own swatch behind it).
class DotGrid extends StatelessWidget {
  const DotGrid({super.key, required this.child, this.opacity = 0.05});

  final Widget child;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return CustomPaint(
      painter: _PaperPainter(
        dot: ink.withValues(alpha: opacity),
        washA: const Color(0x00000000),
        washB: const Color(0x00000000),
      ),
      child: child,
    );
  }
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter({
    required this.dot,
    required this.washA,
    required this.washB,
  });

  final Color dot;
  final Color washA;
  final Color washB;

  static const _spacing = 26.0;

  @override
  void paint(Canvas canvas, Size size) {
    // Two soft washes, bled off opposite corners.
    _wash(canvas, Offset(size.width * 0.88, size.height * 0.06), 260, washA);
    _wash(canvas, Offset(size.width * 0.05, size.height * 0.82), 300, washB);

    final paint = Paint()..color = dot;
    for (double y = _spacing; y < size.height; y += _spacing) {
      for (double x = _spacing; x < size.width; x += _spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  void _wash(Canvas canvas, Offset centre, double radius, Color color) {
    final rect = Rect.fromCircle(center: centre, radius: radius);
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_PaperPainter old) =>
      old.dot != dot || old.washA != washA || old.washB != washB;
}
