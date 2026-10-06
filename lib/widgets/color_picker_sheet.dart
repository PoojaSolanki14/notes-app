import 'package:flutter/material.dart';

import '../theme/note_palette.dart';

/// A row of paint dots. Used inline at the foot of the editor and inside a
/// sheet when recolouring a selection.
///
/// The chosen dot grows and gains a ring rather than showing a tick, so the
/// row stays a row of colours instead of turning into a row of icons.
class ColorStrip extends StatelessWidget {
  const ColorStrip({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 66,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: NotePalette.swatches.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final swatch = NotePalette.swatches[index];
          final isSelected = index == selectedIndex;
          return Center(
            child: Semantics(
              label: swatch.name,
              selected: isSelected,
              button: true,
              child: GestureDetector(
                onTap: () => onSelected(index),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutBack,
                  width: isSelected ? 44 : 34,
                  height: isSelected ? 44 : 34,
                  decoration: BoxDecoration(
                    color: swatch.resolve(theme.brightness),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      width: isSelected ? 3 : 1.4,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Shows [ColorStrip] in a bottom sheet and completes with the chosen index.
Future<int?> showColorPicker(BuildContext context, {int? selectedIndex}) {
  return showModalBottomSheet<int>(
    context: context,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 10),
              child: Row(
                children: [
                  Text('pick a colour', style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            ColorStrip(
              selectedIndex: selectedIndex,
              onSelected: (index) => Navigator.of(sheetContext).pop(index),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    },
  );
}
