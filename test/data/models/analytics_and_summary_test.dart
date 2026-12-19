import 'package:daily_calorie_tracker/core/constants/app_constants.dart';
import 'package:daily_calorie_tracker/data/models/analytics_summary.dart';
import 'package:daily_calorie_tracker/data/models/daily_summary.dart';
import 'package:daily_calorie_tracker/data/models/meal_entry.dart';
import 'package:daily_calorie_tracker/data/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  MealEntry buildMeal({
    required String id,
    required DateTime dateTime,
    required double calories,
    double protein = 20,
    double carbs = 40,
    double fats = 10,
  }) {
    return MealEntry(
      id: id,
      foodName: 'Meal $id',
      quantity: 1,
      unit: FoodUnit.serving,
      weightGrams: 100,
      calories: calories,
      proteinG: protein,
      carbsG: carbs,
      fatsG: fats,
      mealType: MealType.lunch,
      dateTime: dateTime,
      source: MealSource.manualUser,
      isAiEstimated: false,
      baseCaloriesPer100g: calories,
      baseProteinPer100g: protein,
      baseCarbsPer100g: carbs,
      baseFatsPer100g: fats,
    );
  }

  group('AnalyticsSummary accuracy rules', () {
    test('represents unlogged days as null and averages only logged days', () {
      final start = DateTime(2026, 12, 1);
      final end = DateTime(2026, 12, 7);

      final meals = [
        // Day 1: 2000 kcal
        buildMeal(id: '1', dateTime: DateTime(2026, 12, 1, 12), calories: 1200),
        buildMeal(id: '2', dateTime: DateTime(2026, 12, 1, 19), calories: 800),
        // Day 2: unlogged -> must be null
        // Day 3: explicitly logged 0 kcal item (e.g. black coffee / water) -> must be 0.0, NOT null
        buildMeal(id: '3', dateTime: DateTime(2026, 12, 3, 9), calories: 0),
        // Day 4: 1000 kcal
        buildMeal(id: '4', dateTime: DateTime(2026, 12, 4, 13), calories: 1000),
      ];

      final summary = AnalyticsSummary.compute(
        startDate: start,
        endDate: end,
        meals: meals,
        dailyCalorieTarget: 2000,
      );

      expect(summary.dailyPoints.length, 7);
      expect(summary.dailyPoints[0].consumedCalories, 2000.0);
      expect(summary.dailyPoints[1].consumedCalories, isNull); // unlogged gap
      expect(summary.dailyPoints[2].consumedCalories, 0.0); // logged zero
      expect(summary.dailyPoints[3].consumedCalories, 1000.0);
      expect(summary.dailyPoints[4].consumedCalories, isNull);

      expect(summary.totalMealsLogged, 4);
      expect(summary.loggedDaysCount, 3);
      // Average across ONLY the 3 logged days: (2000 + 0 + 1000) / 3 = 1000.0
      expect(summary.averageDailyCalories, 1000.0);
    });
  });

  group('DailySummary independent over-limit & clamping', () {
    test('flags only exceeded macros independently and clamps ratios to 1.0',
        () {
      final profile = UserProfile.computed(
        uid: 'u1',
        email: 'a@b.com',
        name: 'Test',
        gender: Gender.male,
        age: 28,
        heightCm: 178,
        weightKg: 75,
        activityLevel: ActivityLevel.moderatelyActive,
        selectedGoal: FitnessGoal.maintain,
      );

      // Exceed calories and fats, stay within protein and carbs
      final meal = buildMeal(
        id: 'm1',
        dateTime: DateTime(2026, 12, 19, 13),
        calories: profile.dailyCalorieTarget + 300,
        protein: 40,
        carbs: 80,
        fats: profile.dailyFatsTargetG + 15,
      );

      final summary = DailySummary.fromMeals(
        date: DateTime(2026, 12, 19),
        meals: [meal],
        profile: profile,
      );

      expect(summary.isCaloriesOver, isTrue);
      expect(summary.caloriesOverAmount, 300);
      expect(summary.calorieProgress, 1.0); // Clamped to [0.0, 1.0]

      expect(summary.isFatsOver, isTrue);
      expect(summary.fatsOverAmount, 15);
      expect(summary.fatsProgress, 1.0);

      expect(summary.isProteinOver, isFalse);
      expect(summary.isCarbsOver, isFalse);
    });
  });
}
