/// Core domain constants, enums, and Firestore collection paths.
class FirestorePaths {
  const FirestorePaths._();

  static const String users = 'users';
  static const String mealsSubcollection = 'meals';
  static const String aiUsageSubcollection = 'ai_usage';
  static const String foodsCache = 'foods_cache';
}

class AppLimits {
  const AppLimits._();

  /// Per-user daily AI request cap to protect free-tier quotas.
  static const int dailyAiRequestLimit = 30;

  /// Timeout for AI estimation requests (Gemini via Firebase AI Logic).
  static const Duration aiTimeout = Duration(seconds: 15);

  /// Timeout for Open Food Facts barcode HTTP lookups.
  static const Duration barcodeTimeout = Duration(seconds: 12);

  /// SharedPreferences keys (strictly UI preferences).
  static const String prefLanguageCode = 'language_code';
  static const String prefThemeMode = 'theme_mode';
}

enum Gender {
  male('male'),
  female('female');

  const Gender(this.value);
  final String value;

  static Gender fromString(String? value) {
    return Gender.values.firstWhere(
      (g) => g.value == value,
      orElse: () => Gender.male,
    );
  }
}

enum ActivityLevel {
  sedentary('sedentary', 1.2),
  lightlyActive('lightly_active', 1.375),
  moderatelyActive('moderately_active', 1.55),
  veryActive('very_active', 1.725),
  extraActive('extra_active', 1.9);

  const ActivityLevel(this.value, this.multiplier);
  final String value;
  final double multiplier;

  static ActivityLevel fromString(String? value) {
    return ActivityLevel.values.firstWhere(
      (a) => a.value == value,
      orElse: () => ActivityLevel.moderatelyActive,
    );
  }
}

enum FitnessGoal {
  weightLoss('weight_loss'),
  maintain('maintain'),
  muscleGain('muscle_gain');

  const FitnessGoal(this.value);
  final String value;

  static FitnessGoal fromString(String? value) {
    return FitnessGoal.values.firstWhere(
      (g) => g.value == value,
      orElse: () => FitnessGoal.maintain,
    );
  }
}

enum GoalRecommendationSource {
  inBody('inbody'),
  bmi('bmi');

  const GoalRecommendationSource(this.value);
  final String value;

  static GoalRecommendationSource fromString(String? value) {
    return GoalRecommendationSource.values.firstWhere(
      (s) => s.value == value,
      orElse: () => GoalRecommendationSource.bmi,
    );
  }
}

enum MealType {
  breakfast('breakfast'),
  lunch('lunch'),
  dinner('dinner'),
  snacks('snacks');

  const MealType(this.value);
  final String value;

  static MealType fromString(String? value) {
    return MealType.values.firstWhere(
      (m) => m.value == value,
      orElse: () => MealType.lunch,
    );
  }

  /// Suggests a sensible default meal type based on current hour of day.
  static MealType defaultForDateTime(DateTime dt) {
    final hour = dt.hour;
    if (hour >= 5 && hour < 11) return MealType.breakfast;
    if (hour >= 11 && hour < 16) return MealType.lunch;
    if (hour >= 17 && hour < 22) return MealType.dinner;
    return MealType.snacks;
  }
}

enum FoodUnit {
  g('g', 1.0),
  kg('kg', 1000.0),
  ml('ml', 1.0),
  cup('cup', 240.0),
  slice('slice', 30.0),
  piece('piece', 100.0),
  tbsp('tbsp', 15.0),
  tsp('tsp', 5.0),
  serving('serving', 100.0);

  const FoodUnit(this.value, this.defaultGramsPerUnit);
  final String value;

  /// Fallback approximate gram equivalent when a cached food has no
  /// custom gram mapping for this unit.
  final double defaultGramsPerUnit;

  static FoodUnit fromString(String? value) {
    return FoodUnit.values.firstWhere(
      (u) => u.value == value,
      orElse: () => FoodUnit.g,
    );
  }
}

enum MealSource {
  manualCache('manual_cache'),
  manualAi('manual_ai'),
  manualUser('manual_user'),
  photoAi('photo_ai'),
  barcodeCache('barcode_cache'),
  barcodeApi('barcode_api');

  const MealSource(this.value);
  final String value;

  static MealSource fromString(String? value) {
    return MealSource.values.firstWhere(
      (s) => s.value == value,
      orElse: () => MealSource.manualUser,
    );
  }
}
