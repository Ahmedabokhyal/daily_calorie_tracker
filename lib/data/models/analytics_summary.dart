import 'meal_entry.dart';

/// Represents a single day's calorie log point.
/// `consumedCalories` is strictly `null` when NO meals were logged on that day
/// (distinguishing unlogged gaps from days with 0.0 recorded intake).
class DailyCaloriePoint {
  const DailyCaloriePoint({
    required this.date,
    required this.consumedCalories,
    required this.mealCount,
  });

  final DateTime date;
  final double? consumedCalories;
  final int mealCount;

  bool get hasLoggedMeals => consumedCalories != null && mealCount > 0;
}

class WeeklyBreakdownItem {
  const WeeklyBreakdownItem({
    required this.weekNumber,
    required this.startDate,
    required this.endDate,
    required this.totalMeals,
    required this.loggedDays,
    required this.averageDailyCalories,
    required this.totalCalories,
  });

  final int weekNumber;
  final DateTime startDate;
  final DateTime endDate;
  final int totalMeals;
  final int loggedDays;
  final double? averageDailyCalories;
  final double totalCalories;
}

/// Aggregated Weekly or Monthly nutrition analytics.
/// Average daily calories are strictly calculated using ONLY days with >= 1 logged meal.
class AnalyticsSummary {
  const AnalyticsSummary({
    required this.startDate,
    required this.endDate,
    required this.dailyCalorieTarget,
    required this.dailyPoints,
    required this.totalMealsLogged,
    required this.loggedDaysCount,
    required this.averageDailyCalories,
    required this.totalProteinG,
    required this.totalCarbsG,
    required this.totalFatsG,
    required this.weeklyBreakdown,
  });

  final DateTime startDate;
  final DateTime endDate;
  final double dailyCalorieTarget;
  final List<DailyCaloriePoint> dailyPoints;
  final int totalMealsLogged;
  final int loggedDaysCount;
  final double? averageDailyCalories;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatsG;
  final List<WeeklyBreakdownItem> weeklyBreakdown;

  double get totalMacroGrams => totalProteinG + totalCarbsG + totalFatsG;

  double get proteinPercent =>
      totalMacroGrams > 0 ? (totalProteinG / totalMacroGrams) * 100.0 : 0.0;
  double get carbsPercent =>
      totalMacroGrams > 0 ? (totalCarbsG / totalMacroGrams) * 100.0 : 0.0;
  double get fatsPercent =>
      totalMacroGrams > 0 ? (totalFatsG / totalMacroGrams) * 100.0 : 0.0;

  factory AnalyticsSummary.compute({
    required DateTime startDate,
    required DateTime endDate,
    required List<MealEntry> meals,
    required double dailyCalorieTarget,
    bool includeWeeklyBreakdown = false,
  }) {
    final normalizedStart =
        DateTime(startDate.year, startDate.month, startDate.day);
    final normalizedEnd = DateTime(endDate.year, endDate.month, endDate.day);

    // Group meals by calendar day key (yyyy-MM-dd)
    final mealsByDay = <DateTime, List<MealEntry>>{};
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFats = 0;

    for (final meal in meals) {
      final day = DateTime(
        meal.dateTime.year,
        meal.dateTime.month,
        meal.dateTime.day,
      );
      if (day.isBefore(normalizedStart) || day.isAfter(normalizedEnd)) continue;
      mealsByDay.putIfAbsent(day, () => <MealEntry>[]).add(meal);
      totalProtein += meal.proteinG;
      totalCarbs += meal.carbsG;
      totalFats += meal.fatsG;
    }

    final points = <DailyCaloriePoint>[];
    int loggedDays = 0;
    int totalMeals = 0;
    double sumCaloriesAcrossLoggedDays = 0;

    var cursor = normalizedStart;
    while (!cursor.isAfter(normalizedEnd)) {
      final dayMeals = mealsByDay[cursor];
      if (dayMeals == null || dayMeals.isEmpty) {
        // Unlogged day -> null (NOT 0.0)
        points.add(
          DailyCaloriePoint(
            date: cursor,
            consumedCalories: null,
            mealCount: 0,
          ),
        );
      } else {
        final dayCals = dayMeals.fold<double>(0.0, (s, m) => s + m.calories);
        points.add(
          DailyCaloriePoint(
            date: cursor,
            consumedCalories: dayCals,
            mealCount: dayMeals.length,
          ),
        );
        loggedDays++;
        totalMeals += dayMeals.length;
        sumCaloriesAcrossLoggedDays += dayCals;
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    final avgCalories =
        loggedDays > 0 ? sumCaloriesAcrossLoggedDays / loggedDays : null;

    final breakdown = <WeeklyBreakdownItem>[];
    if (includeWeeklyBreakdown && points.isNotEmpty) {
      int weekIndex = 1;
      for (int i = 0; i < points.length; i += 7) {
        final chunkEnd = (i + 7 < points.length) ? i + 7 : points.length;
        final slice = points.sublist(i, chunkEnd);
        int wMeals = 0;
        int wLogged = 0;
        double wCals = 0;
        for (final p in slice) {
          if (p.hasLoggedMeals) {
            wLogged++;
            wMeals += p.mealCount;
            wCals += p.consumedCalories!;
          }
        }
        breakdown.add(
          WeeklyBreakdownItem(
            weekNumber: weekIndex,
            startDate: slice.first.date,
            endDate: slice.last.date,
            totalMeals: wMeals,
            loggedDays: wLogged,
            averageDailyCalories: wLogged > 0 ? wCals / wLogged : null,
            totalCalories: wCals,
          ),
        );
        weekIndex++;
      }
    }

    return AnalyticsSummary(
      startDate: normalizedStart,
      endDate: normalizedEnd,
      dailyCalorieTarget: dailyCalorieTarget,
      dailyPoints: List.unmodifiable(points),
      totalMealsLogged: totalMeals,
      loggedDaysCount: loggedDays,
      averageDailyCalories: avgCalories,
      totalProteinG: totalProtein,
      totalCarbsG: totalCarbs,
      totalFatsG: totalFats,
      weeklyBreakdown: List.unmodifiable(breakdown),
    );
  }
}
