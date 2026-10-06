import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notes_app/blocs/auth/auth_bloc.dart';
import 'package:notes_app/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockUser extends Mock implements User {}

void main() {
  late MockAuthRepository repository;
  late StreamController<User?> userController;
  late MockUser user;

  setUp(() {
    repository = MockAuthRepository();
    userController = StreamController<User?>.broadcast();
    user = MockUser();
    when(() => user.uid).thenReturn('uid-1');
    when(() => user.email).thenReturn('sam@example.com');
    when(() => repository.authStateChanges).thenAnswer(
      (_) => userController.stream,
    );
    when(() => repository.signOut()).thenAnswer((_) async {});
  });

  tearDown(() => userController.close());

  AuthBloc build() => AuthBloc(authRepository: repository);

  group('AuthBloc', () {
    blocTest<AuthBloc, AuthState>(
      'authenticates when the auth stream reports a user',
      build: build,
      act: (bloc) async {
        bloc.add(const AuthSubscriptionRequested());
        await Future<void>.delayed(Duration.zero);
        userController.add(user);
      },
      expect: () => [
        const AuthAuthenticated(uid: 'uid-1', email: 'sam@example.com'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'is unauthenticated when the auth stream reports no user',
      build: build,
      act: (bloc) async {
        bloc.add(const AuthSubscriptionRequested());
        await Future<void>.delayed(Duration.zero);
        userController.add(null);
      },
      expect: () => [const AuthUnauthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'surfaces a login failure then returns the form to a usable state',
      build: build,
      setUp: () {
        when(
          () => repository.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(const AuthFailureException('Incorrect email or password.'));
      },
      act: (bloc) => bloc.add(
        const AuthLoginRequested(email: 'a@b.com', password: 'secret'),
      ),
      expect: () => [
        const AuthInProgress(),
        const AuthFailure('Incorrect email or password.'),
        const AuthUnauthenticated(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'surfaces a registration failure',
      build: build,
      setUp: () {
        when(
          () => repository.register(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(
          const AuthFailureException('An account already exists for that email.'),
        );
      },
      act: (bloc) => bloc.add(
        const AuthRegisterRequested(email: 'a@b.com', password: 'secret'),
      ),
      expect: () => [
        const AuthInProgress(),
        const AuthFailure('An account already exists for that email.'),
        const AuthUnauthenticated(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'enters guest mode without touching Firebase',
      build: build,
      act: (bloc) => bloc.add(const AuthGuestRequested()),
      expect: () => [const AuthGuest()],
      verify: (_) {
        verifyNever(() => repository.signIn(email: '', password: ''));
      },
    );

    // Guests have no Firebase account, so authStateChanges keeps reporting
    // null. If the bloc acted on that, the guest would be thrown straight
    // back out to the login screen.
    blocTest<AuthBloc, AuthState>(
      'a guest stays signed in when the auth stream reports no user',
      build: build,
      act: (bloc) async {
        bloc.add(const AuthSubscriptionRequested());
        bloc.add(const AuthGuestRequested());
        await Future<void>.delayed(Duration.zero);
        userController.add(null);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [const AuthGuest()],
    );

    blocTest<AuthBloc, AuthState>(
      'leaving guest mode does not call Firebase sign-out',
      build: build,
      act: (bloc) async {
        bloc.add(const AuthGuestRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AuthLogoutRequested());
      },
      expect: () => [const AuthGuest(), const AuthUnauthenticated()],
      verify: (_) => verifyNever(() => repository.signOut()),
    );

    blocTest<AuthBloc, AuthState>(
      'signing out delegates to the repository and follows the auth stream',
      build: build,
      act: (bloc) async {
        bloc.add(const AuthSubscriptionRequested());
        await Future<void>.delayed(Duration.zero);
        userController.add(user);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const AuthLogoutRequested());
        await Future<void>.delayed(Duration.zero);
        userController.add(null);
      },
      expect: () => [
        const AuthAuthenticated(uid: 'uid-1', email: 'sam@example.com'),
        const AuthUnauthenticated(),
      ],
      verify: (_) => verify(() => repository.signOut()).called(1),
    );
  });
}
