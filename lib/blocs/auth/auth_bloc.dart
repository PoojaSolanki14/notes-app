import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.authRepository}) : super(const AuthUnknown()) {
    on<AuthSubscriptionRequested>(_onSubscriptionRequested);
    on<_AuthUserChanged>(_onUserChanged);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthGuestRequested>(_onGuestRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final AuthRepository authRepository;
  StreamSubscription<User?>? _userSubscription;

  Future<void> _onSubscriptionRequested(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _userSubscription?.cancel();
    _userSubscription = authRepository.authStateChanges.listen(
      (user) => add(_AuthUserChanged(user)),
    );
  }

  void _onUserChanged(_AuthUserChanged event, Emitter<AuthState> emit) {
    final user = event.user;
    if (user != null) {
      emit(AuthAuthenticated(uid: user.uid, email: user.email));
      return;
    }
    // Guests have no Firebase account, so the stream reports null for them
    // too. Ignoring it here is what keeps a guest inside the app.
    if (state is AuthGuest) return;
    emit(const AuthUnauthenticated());
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInProgress());
    try {
      await authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      // The auth stream drives the transition to AuthAuthenticated.
    } on AuthFailureException catch (e) {
      emit(AuthFailure(e.message));
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthInProgress());
    try {
      await authRepository.register(
        email: event.email,
        password: event.password,
      );
    } on AuthFailureException catch (e) {
      emit(AuthFailure(e.message));
      emit(const AuthUnauthenticated());
    }
  }

  void _onGuestRequested(AuthGuestRequested event, Emitter<AuthState> emit) {
    emit(const AuthGuest());
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthGuest) {
      emit(const AuthUnauthenticated());
      return;
    }
    await authRepository.signOut();
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
}
