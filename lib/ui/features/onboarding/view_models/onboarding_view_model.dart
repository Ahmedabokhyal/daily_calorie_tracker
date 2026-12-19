import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/nutrition_calculator.dart';
import '../../../../data/models/user_profile.dart';
import '../../../../data/repositories/profile_repository.dart';

/// ViewModel driving the 3-step Onboarding Wizard:
/// Step 0: Mandatory Basic Info
/// Step 1: Optional InBody Report (Yes / Skip)
/// Step 2: Recommended Goal (with manual override) + BMR/TDEE/Macro targets preview
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel(this._profileRepo);

  final ProfileRepository _profileRepo;

  int _currentStep = 0;
  bool _isSaving = false;
  String? _errorMessage;

  // Step 1: Mandatory Basic Info
  String name = '';
  Gender gender = Gender.male;
  int age = 25;
  double heightCm = 175.0;
  double weightKg = 75.0;
  ActivityLevel activityLevel = ActivityLevel.moderatelyActive;

  // Step 2: Optional InBody
  bool hasInBodyReport = false;
  double? bodyFatPercent;
  double? skeletalMuscleMassKg;
  double? inBodyBmr;

  // Step 3: Goal Recommendation & User Override
  FitnessGoal? _selectedGoal;

  int get currentStep => _currentStep;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  GoalRecommendationResult get recommendation =>
      NutritionCalculator.recommendGoal(
        gender: gender,
        weightKg: weightKg,
        heightCm: heightCm,
        bodyFatPercent: hasInBodyReport ? bodyFatPercent : null,
      );

  FitnessGoal get selectedGoal => _selectedGoal ?? recommendation.goal;

  NutritionTargets get previewTargets =>
      NutritionCalculator.calculateDailyTargets(
        gender: gender,
        weightKg: weightKg,
        heightCm: heightCm,
        age: age,
        activityLevel: activityLevel,
        selectedGoal: selectedGoal,
        inBodyBmr: hasInBodyReport ? inBodyBmr : null,
      );

  void setGender(Gender value) {
    gender = value;
    notifyListeners();
  }

  void setActivityLevel(ActivityLevel value) {
    activityLevel = value;
    notifyListeners();
  }

  void setHasInBodyReport(bool value) {
    hasInBodyReport = value;
    if (!value) {
      bodyFatPercent = null;
      skeletalMuscleMassKg = null;
      inBodyBmr = null;
    }
    notifyListeners();
  }

  void setSelectedGoal(FitnessGoal goal) {
    _selectedGoal = goal;
    notifyListeners();
  }

  void completeStep1({
    required String nameInput,
    required int ageInput,
    required double heightInput,
    required double weightInput,
  }) {
    name = nameInput.trim();
    age = ageInput;
    heightCm = heightInput;
    weightKg = weightInput;
    _currentStep = 1;
    notifyListeners();
  }

  void completeStep2({
    required bool includeInBody,
    double? bodyFat,
    double? muscleMass,
    double? bmr,
  }) {
    hasInBodyReport = includeInBody;
    if (includeInBody) {
      bodyFatPercent = bodyFat;
      skeletalMuscleMassKg = muscleMass;
      inBodyBmr = bmr;
    } else {
      bodyFatPercent = null;
      skeletalMuscleMassKg = null;
      inBodyBmr = null;
    }
    // Pre-select the freshly computed recommendation (user remains free to override on Step 3).
    _selectedGoal = recommendation.goal;
    _currentStep = 2;
    notifyListeners();
  }

  void goBack() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  Future<bool> saveProfile({
    required String uid,
    required String email,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final profile = UserProfile.computed(
        uid: uid,
        email: email,
        name: name,
        gender: gender,
        age: age,
        heightCm: heightCm,
        weightKg: weightKg,
        activityLevel: activityLevel,
        selectedGoal: selectedGoal,
        bodyFatPercent: hasInBodyReport ? bodyFatPercent : null,
        skeletalMuscleMassKg: hasInBodyReport ? skeletalMuscleMassKg : null,
        inBodyBmr: hasInBodyReport ? inBodyBmr : null,
      );
      await _profileRepo.saveProfile(profile);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
