part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => const [];
}

/// Session not resolved yet — shows the splash.
final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// A login/register call is in flight; the form disables its button.
final class AuthInProgress extends AuthState {
  const AuthInProgress();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.uid, this.email});
  final String uid;
  final String? email;

  @override
  List<Object?> get props => [uid, email];
}

/// Signed in locally only — no Firebase account, notes are not persisted.
final class AuthGuest extends AuthState {
  const AuthGuest();
}

/// A failure the login/register form should display. Transient: the bloc
/// follows it with [AuthUnauthenticated] so the form is usable again.
final class AuthFailure extends AuthState {
  const AuthFailure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
