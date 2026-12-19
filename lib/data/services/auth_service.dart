import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

enum AuthFailureCode {
  invalidCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  network,
  cancelled,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.code, [this.details]);

  final AuthFailureCode code;
  final String? details;

  @override
  String toString() => 'AuthException($code, $details)';
}

/// Stateless wrapper around `FirebaseAuth` and `GoogleSignIn` (v7 singleton API).
class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _auth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException(AuthFailureCode.unknown, e.toString());
    }
  }

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException(AuthFailureCode.unknown, e.toString());
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      if (!_googleInitialized) {
        await _googleSignIn.initialize();
        _googleInitialized = true;
      }
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      return await _auth.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthException(AuthFailureCode.cancelled);
      }
      throw AuthException(AuthFailureCode.unknown, e.description);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException(AuthFailureCode.unknown, e.toString());
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException(AuthFailureCode.unknown, e.toString());
    }
  }

  Future<void> signOut() async {
    if (_googleInitialized) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {
        // Ignore if user was not signed in via Google.
      }
    }
    await _auth.signOut();
  }

  AuthException _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'INVALID_LOGIN_CREDENTIALS':
        return AuthException(AuthFailureCode.invalidCredentials, e.message);
      case 'email-already-in-use':
        return AuthException(AuthFailureCode.emailInUse, e.message);
      case 'weak-password':
        return AuthException(AuthFailureCode.weakPassword, e.message);
      case 'invalid-email':
        return AuthException(AuthFailureCode.invalidEmail, e.message);
      case 'network-request-failed':
        return AuthException(AuthFailureCode.network, e.message);
      default:
        return AuthException(AuthFailureCode.unknown, e.message);
    }
  }
}
