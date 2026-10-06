import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/notes/notes_bloc.dart';
import '../models/note.dart';
import '../theme/note_palette.dart';
import '../widgets/color_picker_sheet.dart';
import '../widgets/doodles.dart';
import '../widgets/paper_background.dart';
import '../widgets/sticker_note_card.dart';

/// Creates a note when [note] is null, edits it otherwise.
///
/// The whole screen becomes the note's own page — its colour fills the
/// background, and a strip of tape appears at the top once it is pinned, so
/// opening a note feels like picking up the card you tapped.
///
/// There is no save button: edits are committed when the screen closes.
class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.note});

  final Note? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  late int _colorIndex;
  late bool _pinned;
  bool _showPalette = false;

  /// Captured while the widget is still mounted so [dispose] can commit the
  /// edit after the route is gone.
  NotesBloc? _bloc;

  bool get _isNew => widget.note == null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title ?? '');
    _body = TextEditingController(text: widget.note?.body ?? '');
    _colorIndex = widget.note?.colorIndex ?? 0;
    _pinned = widget.note?.pinned ?? false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bloc = context.read<NotesBloc>();
  }

  @override
  void dispose() {
    _commit();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  bool get _textChanged =>
      _title.text.trim() != (widget.note?.title.trim() ?? '') ||
      _body.text.trim() != (widget.note?.body.trim() ?? '');

  /// Writes whatever actually changed. Colour and pin go out as their own
  /// events when the text is untouched, so recolouring a note does not bump
  /// its `updatedAt` and shuffle it to the top of the list.
  void _commit() {
    final bloc = _bloc;
    if (bloc == null || bloc.isClosed) return;
    final note = widget.note;

    if (note == null) {
      if (_title.text.trim().isEmpty && _body.text.trim().isEmpty) return;
      bloc.add(
        NoteSaved(
          title: _title.text,
          body: _body.text,
          colorIndex: _colorIndex,
          pinned: _pinned,
        ),
      );
      return;
    }

    if (_textChanged) {
      bloc.add(
        NoteSaved(
          id: note.id,
          title: _title.text,
          body: _body.text,
          colorIndex: _colorIndex,
        ),
      );
    } else if (_colorIndex != note.colorIndex) {
      bloc.add(NoteColorChanged([note], _colorIndex));
    }

    if (_pinned != note.pinned) bloc.add(NotePinToggled([note]));
  }

  Future<void> _delete() async {
    final note = widget.note;
    if (note == null) return;
    final bloc = context.read<NotesBloc>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tuck this away?'),
        content: const Text('You can bring it back from the list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Tuck away'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;

    // Stop dispose() from re-saving the note we are about to remove.
    _bloc = null;
    bloc.add(NotesDeleted([note]));
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Note tucked away'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => bloc.add(NotesDeleteUndone([note])),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final page = NotePalette.colorOf(_colorIndex, theme.brightness);
    final tape = NotePalette.accentOf(_colorIndex, theme.brightness);

    return Scaffold(
      backgroundColor: page,
      body: DotGrid(
        opacity: 0.045,
        child: SafeArea(
          child: Column(
            children: [
              _TopBar(
                pinned: _pinned,
                canDelete: !_isNew,
                onBack: () => Navigator.of(context).pop(),
                onPin: () => setState(() => _pinned = !_pinned),
                onDelete: _delete,
              ),
              if (_pinned)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: WashiTape(color: tape, width: 92, height: 20),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _title,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: null,
                        style: theme.textTheme.headlineSmall,
                        decoration: InputDecoration(
                          hintText: 'give it a name',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintStyle: theme.textTheme.headlineSmall?.copyWith(
                            color: scheme.onSurface.withValues(alpha: 0.26),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // A short rule under the title, like a notebook heading.
                      Container(
                        width: 46,
                        height: 3,
                        decoration: BoxDecoration(
                          color: scheme.onSurface.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _body,
                        autofocus: _isNew,
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                        decoration: InputDecoration(
                          hintText: 'start writing…',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintStyle: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onSurface.withValues(alpha: 0.26),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: _showPalette
                    ? ColorStrip(
                        selectedIndex: _colorIndex,
                        onSelected: (index) =>
                            setState(() => _colorIndex = index),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              _FootBar(
                paletteOpen: _showPalette,
                caption: _isNew
                    ? 'a fresh note'
                    : 'edited ${friendlyTime(widget.note?.updatedAt)}',
                onTogglePalette: () =>
                    setState(() => _showPalette = !_showPalette),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.pinned,
    required this.canDelete,
    required this.onBack,
    required this.onPin,
    required this.onDelete,
  });

  final bool pinned;
  final bool canDelete;
  final VoidCallback onBack;
  final VoidCallback onPin;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const Spacer(),
          IconButton(
            tooltip: pinned ? 'Untape' : 'Tape it down',
            onPressed: onPin,
            isSelected: pinned,
            icon: const Icon(Icons.push_pin_outlined),
            selectedIcon: const Icon(Icons.push_pin_rounded),
          ),
          if (canDelete)
            IconButton(
              tooltip: 'Tuck away',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
    );
  }
}

class _FootBar extends StatelessWidget {
  const _FootBar({
    required this.paletteOpen,
    required this.caption,
    required this.onTogglePalette,
  });

  final bool paletteOpen;
  final String caption;
  final VoidCallback onTogglePalette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 2, 24, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Colour',
            onPressed: onTogglePalette,
            isSelected: paletteOpen,
            icon: const Icon(Icons.palette_outlined),
            selectedIcon: const Icon(Icons.palette_rounded),
          ),
          const Spacer(),
          Text(
            caption,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }
}
