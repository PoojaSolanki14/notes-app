import 'package:firebase_auth/firebase_auth.dart';

/// Thrown for every auth failure, carrying a message that is safe to show
/// directly in the UI.
class AuthFailureException implements Exception {
  const AuthFailureException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Wraps [FirebaseAuth] so blocs and tests never touch the Firebase SDK.
class AuthRepository {
  AuthRepository({FirebaseAuth? firebaseAuth})
    : _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Emits the signed-in user, or null when signed out. Fires immediately
  /// with the persisted session on app start.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_messageFor(e));
    }
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_messageFor(e));
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address does not look valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'Password is too weak — use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email sign-in is not enabled for this project.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again in a moment.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and retry.';
      default:
        return e.message ?? 'Something went wrong. Please try again.';
    }
  }
}
