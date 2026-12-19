import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/nutrition_calculator.dart';

/// Immutable user profile stored in Cloud Firestore under `users/{uid}`.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.recommendedGoal,
    required this.recommendationSource,
    required this.recommendationMetricValue,
    required this.selectedGoal,
    required this.bmr,
    required this.isUsingInBodyBmr,
    required this.tdee,
    required this.dailyCalorieTarget,
    required this.dailyProteinTargetG,
    required this.dailyCarbsTargetG,
    required this.dailyFatsTargetG,
    required this.createdAt,
    required this.updatedAt,
    this.bodyFatPercent,
    this.skeletalMuscleMassKg,
    this.inBodyBmr,
  });

  final String uid;
  final String email;
  final String name;
  final Gender gender;
  final int age;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activityLevel;

  // Optional InBody measurements
  final double? bodyFatPercent;
  final double? skeletalMuscleMassKg;
  final double? inBodyBmr;

  // Goal & computed targets
  final FitnessGoal recommendedGoal;
  final GoalRecommendationSource recommendationSource;
  final double recommendationMetricValue;
  final FitnessGoal selectedGoal;
  final double bmr;
  final bool isUsingInBodyBmr;
  final double tdee;
  final double dailyCalorieTarget;
  final double dailyProteinTargetG;
  final double dailyCarbsTargetG;
  final double dailyFatsTargetG;

  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasInBodyData =>
      bodyFatPercent != null ||
      skeletalMuscleMassKg != null ||
      inBodyBmr != null;

  double get bmi => NutritionCalculator.calculateBmi(
        weightKg: weightKg,
        heightCm: heightCm,
      );

  /// Factory that computes recommended goal, BMR/TDEE, and daily macro targets
  /// from mandatory info + optional InBody data + chosen `selectedGoal`.
  factory UserProfile.computed({
    required String uid,
    required String email,
    required String name,
    required Gender gender,
    required int age,
    required double heightCm,
    required double weightKg,
    required ActivityLevel activityLevel,
    FitnessGoal? selectedGoal,
    double? bodyFatPercent,
    double? skeletalMuscleMassKg,
    double? inBodyBmr,
    DateTime? createdAt,
  }) {
    final recommendation = NutritionCalculator.recommendGoal(
      gender: gender,
      weightKg: weightKg,
      heightCm: heightCm,
      bodyFatPercent: bodyFatPercent,
    );
    final effectiveGoal = selectedGoal ?? recommendation.goal;
    final targets = NutritionCalculator.calculateDailyTargets(
      gender: gender,
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      activityLevel: activityLevel,
      selectedGoal: effectiveGoal,
      inBodyBmr: inBodyBmr,
    );
    final now = DateTime.now();

    return UserProfile(
      uid: uid,
      email: email,
      name: name.trim(),
      gender: gender,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
      activityLevel: activityLevel,
      bodyFatPercent: bodyFatPercent,
      skeletalMuscleMassKg: skeletalMuscleMassKg,
      inBodyBmr: inBodyBmr,
      recommendedGoal: recommendation.goal,
      recommendationSource: recommendation.source,
      recommendationMetricValue: recommendation.metricValue,
      selectedGoal: effectiveGoal,
      bmr: targets.bmr,
      isUsingInBodyBmr: targets.isUsingInBodyBmr,
      tdee: targets.tdee,
      dailyCalorieTarget: targets.dailyCalories,
      dailyProteinTargetG: targets.proteinGrams,
      dailyCarbsTargetG: targets.carbsGrams,
      dailyFatsTargetG: targets.fatsGrams,
      createdAt: createdAt ?? now,
      updatedAt: now,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'gender': gender.value,
      'age': age,
      'heightCm': heightCm,
      'weightKg': weightKg,
      'activityLevel': activityLevel.value,
      'bodyFatPercent': bodyFatPercent,
      'skeletalMuscleMassKg': skeletalMuscleMassKg,
      'inBodyBmr': inBodyBmr,
      'recommendedGoal': recommendedGoal.value,
      'recommendationSource': recommendationSource.value,
      'recommendationMetricValue': recommendationMetricValue,
      'selectedGoal': selectedGoal.value,
      'bmr': bmr,
      'isUsingInBodyBmr': isUsingInBodyBmr,
      'tdee': tdee,
      'dailyCalorieTarget': dailyCalorieTarget,
      'dailyProteinTargetG': dailyProteinTargetG,
      'dailyCarbsTargetG': dailyCarbsTargetG,
      'dailyFatsTargetG': dailyFatsTargetG,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory UserProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return UserProfile(
      uid: (data['uid'] as String?) ?? doc.id,
      email: (data['email'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      gender: Gender.fromString(data['gender'] as String?),
      age: (data['age'] as num?)?.toInt() ?? 25,
      heightCm: (data['heightCm'] as num?)?.toDouble() ?? 170.0,
      weightKg: (data['weightKg'] as num?)?.toDouble() ?? 70.0,
      activityLevel: ActivityLevel.fromString(data['activityLevel'] as String?),
      bodyFatPercent: (data['bodyFatPercent'] as num?)?.toDouble(),
      skeletalMuscleMassKg: (data['skeletalMuscleMassKg'] as num?)?.toDouble(),
      inBodyBmr: (data['inBodyBmr'] as num?)?.toDouble(),
      recommendedGoal:
          FitnessGoal.fromString(data['recommendedGoal'] as String?),
      recommendationSource: GoalRecommendationSource.fromString(
        data['recommendationSource'] as String?,
      ),
      recommendationMetricValue:
          (data['recommendationMetricValue'] as num?)?.toDouble() ?? 22.0,
      selectedGoal: FitnessGoal.fromString(data['selectedGoal'] as String?),
      bmr: (data['bmr'] as num?)?.toDouble() ?? 1600.0,
      isUsingInBodyBmr: (data['isUsingInBodyBmr'] as bool?) ?? false,
      tdee: (data['tdee'] as num?)?.toDouble() ?? 2200.0,
      dailyCalorieTarget:
          (data['dailyCalorieTarget'] as num?)?.toDouble() ?? 2200.0,
      dailyProteinTargetG:
          (data['dailyProteinTargetG'] as num?)?.toDouble() ?? 138.0,
      dailyCarbsTargetG:
          (data['dailyCarbsTargetG'] as num?)?.toDouble() ?? 248.0,
      dailyFatsTargetG: (data['dailyFatsTargetG'] as num?)?.toDouble() ?? 73.0,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
