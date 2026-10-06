part of 'notes_bloc.dart';

enum NotesStatus { loading, loaded, error }

class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.loading,
    this.notes = const [],
    this.query = '',
    this.errorMessage,
  });

  final NotesStatus status;

  /// Every note, newest edit first, before search or pinning is applied.
  final List<Note> notes;
  final String query;

  /// Set for stream failures (e.g. a permission-denied rule) and for writes
  /// that could not be applied.
  final String? errorMessage;

  bool get isSearching => query.trim().isNotEmpty;

  List<Note> get _visible => notes.where((n) => n.matches(query)).toList();

  /// Pinned notes are lifted to their own section here rather than in the
  /// Firestore query, which would need a composite index for the second
  /// `orderBy`.
  List<Note> get pinnedNotes =>
      _visible.where((n) => n.pinned).toList(growable: false);

  List<Note> get unpinnedNotes =>
      _visible.where((n) => !n.pinned).toList(growable: false);

  bool get hasNoNotesAtAll => status == NotesStatus.loaded && notes.isEmpty;

  bool get hasNoResults =>
      status == NotesStatus.loaded && notes.isNotEmpty && _visible.isEmpty;

  NotesState copyWith({
    NotesStatus? status,
    List<Note>? notes,
    String? query,
    String? errorMessage,
  }) => NotesState(
    status: status ?? this.status,
    notes: notes ?? this.notes,
    query: query ?? this.query,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, notes, query, errorMessage];
}
