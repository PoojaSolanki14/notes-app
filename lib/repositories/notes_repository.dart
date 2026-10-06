import '../models/note.dart';

/// Storage contract for notes. Two implementations exist: one backed by
/// Firestore for signed-in users, one held in memory for guests.
abstract class NotesRepository {
  /// Live list of notes, newest edit first. Pinning is applied on top of this
  /// order by the bloc rather than by the query, which keeps the read
  /// index-free.
  Stream<List<Note>> watchNotes();

  /// Returns the id of the created note.
  Future<String> addNote({
    required String title,
    required String body,
    int colorIndex = 0,
    bool pinned = false,
  });

  /// Partial update — only the non-null fields are written. `updatedAt` is
  /// bumped only when [title] or [body] changes, so pinning or recolouring a
  /// note does not shuffle it to the top of the list.
  Future<void> updateNote({
    required String id,
    String? title,
    String? body,
    int? colorIndex,
    bool? pinned,
  });

  Future<void> deleteNote(String id);

  /// Re-creates deleted notes, keeping their original ids so an "undo"
  /// restores what the user was looking at rather than a copy.
  Future<void> restoreNotes(List<Note> notes);

  /// Whether writes survive a restart. False for guest mode, which the UI
  /// surfaces as a banner.
  bool get isPersistent;

  void dispose();
}
