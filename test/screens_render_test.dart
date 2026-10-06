import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notes_app/blocs/auth/auth_bloc.dart';
import 'package:notes_app/blocs/notes/notes_bloc.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/repositories/auth_repository.dart';
import 'package:notes_app/repositories/memory_notes_repository.dart';
import 'package:notes_app/screens/login_screen.dart';
import 'package:notes_app/screens/note_editor_screen.dart';
import 'package:notes_app/screens/notes_list_screen.dart';
import 'package:notes_app/theme/app_theme.dart';
import 'package:notes_app/widgets/sticker_note_card.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

/// Renders every screen at phone size and asserts nothing throws. Layout
/// overflows surface as exceptions here, so this is what catches a design
/// change that breaks on a narrow screen.
void main() {
  late MockAuthRepository authRepository;
  late StreamController<User?> users;

  setUp(() {
    authRepository = MockAuthRepository();
    users = StreamController<User?>.broadcast();
    when(() => authRepository.authStateChanges).thenAnswer((_) => users.stream);
  });

  tearDown(() => users.close());

  Future<void> setPhoneSize(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  /// Explicit pumps rather than [WidgetTester.pumpAndSettle]: the loading
  /// spinner animates forever, so "settled" never arrives.
  Future<void> flush(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(Duration.zero);
    await tester.pump(const Duration(milliseconds: 120));
  }

  Widget wrap(Widget child, {required AuthBloc auth, NotesBloc? notes}) {
    final app = MaterialApp(
      theme: AppTheme.of(Brightness.light),
      home: child,
    );
    return BlocProvider.value(
      value: auth,
      child: notes == null
          ? app
          : BlocProvider.value(value: notes, child: app),
    );
  }

  group('renders without exceptions', () {
    testWidgets('login screen', (tester) async {
      await setPhoneSize(tester);
      final auth = AuthBloc(authRepository: authRepository);
      addTearDown(auth.close);

      await tester.pumpWidget(wrap(const LoginScreen(), auth: auth));
      await flush(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Notes App'), findsOneWidget);
      expect(find.text('Come on in'), findsOneWidget);
      expect(find.text('Just looking around'), findsOneWidget);
    });

    testWidgets('empty notes list', (tester) async {
      await setPhoneSize(tester);
      final auth = AuthBloc(authRepository: authRepository);
      final repository = MemoryNotesRepository();
      final notes = NotesBloc(notesRepository: repository)
        ..add(const NotesSubscriptionRequested());
      addTearDown(auth.close);
      addTearDown(repository.dispose);
      // Deliberately not closing this bloc: awaiting close() while an
      // emit.forEach subscription over a never-ending stream is open
      // deadlocks inside the fake-async zone testWidgets runs in.

      await tester.pumpWidget(
        wrap(const NotesListScreen(), auth: auth, notes: notes),
      );
      await flush(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('A lovely blank page'), findsOneWidget);
      expect(find.text('nothing yet'), findsOneWidget);
    });

    testWidgets('notes list with pinned and loose notes', (tester) async {
      await setPhoneSize(tester);
      final auth = AuthBloc(authRepository: authRepository);
      final repository = MemoryNotesRepository();
      final notes = NotesBloc(notesRepository: repository)
        ..add(const NotesSubscriptionRequested());
      addTearDown(auth.close);
      addTearDown(repository.dispose);
      // Deliberately not closing this bloc: awaiting close() while an
      // emit.forEach subscription over a never-ending stream is open
      // deadlocks inside the fake-async zone testWidgets runs in.

      final pinnedId = await repository.addNote(
        title: 'Taped down',
        body: 'this one is pinned',
        colorIndex: 3,
      );
      await repository.updateNote(id: pinnedId, pinned: true);
      await repository.addNote(
        title: 'Loose note',
        body: 'a longer body so the card grows taller than its neighbour',
        colorIndex: 5,
      );

      await tester.pumpWidget(
        wrap(const NotesListScreen(), auth: auth, notes: notes),
      );
      await flush(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(StickerNoteCard), findsNWidgets(2));
      expect(find.text('taped down'), findsOneWidget);
      expect(find.text('everything else'), findsOneWidget);
      expect(find.text('2 notes'), findsOneWidget);

      // Tape marks the pinned note, and only the pinned note.
      expect(find.byType(WashiTape), findsOneWidget);
    });

    testWidgets('editor for a new note', (tester) async {
      await setPhoneSize(tester);
      final auth = AuthBloc(authRepository: authRepository);
      final repository = MemoryNotesRepository();
      final notes = NotesBloc(notesRepository: repository);
      addTearDown(auth.close);
      addTearDown(notes.close);
      addTearDown(repository.dispose);

      await tester.pumpWidget(
        wrap(const NoteEditorScreen(), auth: auth, notes: notes),
      );
      await flush(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('give it a name'), findsOneWidget);
      expect(find.text('a fresh note'), findsOneWidget);
      // A brand-new note has nothing to delete yet.
      expect(find.byTooltip('Tuck away'), findsNothing);
    });

    testWidgets('editor for an existing pinned note shows tape', (
      tester,
    ) async {
      await setPhoneSize(tester);
      final auth = AuthBloc(authRepository: authRepository);
      final repository = MemoryNotesRepository();
      final notes = NotesBloc(notesRepository: repository);
      addTearDown(auth.close);
      addTearDown(notes.close);
      addTearDown(repository.dispose);

      const note = Note(
        id: 'n1',
        title: 'Groceries',
        body: 'milk, eggs, bread',
        colorIndex: 2,
        pinned: true,
      );

      await tester.pumpWidget(
        wrap(const NoteEditorScreen(note: note), auth: auth, notes: notes),
      );
      await flush(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(WashiTape), findsOneWidget);
      expect(find.byTooltip('Tuck away'), findsOneWidget);
    });
  });
}
