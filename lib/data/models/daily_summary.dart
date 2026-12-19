import '../../core/constants/app_constants.dart';
import 'meal_entry.dart';
import 'user_profile.dart';

/// Immutable summary of a single day's intake vs daily targets.
/// Provides independent over-limit indicators and `[0.0, 1.0]` clamped visual ratios.
class DailySummary {
  const DailySummary({
    required this.date,
    required this.meals,
    required this.consumedCalories,
    required this.consumedProteinG,
    required this.consumedCarbsG,
    required this.consumedFatsG,
    required this.targetCalories,
    required this.targetProteinG,
    required this.targetCarbsG,
    required this.targetFatsG,
  });

  final DateTime date;
  final List<MealEntry> meals;

  final double consumedCalories;
  final double consumedProteinG;
  final double consumedCarbsG;
  final double consumedFatsG;

  final double targetCalories;
  final double targetProteinG;
  final double targetCarbsG;
  final double targetFatsG;

  factory DailySummary.fromMeals({
    required DateTime date,
    required List<MealEntry> meals,
    required UserProfile profile,
  }) {
    double cals = 0;
    double protein = 0;
    double carbs = 0;
    double fats = 0;

    for (final meal in meals) {
      cals += meal.calories;
      protein += meal.proteinG;
      carbs += meal.carbsG;
      fats += meal.fatsG;
    }

    return DailySummary(
      date: DateTime(date.year, date.month, date.day),
      meals: List.unmodifiable(meals),
      consumedCalories: cals,
      consumedProteinG: protein,
      consumedCarbsG: carbs,
      consumedFatsG: fats,
      targetCalories: profile.dailyCalorieTarget,
      targetProteinG: profile.dailyProteinTargetG,
      targetCarbsG: profile.dailyCarbsTargetG,
      targetFatsG: profile.dailyFatsTargetG,
    );
  }

  // Independent over-limit checks
  bool get isCaloriesOver => consumedCalories > targetCalories;
  bool get isProteinOver => consumedProteinG > targetProteinG;
  bool get isCarbsOver => consumedCarbsG > targetCarbsG;
  bool get isFatsOver => consumedFatsG > targetFatsG;

  // Exact over-limit & remaining values
  double get caloriesOverAmount =>
      isCaloriesOver ? consumedCalories - targetCalories : 0.0;
  double get caloriesRemaining =>
      isCaloriesOver ? 0.0 : targetCalories - consumedCalories;

  double get proteinOverAmount =>
      isProteinOver ? consumedProteinG - targetProteinG : 0.0;
  double get carbsOverAmount =>
      isCarbsOver ? consumedCarbsG - targetCarbsG : 0.0;
  double get fatsOverAmount => isFatsOver ? consumedFatsG - targetFatsG : 0.0;

  // Overflow-protected [0.0, 1.0] progress ratios
  double get calorieProgress => targetCalories > 0
      ? (consumedCalories / targetCalories).clamp(0.0, 1.0)
      : 0.0;
  double get proteinProgress => targetProteinG > 0
      ? (consumedProteinG / targetProteinG).clamp(0.0, 1.0)
      : 0.0;
  double get carbsProgress => targetCarbsG > 0
      ? (consumedCarbsG / targetCarbsG).clamp(0.0, 1.0)
      : 0.0;
  double get fatsProgress => targetFatsG > 0
      ? (consumedFatsG / targetFatsG).clamp(0.0, 1.0)
      : 0.0;

  Map<MealType, List<MealEntry>> get mealsByType {
    final map = <MealType, List<MealEntry>>{
      for (final type in MealType.values) type: <MealEntry>[],
    };
    for (final meal in meals) {
      map[meal.mealType]!.add(meal);
    }
    return map;
  }
}
