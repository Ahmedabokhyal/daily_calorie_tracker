import '../models/user_profile.dart';
import '../services/firestore_service.dart';

/// Repository managing user profiles stored in Cloud Firestore (`users/{uid}`).
class ProfileRepository {
  ProfileRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<UserProfile?> getProfile(String uid) =>
      _firestoreService.getUserProfile(uid);

  Stream<UserProfile?> watchProfile(String uid) =>
      _firestoreService.watchUserProfile(uid);

  Future<void> saveProfile(UserProfile profile) =>
      _firestoreService.saveUserProfile(profile);
}
