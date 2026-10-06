import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/widgets/doodles.dart';

void main() {
  group('jitterFor', () {
    // The scattered look only works if it is stable: a jitter that changed
    // between rebuilds would make every card twitch on each frame.
    test('is deterministic for the same seed', () {
      expect(jitterFor('note-abc'), jitterFor('note-abc'));
      expect(jitterFor('note-abc'), jitterFor('note-abc'));
    });

    test('differs between seeds', () {
      final values = [
        'a',
        'b',
        'note-1',
        'note-2',
        'guest-0',
        'guest-1',
      ].map(jitterFor).toSet();
      expect(values.length, greaterThan(4));
    });

    test('stays inside the requested spread', () {
      for (var i = 0; i < 200; i++) {
        final value = jitterFor('note-$i', spread: 2);
        expect(value, inInclusiveRange(-2, 2));
      }
    });

    test('handles an empty seed', () {
      expect(jitterFor(''), isA<double>());
    });
  });

  group('tiltFor', () {
    test('keeps cards within about 1.5 degrees of straight', () {
      const limit = math.pi / 130; // ~1.4 degrees
      for (var i = 0; i < 200; i++) {
        expect(tiltFor('note-$i'), inInclusiveRange(-limit, limit));
      }
    });

    test('is stable per note id', () {
      expect(tiltFor('abc123'), tiltFor('abc123'));
    });
  });

  group('friendlyTime', () {
    test('reports a pending server timestamp', () {
      expect(friendlyTime(null), 'saving…');
    });

    test('describes recent edits in relative terms', () {
      final now = DateTime.now();
      expect(friendlyTime(now), 'just now');
      expect(friendlyTime(now.subtract(const Duration(minutes: 5))), '5m ago');
      expect(friendlyTime(now.subtract(const Duration(hours: 3))), '3h ago');
      expect(friendlyTime(now.subtract(const Duration(days: 1))), 'yesterday');
      expect(friendlyTime(now.subtract(const Duration(days: 3))), '3d ago');
    });

    test('falls back to a date for anything older than a week', () {
      expect(friendlyTime(DateTime(2026, 3, 12)), '12 Mar');
      expect(friendlyTime(DateTime(2025, 12, 1)), '1 Dec');
    });
  });
}
