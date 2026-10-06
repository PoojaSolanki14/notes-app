import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/notes/notes_bloc.dart';
import 'repositories/auth_repository.dart';
import 'repositories/firestore_notes_repository.dart';
import 'repositories/memory_notes_repository.dart';
import 'repositories/notes_repository.dart';
import 'screens/login_screen.dart';
import 'screens/notes_list_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/doodles.dart';
import 'widgets/paper_background.dart';

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => AuthRepository(),
      child: BlocProvider(
        create: (context) =>
            AuthBloc(authRepository: context.read<AuthRepository>())
              ..add(const AuthSubscriptionRequested()),
        child: MaterialApp(
          title: 'Notes App',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.of(Brightness.light),
          darkTheme: AppTheme.of(Brightness.dark),
          home: const AuthGate(),
        ),
      ),
    );
  }
}

/// Picks the screen for the current auth state, and — crucially — picks the
/// notes storage that goes with it: Firestore for a real account, in-memory
/// for a guest.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return switch (state) {
          AuthUnknown() => const _Splash(),
          AuthAuthenticated(:final uid) => _NotesScope(
            // Keying on uid rebuilds the scope (and the repository) when a
            // different account signs in.
            key: ValueKey('user-$uid'),
            createRepository: () => FirestoreNotesRepository(uid: uid),
          ),
          AuthGuest() => _NotesScope(
            key: const ValueKey('guest'),
            createRepository: MemoryNotesRepository.new,
          ),
          _ => const LoginScreen(),
        };
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PaperBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DoodleArt(doodle: Doodle.stack, size: 96),
              const SizedBox(height: 26),
              Text(
                'gathering your notes…',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Owns the [NotesRepository] lifetime and provides the [NotesBloc] built on
/// top of it.
class _NotesScope extends StatefulWidget {
  const _NotesScope({super.key, required this.createRepository});

  final NotesRepository Function() createRepository;

  @override
  State<_NotesScope> createState() => _NotesScopeState();
}

class _NotesScopeState extends State<_NotesScope> {
  late final NotesRepository _repository = widget.createRepository();

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotesBloc(notesRepository: _repository)
        ..add(const NotesSubscriptionRequested()),
      child: const NotesListScreen(),
    );
  }
}
