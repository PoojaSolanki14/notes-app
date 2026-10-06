import 'dart:async';

import '../models/note.dart';
import 'notes_repository.dart';

/// Guest-mode storage: notes live only for the lifetime of this object and are
/// intentionally discarded on sign-out or app exit. Nothing is written to
/// Firestore, and no anonymous Firebase account is created.
class MemoryNotesRepository implements NotesRepository {
  final _notes = <Note>[];
  final _controller = StreamController<List<Note>>.broadcast();
  int _nextId = 0;

  @override
  bool get isPersistent => false;

  /// Every listener gets the current list immediately, then live updates.
  ///
  /// Deliberately [Stream.multi] rather than an `async*` generator: a
  /// generator suspended on `yield*` cannot always be torn down once the
  /// underlying controller is closing, which deadlocks the cancel. That
  /// happens for real when a guest signs out — the repository is disposed
  /// while the bloc's subscription is still open.
  @override
  Stream<List<Note>> watchNotes() => Stream.multi((controller) {
    controller.add(_sorted());
    if (_controller.isClosed) {
      controller.close();
      return;
    }
    final subscription = _controller.stream.listen(
      controller.add,
      onError: controller.addError,
      onDone: controller.close,
    );
    controller.onCancel = subscription.cancel;
  });

  List<Note> _sorted() {
    final copy = List<Note>.from(_notes)
      ..sort((a, b) {
        final at = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bt = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bt.compareTo(at);
      });
    return copy;
  }

  void _emit() {
    if (!_controller.isClosed) _controller.add(_sorted());
  }

  @override
  Future<String> addNote({
    required String title,
    required String body,
    int colorIndex = 0,
    bool pinned = false,
  }) async {
    final now = DateTime.now();
    final id = 'guest-${_nextId++}';
    _notes.add(
      Note(
        id: id,
        title: title.trim(),
        body: body.trim(),
        colorIndex: colorIndex,
        pinned: pinned,
        createdAt: now,
        updatedAt: now,
      ),
    );
    _emit();
    return id;
  }

  @override
  Future<void> updateNote({
    required String id,
    String? title,
    String? body,
    int? colorIndex,
    bool? pinned,
  }) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return;
    final existing = _notes[index];
    final isTextEdit = title != null || body != null;
    _notes[index] = existing.copyWith(
      title: title?.trim(),
      body: body?.trim(),
      colorIndex: colorIndex,
      pinned: pinned,
      // Mirrors the Firestore repository: only a text edit reorders the note.
      updatedAt: isTextEdit ? DateTime.now() : existing.updatedAt,
    );
    _emit();
  }

  @override
  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    _emit();
  }

  @override
  Future<void> restoreNotes(List<Note> notes) async {
    for (final note in notes) {
      if (_notes.any((n) => n.id == note.id)) continue;
      _notes.add(note);
    }
    _emit();
  }

  @override
  void dispose() => _controller.close();
}
