import 'package:flutter/material.dart';

import '../models/note.dart';
import '../theme/app_theme.dart';
import '../theme/note_palette.dart';
import 'doodles.dart';

/// A note as a paper sticker: a coloured card inside a thick paper border,
/// dropped onto the page at a slight angle.
///
/// The angle carries meaning. An ordinary note is tilted a degree or two, as
/// if tossed down; a pinned note is perfectly straight and held by a strip of
/// washi tape. Pinning is therefore legible from across the screen, without an
/// icon having to explain it.
class StickerNoteCard extends StatelessWidget {
  const StickerNoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onLongPress,
    this.selected = false,
    this.compact = false,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool selected;

  /// List view shows a shorter preview than the grid.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final fill = NotePalette.colorOf(note.colorIndex, brightness);
    final tape = NotePalette.accentOf(note.colorIndex, brightness);

    final hasTitle = note.title.trim().isNotEmpty;
    final hasBody = note.body.trim().isNotEmpty;

    final card = Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        boxShadow: AppTheme.softShadow(
          brightness,
          y: selected ? 12 : 6,
          blur: selected ? 24 : 14,
          opacity: selected ? 0.20 : 0.10,
        ),
        border: selected
            ? Border.all(color: scheme.primary, width: 2.5)
            : null,
      ),
      // The paper margin that makes the note read as a die-cut sticker.
      padding: const EdgeInsets.all(5),
      child: Container(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppTheme.radius - 6),
          border: Border.all(
            color: scheme.onSurface.withValues(alpha: 0.05),
          ),
        ),
        padding: EdgeInsets.fromLTRB(14, note.pinned ? 18 : 13, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasTitle)
              Text(
                note.title.trim(),
                maxLines: compact ? 1 : 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
            if (hasTitle && hasBody) const SizedBox(height: 5),
            if (hasBody)
              Text(
                note.body.trim(),
                maxLines: compact ? 2 : 11,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.78),
                ),
              ),
            if (!hasTitle && !hasBody)
              Text(
                'empty note',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.35),
                  fontStyle: FontStyle.italic,
                ),
              ),
            const SizedBox(height: 10),
            Text(
              friendlyTime(note.updatedAt),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.42),
              ),
            ),
          ],
        ),
      ),
    );

    return Transform.rotate(
      // Pinned notes are taped down straight; everything else sits askew.
      angle: note.pinned ? 0 : tiltFor(note.id),
      child: Transform.scale(
        scale: selected ? 1.03 : 1,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: BorderRadius.circular(AppTheme.radius),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                card,
                if (note.pinned)
                  Positioned(
                    top: -7,
                    left: 0,
                    right: 0,
                    child: Center(child: WashiTape(color: tape)),
                  ),
                if (selected)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: _SelectedBadge(scheme: scheme),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A strip of patterned masking tape. Its short edges are torn rather than
/// cut, which is what sells it as tape instead of a coloured rectangle.
class WashiTape extends StatelessWidget {
  const WashiTape({
    super.key,
    required this.color,
    this.width = 56,
    this.height = 17,
  });

  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.03,
      child: CustomPaint(
        size: Size(width, height),
        painter: _WashiTapePainter(color: color),
      ),
    );
  }
}

class _WashiTapePainter extends CustomPainter {
  const _WashiTapePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const teeth = 4.0;
    final path = Path()..moveTo(0, 0);
    // Torn left edge.
    for (double y = 0; y < size.height; y += teeth) {
      path.lineTo(y % (teeth * 2) == 0 ? 2.5 : 0, y + teeth);
    }
    path.lineTo(size.width, size.height);
    // Torn right edge, walking back up.
    for (double y = size.height; y > 0; y -= teeth) {
      path.lineTo(y % (teeth * 2) == 0 ? size.width - 2.5 : size.width, y - teeth);
    }
    path.close();

    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.85));

    // Diagonal stripes, clipped to the tape.
    canvas.save();
    canvas.clipPath(path);
    final stripe = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 3;
    for (double x = -size.height; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), stripe);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WashiTapePainter old) => old.color != color;
}

class _SelectedBadge extends StatelessWidget {
  const _SelectedBadge({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: scheme.primary,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.surfaceContainerLow, width: 2.5),
      ),
      padding: const EdgeInsets.all(3),
      child: Icon(Icons.check_rounded, size: 14, color: scheme.onPrimary),
    );
  }
}
