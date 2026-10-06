import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/note.dart';
import '../../repositories/notes_repository.dart';

part 'notes_event.dart';
part 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  NotesBloc({required this.notesRepository}) : super(const NotesState()) {
    on<NotesSubscriptionRequested>(_onSubscriptionRequested);
    on<NoteSaved>(_onNoteSaved);
    on<NotePinToggled>(_onPinToggled);
    on<NoteColorChanged>(_onColorChanged);
    on<NotesDeleted>(_onDeleted);
    on<NotesDeleteUndone>(_onDeleteUndone);
    on<NotesSearchChanged>(_onSearchChanged);
  }

  final NotesRepository notesRepository;

  bool get isPersistent => notesRepository.isPersistent;

  /// [emit.forEach] keeps this handler alive for the life of the bloc, so the
  /// list stays live: any write re-renders without an explicit refresh.
  Future<void> _onSubscriptionRequested(
    NotesSubscriptionRequested event,
    Emitter<NotesState> emit,
  ) {
    return emit.forEach<List<Note>>(
      notesRepository.watchNotes(),
      onData: (notes) => state.copyWith(
        status: NotesStatus.loaded,
        notes: notes,
      ),
      onError: (_, _) => state.copyWith(
        status: NotesStatus.error,
        errorMessage: 'Could not load your notes. Check your connection.',
      ),
    );
  }

  Future<void> _onNoteSaved(NoteSaved event, Emitter<NotesState> emit) async {
    final isBlank = event.title.trim().isEmpty && event.body.trim().isEmpty;
    try {
      if (event.id == null) {
        if (isBlank) return;
        await notesRepository.addNote(
          title: event.title,
          body: event.body,
          colorIndex: event.colorIndex ?? 0,
          pinned: event.pinned,
        );
      } else if (isBlank) {
        // Emptying an existing note deletes it, the way a real notes app does.
        await notesRepository.deleteNote(event.id!);
      } else {
        await notesRepository.updateNote(
          id: event.id!,
          title: event.title,
          body: event.body,
          colorIndex: event.colorIndex,
        );
      }
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Could not save the note.'));
    }
  }

  /// Pins the whole selection unless every note in it is already pinned, in
  /// which case it unpins — so one button reads correctly for mixed selections.
  Future<void> _onPinToggled(
    NotePinToggled event,
    Emitter<NotesState> emit,
  ) async {
    if (event.notes.isEmpty) return;
    final pin = !event.notes.every((n) => n.pinned);
    try {
      await Future.wait(
        event.notes.map(
          (n) => notesRepository.updateNote(id: n.id, pinned: pin),
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Could not update the note.'));
    }
  }

  Future<void> _onColorChanged(
    NoteColorChanged event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await Future.wait(
        event.notes.map(
          (n) => notesRepository.updateNote(
            id: n.id,
            colorIndex: event.colorIndex,
          ),
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Could not change the colour.'));
    }
  }

  Future<void> _onDeleted(NotesDeleted event, Emitter<NotesState> emit) async {
    try {
      await Future.wait(event.notes.map((n) => notesRepository.deleteNote(n.id)));
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Could not delete the note.'));
    }
  }

  Future<void> _onDeleteUndone(
    NotesDeleteUndone event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await notesRepository.restoreNotes(event.notes);
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Could not restore the note.'));
    }
  }

  void _onSearchChanged(NotesSearchChanged event, Emitter<NotesState> emit) {
    emit(state.copyWith(query: event.query));
  }
}
