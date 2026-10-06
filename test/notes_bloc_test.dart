import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/blocs/notes/notes_bloc.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/repositories/memory_notes_repository.dart';
import 'package:notes_app/repositories/notes_repository.dart';

/// A repository that fails every write, to exercise the error paths.
class _FailingRepository implements NotesRepository {
  @override
  bool get isPersistent => true;

  @override
  Stream<List<Note>> watchNotes() => Stream.value(const []);

  @override
  Future<String> addNote({
    required String title,
    required String body,
    int colorIndex = 0,
    bool pinned = false,
  }) => Future.error(Exception('boom'));

  @override
  Future<void> updateNote({
    required String id,
    String? title,
    String? body,
    int? colorIndex,
    bool? pinned,
  }) => Future.error(Exception('boom'));

  @override
  Future<void> deleteNote(String id) => Future.error(Exception('boom'));

  @override
  Future<void> restoreNotes(List<Note> notes) => Future.error(Exception('boom'));

  @override
  void dispose() {}
}

class _BrokenStreamRepository extends _FailingRepository {
  @override
  Stream<List<Note>> watchNotes() => Stream.error(Exception('denied'));
}

/// Lets the bloc process the repository stream between actions.
Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('NotesBloc', () {
    late MemoryNotesRepository repository;

    setUp(() => repository = MemoryNotesRepository());
    tearDown(() => repository.dispose());

    blocTest<NotesBloc, NotesState>(
      'emits an empty loaded list on subscription',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) => bloc.add(const NotesSubscriptionRequested()),
      expect: () => [
        isA<NotesState>()
            .having((s) => s.status, 'status', NotesStatus.loaded)
            .having((s) => s.notes, 'notes', isEmpty),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'adding a note emits it in the list',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        bloc.add(const NoteSaved(title: 'Milk', body: 'Two litres'));
      },
      skip: 1,
      expect: () => [
        isA<NotesState>()
            .having((s) => s.notes.length, 'count', 1)
            .having((s) => s.notes.first.title, 'title', 'Milk')
            .having((s) => s.notes.first.body, 'body', 'Two litres'),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'a blank new note is ignored',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        bloc.add(const NoteSaved(title: '   ', body: '\n'));
      },
      expect: () => [
        isA<NotesState>().having((s) => s.notes, 'notes', isEmpty),
      ],
    );

    // Matches how a real notes app behaves: clearing a note throws it away
    // rather than leaving an empty card behind.
    blocTest<NotesBloc, NotesState>(
      'emptying an existing note deletes it',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        final id = await repository.addNote(title: 'Draft', body: 'v1');
        await settle();
        bloc.add(NoteSaved(id: id, title: '', body: ''));
      },
      skip: 2,
      expect: () => [
        isA<NotesState>().having((s) => s.notes, 'notes', isEmpty),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'editing a note updates its text in place',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        final id = await repository.addNote(title: 'Draft', body: 'v1');
        await settle();
        bloc.add(NoteSaved(id: id, title: 'Final', body: 'v2'));
      },
      skip: 2,
      expect: () => [
        isA<NotesState>()
            .having((s) => s.notes.length, 'count', 1)
            .having((s) => s.notes.first.title, 'title', 'Final')
            .having((s) => s.notes.first.body, 'body', 'v2'),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'deleting removes the note and undo brings it back',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        await repository.addNote(title: 'Temp', body: 'x');
        await settle();
        final note = bloc.state.notes.first;
        bloc.add(NotesDeleted([note]));
        await settle();
        bloc.add(NotesDeleteUndone([note]));
      },
      skip: 2,
      expect: () => [
        isA<NotesState>().having((s) => s.notes, 'notes', isEmpty),
        isA<NotesState>()
            .having((s) => s.notes.length, 'count', 1)
            .having((s) => s.notes.first.title, 'title', 'Temp'),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'pinning moves the note into the pinned section',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        await repository.addNote(title: 'Keep me', body: '');
        await settle();
        bloc.add(NotePinToggled([bloc.state.notes.first]));
      },
      skip: 2,
      expect: () => [
        isA<NotesState>()
            .having((s) => s.pinnedNotes.length, 'pinned', 1)
            .having((s) => s.unpinnedNotes, 'unpinned', isEmpty),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'pinning again unpins',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        await repository.addNote(title: 'Keep me', body: '');
        await settle();
        bloc.add(NotePinToggled([bloc.state.notes.first]));
        await settle();
        bloc.add(NotePinToggled([bloc.state.notes.first]));
      },
      skip: 3,
      expect: () => [
        isA<NotesState>()
            .having((s) => s.pinnedNotes, 'pinned', isEmpty)
            .having((s) => s.unpinnedNotes.length, 'unpinned', 1),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'changing colour does not reorder the note',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        await repository.addNote(title: 'older', body: '');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await repository.addNote(title: 'newer', body: '');
        await settle();
        final older = bloc.state.notes.last;
        bloc.add(NoteColorChanged([older], 4));
      },
      skip: 3,
      expect: () => [
        isA<NotesState>()
            .having((s) => s.notes.first.title, 'still newest', 'newer')
            .having((s) => s.notes.last.colorIndex, 'recoloured', 4),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'search narrows the visible notes without dropping any',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        await repository.addNote(title: 'Groceries', body: 'milk and eggs');
        await repository.addNote(title: 'Standup', body: 'sprint review');
        await settle();
        bloc.add(const NotesSearchChanged('MILK'));
      },
      // Initial emission plus one per add.
      skip: 3,
      expect: () => [
        isA<NotesState>()
            .having((s) => s.notes.length, 'all notes kept', 2)
            .having((s) => s.unpinnedNotes.length, 'visible', 1)
            .having((s) => s.unpinnedNotes.first.title, 'match', 'Groceries')
            .having((s) => s.hasNoResults, 'hasNoResults', isFalse),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'a search matching nothing reports no results',
      build: () => NotesBloc(notesRepository: repository),
      act: (bloc) async {
        bloc.add(const NotesSubscriptionRequested());
        await settle();
        await repository.addNote(title: 'Groceries', body: 'milk');
        await settle();
        bloc.add(const NotesSearchChanged('zzz'));
      },
      skip: 2,
      expect: () => [
        isA<NotesState>()
            .having((s) => s.hasNoResults, 'hasNoResults', isTrue)
            .having((s) => s.hasNoNotesAtAll, 'hasNoNotesAtAll', isFalse),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'reports an error when the stream fails',
      build: () => NotesBloc(notesRepository: _BrokenStreamRepository()),
      act: (bloc) => bloc.add(const NotesSubscriptionRequested()),
      expect: () => [
        isA<NotesState>()
            .having((s) => s.status, 'status', NotesStatus.error)
            .having((s) => s.errorMessage, 'message', isNotNull),
      ],
    );

    blocTest<NotesBloc, NotesState>(
      'reports an error when a write fails',
      build: () => NotesBloc(notesRepository: _FailingRepository()),
      act: (bloc) => bloc.add(const NoteSaved(title: 'a', body: 'b')),
      expect: () => [
        isA<NotesState>().having(
          (s) => s.errorMessage,
          'message',
          'Could not save the note.',
        ),
      ],
    );
  });

  group('MemoryNotesRepository', () {
    test('is not persistent, unlike the Firestore repository', () {
      final repository = MemoryNotesRepository();
      addTearDown(repository.dispose);
      expect(repository.isPersistent, isFalse);
    });

    test('orders notes by most recently updated first', () async {
      final repository = MemoryNotesRepository();
      addTearDown(repository.dispose);
      final first = await repository.addNote(title: 'first', body: '');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await repository.addNote(title: 'second', body: '');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await repository.updateNote(id: first, title: 'first', body: 'edited');

      final notes = await repository.watchNotes().first;
      expect(notes.map((n) => n.title), ['first', 'second']);
    });

    test('a pin-only update leaves updatedAt untouched', () async {
      final repository = MemoryNotesRepository();
      addTearDown(repository.dispose);
      final id = await repository.addNote(title: 'note', body: '');
      final before = (await repository.watchNotes().first).first.updatedAt;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await repository.updateNote(id: id, pinned: true);

      final after = (await repository.watchNotes().first).first;
      expect(after.pinned, isTrue);
      expect(after.updatedAt, before);
    });
  });

  group('Note', () {
    test('falls back to the first body line when there is no title', () {
      const note = Note(id: '1', title: '', body: 'Buy milk\nand eggs');
      expect(note.displayTitle, 'Buy milk');
    });

    test('falls back to a placeholder when title and body are empty', () {
      const note = Note(id: '1', title: '  ', body: '  ');
      expect(note.displayTitle, 'Untitled note');
      expect(note.isEmpty, isTrue);
    });

    test('matches on title and body, ignoring case', () {
      const note = Note(id: '1', title: 'Groceries', body: 'Milk and eggs');
      expect(note.matches('groc'), isTrue);
      expect(note.matches('EGGS'), isTrue);
      expect(note.matches(''), isTrue);
      expect(note.matches('bread'), isFalse);
    });
  });
}
