import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The signed-in user as a soft sticker holding the first letter of their
/// email. Guests get a flower glyph instead, since there is no account behind
/// them.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.email,
    required this.isGuest,
    this.radius = 20,
  });

  final String? email;
  final bool isGuest;
  final double radius;

  /// First letter of the email, or null when there is nothing to show.
  static String? initialOf(String? email) {
    final trimmed = email?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final initial = isGuest ? null : initialOf(email);

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: isGuest
            ? scheme.secondary.withValues(alpha: 0.25)
            : scheme.primary,
        shape: BoxShape.circle,
        // The white ring keeps the avatar in the same "sticker" family as the
        // note cards.
        border: Border.all(color: scheme.surfaceContainerLow, width: 2.5),
        boxShadow: AppTheme.softShadow(
          theme.brightness,
          y: 3,
          blur: 8,
          opacity: 0.14,
        ),
      ),
      alignment: Alignment.center,
      child: initial == null
          ? Text('✿', style: TextStyle(fontSize: radius * 0.85))
          : Text(
              initial,
              style: AppTypography.style(radius * 0.9, 700, scheme.onPrimary),
            ),
    );
  }
}
