part of 'notes_bloc.dart';

sealed class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => const [];
}

/// Start streaming the note list. Dispatched when the notes screen mounts.
final class NotesSubscriptionRequested extends NotesEvent {
  const NotesSubscriptionRequested();
}

/// Creates the note when [id] is null, otherwise updates it.
final class NoteSaved extends NotesEvent {
  const NoteSaved({
    this.id,
    required this.title,
    required this.body,
    this.colorIndex,
    this.pinned = false,
  });

  final String? id;
  final String title;
  final String body;
  final int? colorIndex;

  /// Only consulted when creating a note; existing notes are pinned through
  /// [NotePinToggled].
  final bool pinned;

  @override
  List<Object?> get props => [id, title, body, colorIndex, pinned];
}

final class NotePinToggled extends NotesEvent {
  const NotePinToggled(this.notes);
  final List<Note> notes;

  @override
  List<Object?> get props => [notes];
}

final class NoteColorChanged extends NotesEvent {
  const NoteColorChanged(this.notes, this.colorIndex);
  final List<Note> notes;
  final int colorIndex;

  @override
  List<Object?> get props => [notes, colorIndex];
}

final class NotesDeleted extends NotesEvent {
  const NotesDeleted(this.notes);
  final List<Note> notes;

  @override
  List<Object?> get props => [notes];
}

final class NotesDeleteUndone extends NotesEvent {
  const NotesDeleteUndone(this.notes);
  final List<Note> notes;

  @override
  List<Object?> get props => [notes];
}

final class NotesSearchChanged extends NotesEvent {
  const NotesSearchChanged(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}
