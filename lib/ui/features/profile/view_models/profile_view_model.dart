import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/user_profile.dart';
import '../../../../data/repositories/profile_repository.dart';

class ProfileSaveResult {
  const ProfileSaveResult({
    required this.success,
    this.updatedProfile,
    this.recommendedGoalChanged = false,
  });

  final bool success;
  final UserProfile? updatedProfile;
  final bool recommendedGoalChanged;
}

/// ViewModel handling Profile & InBody updates, automatic recalculation of
/// `recommendedGoal` + daily targets while respecting the user's `selectedGoal`.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._profileRepo);

  final ProfileRepository _profileRepo;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  Future<ProfileSaveResult> saveUpdatedProfile({
    required UserProfile existing,
    required String name,
    required Gender gender,
    required int age,
    required double heightCm,
    required double weightKg,
    required ActivityLevel activityLevel,
    required FitnessGoal selectedGoal,
    double? bodyFatPercent,
    double? skeletalMuscleMassKg,
    double? inBodyBmr,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      // Automatically recalculates recommendedGoal, BMR, TDEE, and daily targets,
      // while keeping the user's chosen `selectedGoal` intact.
      final updated = UserProfile.computed(
        uid: existing.uid,
        email: existing.email,
        name: name,
        gender: gender,
        age: age,
        heightCm: heightCm,
        weightKg: weightKg,
        activityLevel: activityLevel,
        selectedGoal: selectedGoal,
        bodyFatPercent: bodyFatPercent,
        skeletalMuscleMassKg: skeletalMuscleMassKg,
        inBodyBmr: inBodyBmr,
        createdAt: existing.createdAt,
      );

      await _profileRepo.saveProfile(updated);

      return ProfileSaveResult(
        success: true,
        updatedProfile: updated,
        recommendedGoalChanged:
            updated.recommendedGoal != existing.recommendedGoal,
      );
    } catch (_) {
      return const ProfileSaveResult(success: false);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
