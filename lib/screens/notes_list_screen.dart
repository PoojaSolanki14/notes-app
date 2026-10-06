import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/notes/notes_bloc.dart';
import '../models/note.dart';
import '../theme/app_theme.dart';
import '../widgets/color_picker_sheet.dart';
import '../widgets/doodles.dart';
import '../widgets/paper_background.dart';
import '../widgets/sticker_note_card.dart';
import '../widgets/user_avatar.dart';
import 'note_editor_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final _searchController = TextEditingController();

  /// Ids rather than notes, so a selection survives the list refreshing
  /// underneath it after an edit lands.
  final _selectedIds = <String>{};

  /// Notes swiped away but not yet gone from the stream. They are hidden
  /// immediately so the dismissed card leaves the tree in the same frame —
  /// otherwise Dismissible asserts that it is still mounted.
  final _pendingDelete = <String>{};

  bool _gridView = true;

  bool get _selecting => _selectedIds.isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Note> _selectedNotes(NotesState state) =>
      state.notes.where((n) => _selectedIds.contains(n.id)).toList();

  void _clearSelection() => setState(_selectedIds.clear);

  void _toggleSelected(Note note) {
    setState(() {
      if (!_selectedIds.remove(note.id)) _selectedIds.add(note.id);
    });
  }

  void _openEditor(BuildContext context, {Note? note}) {
    final bloc = context.read<NotesBloc>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        // The editor lives on the root navigator, above the provider that
        // owns NotesBloc, so the bloc is handed over explicitly.
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: NoteEditorScreen(note: note),
        ),
      ),
    );
  }

  /// Shared by the swipe gesture and the selection bar's delete button.
  void _delete(BuildContext context, List<Note> notes) {
    if (notes.isEmpty) return;
    final bloc = context.read<NotesBloc>();
    setState(() => _pendingDelete.addAll(notes.map((n) => n.id)));
    bloc.add(NotesDeleted(notes));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            notes.length == 1
                ? 'Note tucked away'
                : '${notes.length} notes tucked away',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(
                () => _pendingDelete.removeAll(notes.map((n) => n.id)),
              );
              bloc.add(NotesDeleteUndone(notes));
            },
          ),
        ),
      );
  }

  Future<void> _recolourSelection(
    BuildContext context,
    NotesState state,
  ) async {
    final notes = _selectedNotes(state);
    if (notes.isEmpty) return;
    final bloc = context.read<NotesBloc>();
    final shared = notes.map((n) => n.colorIndex).toSet();
    final index = await showColorPicker(
      context,
      selectedIndex: shared.length == 1 ? shared.first : null,
    );
    if (index == null) return;
    bloc.add(NoteColorChanged(notes, index));
    _clearSelection();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final isGuest = context.read<AuthBloc>().state is AuthGuest;
    final authBloc = context.read<AuthBloc>();
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isGuest ? 'Leave guest mode?' : 'See you soon?'),
        content: Text(
          isGuest
              ? 'Guest notes live only on this device, so they will be lost.'
              : 'Your notes stay safe and will be right here when you return.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(isGuest ? 'Leave' : 'Log out'),
          ),
        ],
      ),
    );
    if (leave ?? false) authBloc.add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final isGuest = authState is AuthGuest;
    final email = authState is AuthAuthenticated ? authState.email : null;

    return BlocConsumer<NotesBloc, NotesState>(
      listenWhen: (previous, current) =>
          current.errorMessage != null &&
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      builder: (context, state) {
        // Drop bookkeeping for notes that no longer exist: selections of
        // deleted notes, and pending deletes the stream has now confirmed.
        final liveIds = state.notes.map((n) => n.id).toSet();
        _selectedIds.retainWhere(liveIds.contains);
        _pendingDelete.retainWhere(liveIds.contains);

        return PopScope(
          canPop: !_selecting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _clearSelection();
          },
          child: Scaffold(
            floatingActionButton: _selecting ? null : _WriteButton(
              onPressed: () => _openEditor(context),
            ),
            body: PaperBackground(
              child: SafeArea(
                child: Column(
                  children: [
                    _Masthead(
                      email: email,
                      isGuest: isGuest,
                      noteCount: state.notes.length,
                      onAccountTap: () => _confirmLogout(context),
                    ),
                    _selecting
                        ? _SelectionBar(
                            count: _selectedIds.length,
                            allPinned: _selectedNotes(state).isNotEmpty &&
                                _selectedNotes(state).every((n) => n.pinned),
                            onClose: _clearSelection,
                            onPin: () {
                              context.read<NotesBloc>().add(
                                NotePinToggled(_selectedNotes(state)),
                              );
                              _clearSelection();
                            },
                            onColor: () => _recolourSelection(context, state),
                            onDelete: () {
                              final notes = _selectedNotes(state);
                              _clearSelection();
                              _delete(context, notes);
                            },
                          )
                        : _SearchPill(
                            controller: _searchController,
                            gridView: _gridView,
                            onChanged: (value) => context.read<NotesBloc>().add(
                              NotesSearchChanged(value),
                            ),
                            onToggleView: () =>
                                setState(() => _gridView = !_gridView),
                          ),
                    if (isGuest) const _GuestNote(),
                    Expanded(child: _body(context, state)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, NotesState state) {
    if (state.status == NotesStatus.loading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 3));
    }
    if (state.status == NotesStatus.error && state.notes.isEmpty) {
      return _Message(
        doodle: Doodle.cloud,
        title: 'Your notes are out of reach',
        subtitle: state.errorMessage ?? 'Check your connection and try again.',
        action: FilledButton(
          onPressed: () =>
              context.read<NotesBloc>().add(const NotesSubscriptionRequested()),
          child: const Text('Try again'),
        ),
      );
    }
    if (state.hasNoNotesAtAll) {
      return const _Message(
        doodle: Doodle.notes,
        title: 'A lovely blank page',
        subtitle: 'Tap write to start your first note.',
      );
    }

    final pinned = _withoutPending(state.pinnedNotes);
    final others = _withoutPending(state.unpinnedNotes);

    if (state.hasNoResults) {
      return _Message(
        doodle: Doodle.search,
        title: 'Nothing turned up',
        subtitle: 'No notes match "${state.query.trim()}".',
      );
    }
    if (pinned.isEmpty && others.isEmpty) {
      // Everything visible was just swiped away; the stream will catch up.
      return const SizedBox.shrink();
    }

    final showHeadings = pinned.isNotEmpty && !state.isSearching;

    return CustomScrollView(
      slivers: [
        if (showHeadings) const _Heading('taped down'),
        if (pinned.isNotEmpty) _grid(context, pinned),
        if (showHeadings && others.isNotEmpty) const _Heading('everything else'),
        if (others.isNotEmpty) _grid(context, others),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  List<Note> _withoutPending(List<Note> notes) =>
      notes.where((n) => !_pendingDelete.contains(n.id)).toList();

  Widget _grid(BuildContext context, List<Note> notes) {
    return SliverPadding(
      // Generous gaps: tilted cards need room so their corners never collide.
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      sliver: SliverMasonryGrid.count(
        crossAxisCount: _gridView ? 2 : 1,
        mainAxisSpacing: 16,
        crossAxisSpacing: 14,
        childCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          return Dismissible(
            key: ValueKey('dismiss-${note.id}'),
            // Swiping during multi-select would fight the selection gesture.
            direction: _selecting
                ? DismissDirection.none
                : DismissDirection.endToStart,
            // The grid has no row to collapse, so skip the resize phase.
            resizeDuration: null,
            background: const _SwipeBackground(),
            onDismissed: (_) => _delete(context, [note]),
            child: StickerNoteCard(
              note: note,
              compact: !_gridView,
              selected: _selectedIds.contains(note.id),
              onTap: () => _selecting
                  ? _toggleSelected(note)
                  : _openEditor(context, note: note),
              onLongPress: () => _toggleSelected(note),
            ),
          );
        },
      ),
    );
  }
}

/// What sits behind a card as it is swiped away.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.secondary.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_rounded, color: scheme.onSurface, size: 24),
          const SizedBox(height: 2),
          Text('tuck away', style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

/// Title, note count and the account avatar.
class _Masthead extends StatelessWidget {
  const _Masthead({
    required this.email,
    required this.isGuest,
    required this.noteCount,
    required this.onAccountTap,
  });

  final String? email;
  final bool isGuest;
  final int noteCount;
  final VoidCallback onAccountTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 14, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Notes App', style: theme.textTheme.headlineSmall),
                    const SizedBox(width: 8),
                    DoodleArt(
                      doodle: Doodle.stack,
                      size: 26,
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.45,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  noteCount == 0
                      ? 'nothing yet'
                      : '$noteCount ${noteCount == 1 ? 'note' : 'notes'}',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
          Tooltip(
            message: isGuest
                ? 'Guest — tap to leave'
                : '${email ?? 'Signed in'} — tap to log out',
            child: InkWell(
              onTap: onAccountTap,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: UserAvatar(email: email, isGuest: isGuest),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The search field, shaped like a soft pill.
class _SearchPill extends StatelessWidget {
  const _SearchPill({
    required this.controller,
    required this.gridView,
    required this.onChanged,
    required this.onToggleView,
  });

  final TextEditingController controller;
  final bool gridView;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggleView;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: scheme.outlineVariant, width: 1.4),
                boxShadow: AppTheme.softShadow(
                  theme.brightness,
                  y: 3,
                  blur: 10,
                  opacity: 0.06,
                ),
              ),
              padding: const EdgeInsets.only(left: 16, right: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 21,
                    color: scheme.onSurface.withValues(alpha: 0.45),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onChanged,
                      textInputAction: TextInputAction.search,
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'find a note…',
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) => value.text.isEmpty
                        ? const SizedBox(width: 12)
                        : IconButton(
                            tooltip: 'Clear search',
                            iconSize: 19,
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              controller.clear();
                              onChanged('');
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          _RoundButton(
            tooltip: gridView ? 'One at a time' : 'Side by side',
            icon: gridView
                ? Icons.calendar_view_day_rounded
                : Icons.grid_view_rounded,
            onPressed: onToggleView,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: CircleBorder(
          side: BorderSide(
            color: scheme.outlineVariant,
            width: 1.4,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(
              icon,
              size: 21,
              color: scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Chunky write button with an offset "sticker" shadow.
class _WriteButton extends StatelessWidget {
  const _WriteButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.softShadow(
          theme.brightness,
          y: 8,
          blur: 18,
          opacity: 0.24,
        ),
      ),
      child: FloatingActionButton.extended(
        onPressed: onPressed,
        icon: const Icon(Icons.edit_rounded, size: 20),
        label: Text('write', style: theme.textTheme.labelLarge?.copyWith(
          color: Colors.white,
        )),
      ),
    );
  }
}

/// Replaces the search pill while notes are selected.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.allPinned,
    required this.onClose,
    required this.onPin,
    required this.onColor,
    required this.onDelete,
  });

  final int count;
  final bool allPinned;
  final VoidCallback onClose;
  final VoidCallback onPin;
  final VoidCallback onColor;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: scheme.primary.withValues(alpha: 0.35),
            width: 1.4,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Done',
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded),
            ),
            Expanded(
              child: Text(
                '$count picked',
                style: theme.textTheme.titleSmall,
              ),
            ),
            IconButton(
              tooltip: allPinned ? 'Untape' : 'Tape down',
              onPressed: onPin,
              icon: Icon(
                allPinned
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
              ),
            ),
            IconButton(
              tooltip: 'Recolour',
              onPressed: onColor,
              icon: const Icon(Icons.palette_rounded),
            ),
            IconButton(
              tooltip: 'Tuck away',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        child: Row(
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(letterSpacing: 0.6),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 1.4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestNote extends StatelessWidget {
  const _GuestNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: scheme.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.secondary.withValues(alpha: 0.4),
          width: 1.4,
        ),
      ),
      child: Row(
        children: [
          const Text('✿', style: TextStyle(fontSize: 15)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "You're a guest — these notes stay on this device only.",
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.doodle,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final Doodle doodle;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DoodleArt(doodle: doodle, size: 138),
            const SizedBox(height: 22),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 24),
              SizedBox(width: 190, child: action!),
            ],
          ],
        ),
      ),
    );
  }
}
