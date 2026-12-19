import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

/// Repository encapsulating user authentication state and flows.
class AuthRepository {
  AuthRepository(this._authService);

  final AuthService _authService;

  Stream<User?> authStateChanges() => _authService.authStateChanges();

  User? get currentUser => _authService.currentUser;

  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _authService.signInWithEmail(
      email: email,
      password: password,
    );
    return cred.user;
  }

  Future<User?> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _authService.signUpWithEmail(
      email: email,
      password: password,
    );
    return cred.user;
  }

  Future<User?> signInWithGoogle() async {
    final cred = await _authService.signInWithGoogle();
    return cred.user;
  }

  Future<void> sendPasswordResetEmail(String email) =>
      _authService.sendPasswordResetEmail(email);

  Future<void> signOut() => _authService.signOut();
}
