import 'dart:async';

import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../data/models/user_profile.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/profile_repository.dart';
import '../../../../data/services/auth_service.dart';

/// Holds global authentication session state & live user profile stream.
/// Used by `AppRouter` to guard routes (`/login` vs `/onboarding` vs `/dashboard`).
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required AuthRepository authRepository,
    required ProfileRepository profileRepository,
  })  : _authRepo = authRepository,
        _profileRepo = profileRepository {
    _authSub = _authRepo.authStateChanges().listen(_onAuthStateChanged);
  }

  final AuthRepository _authRepo;
  final ProfileRepository _profileRepo;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserProfile?>? _profileSub;

  User? _user;
  UserProfile? _profile;
  bool _isInitializing = true;
  bool _isLoading = false;
  AuthFailureCode? _errorCode;

  User? get user => _user;
  UserProfile? get profile => _profile;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  bool get hasCompletedOnboarding => _profile != null;
  AuthFailureCode? get errorCode => _errorCode;

  void clearError() {
    if (_errorCode != null) {
      _errorCode = null;
      notifyListeners();
    }
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    _user = firebaseUser;
    await _profileSub?.cancel();
    _profileSub = null;

    if (firebaseUser == null) {
      _profile = null;
      _isInitializing = false;
      notifyListeners();
      return;
    }

    _isInitializing = true;
    notifyListeners();

    try {
      // Initial fetch (served from offline Firestore cache when offline)
      _profile = await _profileRepo.getProfile(firebaseUser.uid);
    } catch (_) {
      _profile = null;
    }

    _isInitializing = false;
    notifyListeners();

    _profileSub = _profileRepo.watchProfile(firebaseUser.uid).listen(
      (updatedProfile) {
        _profile = updatedProfile;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      () => _authRepo.signInWithEmail(email: email, password: password),
    );
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      () => _authRepo.signUpWithEmail(email: email, password: password),
    );
  }

  Future<bool> signInWithGoogle() async {
    return _runAuthAction(() => _authRepo.signInWithGoogle());
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    _setLoading(true);
    try {
      await _authRepo.sendPasswordResetEmail(email);
      _errorCode = null;
      return true;
    } on AuthException catch (e) {
      _errorCode = e.code;
      return false;
    } catch (_) {
      _errorCode = AuthFailureCode.unknown;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authRepo.signOut();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> _runAuthAction(Future<User?> Function() action) async {
    _setLoading(true);
    try {
      await action();
      _errorCode = null;
      return true;
    } on AuthException catch (e) {
      _errorCode = e.code;
      return false;
    } catch (_) {
      _errorCode = AuthFailureCode.unknown;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String localizedError(AppLocalizations l10n, AuthFailureCode code) {
    switch (code) {
      case AuthFailureCode.invalidCredentials:
        return l10n.authErrInvalidCredentials;
      case AuthFailureCode.emailInUse:
        return l10n.authErrEmailInUse;
      case AuthFailureCode.weakPassword:
        return l10n.authErrWeakPassword;
      case AuthFailureCode.invalidEmail:
        return l10n.authErrInvalidEmail;
      case AuthFailureCode.network:
        return l10n.authErrNetwork;
      case AuthFailureCode.cancelled:
        return l10n.authErrCancelled;
      case AuthFailureCode.unknown:
        return l10n.authErrUnknown;
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
