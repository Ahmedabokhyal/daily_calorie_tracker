import '../constants/app_constants.dart';

class GoalRecommendationResult {
  const GoalRecommendationResult({
    required this.goal,
    required this.source,
    required this.metricValue,
  });

  final FitnessGoal goal;
  final GoalRecommendationSource source;
  final double metricValue;
}

class NutritionTargets {
  const NutritionTargets({
    required this.bmr,
    required this.isUsingInBodyBmr,
    required this.tdee,
    required this.dailyCalories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
  });

  final double bmr;
  final bool isUsingInBodyBmr;
  final double tdee;
  final double dailyCalories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatsGrams;
}

class ScaledMacros {
  const ScaledMacros({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
  });

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatsG;
}

/// Pure domain calculations for BMR, TDEE, BMI, Goal recommendation,
/// daily macro targets, food key normalization, and weight scaling.
class NutritionCalculator {
  const NutritionCalculator._();

  /// Normalizes a food name for `foods_cache` lookups:
  /// trims leading/trailing spaces, collapses repeated whitespace, lowercases,
  /// and replaces Firestore-unsafe slashes.
  static String normalizeFoodKey(String rawName) {
    final cleaned = rawName
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .toLowerCase()
        .replaceAll('/', '_');
    return cleaned;
  }

  /// Normalizes a barcode key in `foods_cache` so barcodes never collide with food names.
  static String normalizeBarcodeKey(String barcode) {
    return 'barcode_${barcode.trim()}';
  }

  /// Calculates BMI from weight (kg) and height (cm).
  static double calculateBmi({
    required double weightKg,
    required double heightCm,
  }) {
    final heightM = heightCm / 100.0;
    if (heightM <= 0) return 0;
    return weightKg / (heightM * heightM);
  }

  /// Automatic Fitness Goal Recommendation following REQUIREMENTS.md Section A.4:
  /// - If InBody Body Fat % is available:
  ///   - Male: > 22% -> Weight Loss, < 15% -> Muscle Gain, else Maintain
  ///   - Female: > 30% -> Weight Loss, < 22% -> Muscle Gain, else Maintain
  /// - Otherwise fall back to BMI:
  ///   - >= 25.0 -> Weight Loss, < 18.5 -> Muscle Gain, else Maintain
  static GoalRecommendationResult recommendGoal({
    required Gender gender,
    required double weightKg,
    required double heightCm,
    double? bodyFatPercent,
  }) {
    if (bodyFatPercent != null && bodyFatPercent > 0) {
      final FitnessGoal goal;
      if (gender == Gender.male) {
        if (bodyFatPercent > 22.0) {
          goal = FitnessGoal.weightLoss;
        } else if (bodyFatPercent < 15.0) {
          goal = FitnessGoal.muscleGain;
        } else {
          goal = FitnessGoal.maintain;
        }
      } else {
        if (bodyFatPercent > 30.0) {
          goal = FitnessGoal.weightLoss;
        } else if (bodyFatPercent < 22.0) {
          goal = FitnessGoal.muscleGain;
        } else {
          goal = FitnessGoal.maintain;
        }
      }
      return GoalRecommendationResult(
        goal: goal,
        source: GoalRecommendationSource.inBody,
        metricValue: bodyFatPercent,
      );
    }

    final bmi = calculateBmi(weightKg: weightKg, heightCm: heightCm);
    final FitnessGoal goal;
    if (bmi >= 25.0) {
      goal = FitnessGoal.weightLoss;
    } else if (bmi < 18.5) {
      goal = FitnessGoal.muscleGain;
    } else {
      goal = FitnessGoal.maintain;
    }
    return GoalRecommendationResult(
      goal: goal,
      source: GoalRecommendationSource.bmi,
      metricValue: bmi,
    );
  }

  /// Calculates BMR via Mifflin-St Jeor equation (or uses InBody BMR if provided).
  static ({double bmr, bool isUsingInBodyBmr}) calculateBmr({
    required Gender gender,
    required double weightKg,
    required double heightCm,
    required int age,
    double? inBodyBmr,
  }) {
    if (inBodyBmr != null && inBodyBmr > 0) {
      return (bmr: inBodyBmr, isUsingInBodyBmr: true);
    }

    final base = (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * age);
    final bmr = gender == Gender.male ? base + 5.0 : base - 161.0;
    return (bmr: bmr.clamp(500.0, 6000.0), isUsingInBodyBmr: false);
  }

