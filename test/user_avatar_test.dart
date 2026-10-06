import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/theme/app_theme.dart';
import 'package:notes_app/widgets/user_avatar.dart';

void main() {
  group('UserAvatar.initialOf', () {
    test('takes the first letter, uppercased', () {
      expect(UserAvatar.initialOf('sam@example.com'), 'S');
      expect(UserAvatar.initialOf('Zoe@example.com'), 'Z');
    });

    test('ignores surrounding whitespace', () {
      expect(UserAvatar.initialOf('  ada@example.com '), 'A');
    });

    test('returns null when there is nothing to show', () {
      expect(UserAvatar.initialOf(null), isNull);
      expect(UserAvatar.initialOf(''), isNull);
      expect(UserAvatar.initialOf('   '), isNull);
    });

    test('handles a leading digit or symbol without crashing', () {
      expect(UserAvatar.initialOf('1up@example.com'), '1');
      expect(UserAvatar.initialOf('_x@example.com'), '_');
    });
  });

  group('UserAvatar widget', () {
    const guestGlyph = '✿';

    Widget wrap(Widget child) => MaterialApp(
      theme: AppTheme.of(Brightness.light),
      home: Scaffold(body: child),
    );

    testWidgets('shows the email initial for a signed-in user', (tester) async {
      await tester.pumpWidget(
        wrap(const UserAvatar(email: 'sam@example.com', isGuest: false)),
      );
      expect(find.text('S'), findsOneWidget);
      expect(find.text(guestGlyph), findsNothing);
    });

    testWidgets('shows the guest glyph for a guest', (tester) async {
      await tester.pumpWidget(
        wrap(const UserAvatar(email: null, isGuest: true)),
      );
      expect(find.text(guestGlyph), findsOneWidget);
    });

    // A guest has no account, so even a stray email must not render a letter.
    testWidgets('never shows a letter in guest mode', (tester) async {
      await tester.pumpWidget(
        wrap(const UserAvatar(email: 'stale@example.com', isGuest: true)),
      );
      expect(find.text('S'), findsNothing);
      expect(find.text(guestGlyph), findsOneWidget);
    });
  });
}
