import 'package:daily_calorie_tracker/core/constants/app_constants.dart';
import 'package:daily_calorie_tracker/core/utils/nutrition_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NutritionCalculator.normalizeFoodKey', () {
    test('trims, collapses whitespace, lowercases, and strips slashes', () {
      expect(
        NutritionCalculator.normalizeFoodKey('  Grilled   Chicken / Breast  '),
        'grilled chicken _ breast',
      );
      expect(
        NutritionCalculator.normalizeFoodKey('Boiled Eggs'),
        'boiled eggs',
      );
    });
  });

  group('NutritionCalculator.recommendGoal', () {
    test('uses InBody body fat % for men when provided', () {
      expect(
        NutritionCalculator.recommendGoal(
          gender: Gender.male,
          weightKg: 70,
          heightCm: 180,
          bodyFatPercent: 25.0,
        ).goal,
        FitnessGoal.weightLoss,
      );
      expect(
        NutritionCalculator.recommendGoal(
          gender: Gender.male,
          weightKg: 70,
          heightCm: 180,
          bodyFatPercent: 12.0,
        ).goal,
        FitnessGoal.muscleGain,
      );
      final maintain = NutritionCalculator.recommendGoal(
        gender: Gender.male,
        weightKg: 95, // high BMI ignored because BF% is provided
        heightCm: 180,
        bodyFatPercent: 18.0,
      );
      expect(maintain.goal, FitnessGoal.maintain);
      expect(maintain.source, GoalRecommendationSource.inBody);
    });

    test('uses InBody body fat % for women when provided', () {
      expect(
        NutritionCalculator.recommendGoal(
          gender: Gender.female,
          weightKg: 60,
          heightCm: 165,
          bodyFatPercent: 32.0,
        ).goal,
        FitnessGoal.weightLoss,
      );
      expect(
        NutritionCalculator.recommendGoal(
          gender: Gender.female,
          weightKg: 60,
          heightCm: 165,
          bodyFatPercent: 20.0,
        ).goal,
        FitnessGoal.muscleGain,
      );
      expect(
        NutritionCalculator.recommendGoal(
          gender: Gender.female,
          weightKg: 60,
          heightCm: 165,
          bodyFatPercent: 26.0,
        ).goal,
        FitnessGoal.maintain,
      );
    });

    test('falls back to BMI when Body Fat % is absent', () {
      final overweight = NutritionCalculator.recommendGoal(
        gender: Gender.male,
        weightKg: 85,
        heightCm: 175,
      );
      expect(overweight.goal, FitnessGoal.weightLoss);
      expect(overweight.source, GoalRecommendationSource.bmi);

      final underweight = NutritionCalculator.recommendGoal(
        gender: Gender.female,
        weightKg: 45,
        heightCm: 170,
      );
      expect(underweight.goal, FitnessGoal.muscleGain);

      final healthy = NutritionCalculator.recommendGoal(
        gender: Gender.male,
        weightKg: 70,
        heightCm: 175,
      );
      expect(healthy.goal, FitnessGoal.maintain);
    });
  });

  group('NutritionCalculator.calculateBmr & targets', () {
    test('uses InBody BMR as primary value when provided', () {
      final res = NutritionCalculator.calculateBmr(
        gender: Gender.male,
        weightKg: 80,
        heightCm: 180,
        age: 30,
        inBodyBmr: 1920,
      );
      expect(res.bmr, 1920);
      expect(res.isUsingInBodyBmr, isTrue);
    });

    test('calculates Mifflin-St Jeor for men and women when InBody BMR absent',
        () {
      final male = NutritionCalculator.calculateBmr(
        gender: Gender.male,
        weightKg: 80,
        heightCm: 180,
        age: 30,
      );
      // (10*80) + (6.25*180) - (5*30) + 5 = 800 + 1125 - 150 + 5 = 1780
      expect(male.bmr, 1780);
      expect(male.isUsingInBodyBmr, isFalse);

      final female = NutritionCalculator.calculateBmr(
        gender: Gender.female,
        weightKg: 60,
        heightCm: 165,
        age: 28,
      );
      // (10*60) + (6.25*165) - (5*28) - 161 = 600 + 1031.25 - 140 - 161 = 1330.25
      expect(female.bmr, closeTo(1330.25, 0.01));
      expect(female.isUsingInBodyBmr, isFalse);
    });

    test('scales macros accurately from per-100g baseline', () {
      final scaled = NutritionCalculator.scaleNutritionForWeight(
        weightGrams: 150,
        caloriesPer100g: 165,
        proteinPer100g: 31,
        carbsPer100g: 0,
        fatsPer100g: 3.6,
      );
      expect(scaled.calories, 247.5);
      expect(scaled.proteinG, 46.5);
      expect(scaled.carbsG, 0.0);
      expect(scaled.fatsG, 5.4);
    });
  });
}