  /// Calculates BMR, TDEE, and daily Calorie + Macronutrient targets
  /// based on the user's SELECTED fitness goal.
  static NutritionTargets calculateDailyTargets({
    required Gender gender,
    required double weightKg,
    required double heightCm,
    required int age,
    required ActivityLevel activityLevel,
    required FitnessGoal selectedGoal,
    double? inBodyBmr,
  }) {
    final bmrResult = calculateBmr(
      gender: gender,
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      inBodyBmr: inBodyBmr,
    );

    final tdee = bmrResult.bmr * activityLevel.multiplier;

    // Calorie adjustment by selected fitness goal with safe minimums.
    final double minSafeCalories = gender == Gender.male ? 1500.0 : 1200.0;
    final double targetCalories;
    final double proteinRatio;
    final double carbsRatio;
    final double fatsRatio;

    switch (selectedGoal) {
      case FitnessGoal.weightLoss:
        targetCalories = (tdee - 500.0).clamp(minSafeCalories, 6000.0);
        proteinRatio = 0.30;
        carbsRatio = 0.40;
        fatsRatio = 0.30;
      case FitnessGoal.maintain:
        targetCalories = tdee.clamp(minSafeCalories, 6000.0);
        proteinRatio = 0.25;
        carbsRatio = 0.45;
        fatsRatio = 0.30;
      case FitnessGoal.muscleGain:
        targetCalories = (tdee + 300.0).clamp(minSafeCalories, 6500.0);
        proteinRatio = 0.30;
        carbsRatio = 0.45;
        fatsRatio = 0.25;
    }

    // Protein: 4 kcal/g, Carbs: 4 kcal/g, Fats: 9 kcal/g
    final proteinGrams = (targetCalories * proteinRatio) / 4.0;
    final carbsGrams = (targetCalories * carbsRatio) / 4.0;
    final fatsGrams = (targetCalories * fatsRatio) / 9.0;

    return NutritionTargets(
      bmr: bmrResult.bmr.roundToDouble(),
      isUsingInBodyBmr: bmrResult.isUsingInBodyBmr,
      tdee: tdee.roundToDouble(),
      dailyCalories: targetCalories.roundToDouble(),
      proteinGrams: proteinGrams.roundToDouble(),
      carbsGrams: carbsGrams.roundToDouble(),
      fatsGrams: fatsGrams.roundToDouble(),
    );
  }

  /// Scales nutritional values from per-100g baseline to a target weight in grams.
  static ScaledMacros scaleNutritionForWeight({
    required double weightGrams,
    required double caloriesPer100g,
    required double proteinPer100g,
    required double carbsPer100g,
    required double fatsPer100g,
  }) {
    final factor = (weightGrams / 100.0).clamp(0.0, 1000.0);
    return ScaledMacros(
      calories: _round1(caloriesPer100g * factor),
      proteinG: _round1(proteinPer100g * factor),
      carbsG: _round1(carbsPer100g * factor),
      fatsG: _round1(fatsPer100g * factor),
    );
  }

  /// Estimates total weight in grams for a given quantity & unit,
  /// using optional food-specific unit mappings when available.
  static double estimateGramsForUnit({
    required double quantity,
    required FoodUnit unit,
    Map<String, double>? unitGramMap,
    double? defaultServingGrams,
  }) {
    if (unit == FoodUnit.g) return quantity;
    if (unit == FoodUnit.kg) return quantity * 1000.0;
    if (unit == FoodUnit.ml) return quantity;

    final mapped = unitGramMap?[unit.value];
    if (mapped != null && mapped > 0) {
      return quantity * mapped;
    }
    if (unit == FoodUnit.serving &&
        defaultServingGrams != null &&
        defaultServingGrams > 0) {
      return quantity * defaultServingGrams;
    }
    return quantity * unit.defaultGramsPerUnit;
  }

  static double _round1(double value) => (value * 10).round() / 10.0;
}
