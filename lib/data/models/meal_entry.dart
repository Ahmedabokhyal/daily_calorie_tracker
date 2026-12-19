import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/nutrition_calculator.dart';

/// Immutable meal log entry stored under `users/{uid}/meals/{mealId}`.
/// Raw food photos are NEVER stored in Firestore — only structured nutrition data.
class MealEntry {
  const MealEntry({
    required this.id,
    required this.foodName,
    required this.quantity,
    required this.unit,
    required this.weightGrams,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    required this.mealType,
    required this.dateTime,
    required this.source,
    required this.isAiEstimated,
    this.ingredients = const [],
    this.baseCaloriesPer100g,
    this.baseProteinPer100g,
    this.baseCarbsPer100g,
    this.baseFatsPer100g,
  });

  final String id;
  final String foodName;
  final List<String> ingredients;
  final double quantity;
  final FoodUnit unit;
  final double weightGrams;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final MealType mealType;
  final DateTime dateTime;
  final MealSource source;
  final bool isAiEstimated;

  // Baseline per-100g values enabling live macro recalculation on edit.
  final double? baseCaloriesPer100g;
  final double? baseProteinPer100g;
  final double? baseCarbsPer100g;
  final double? baseFatsPer100g;

  bool get hasBasePer100g =>
      baseCaloriesPer100g != null &&
      baseProteinPer100g != null &&
      baseCarbsPer100g != null &&
      baseFatsPer100g != null;

  /// Returns a recalculated copy when `weightGrams` changes and baseline per-100g data exists.
  MealEntry recalculateForWeight(double newWeightGrams) {
    if (!hasBasePer100g) {
      return copyWith(weightGrams: newWeightGrams);
    }
    final scaled = NutritionCalculator.scaleNutritionForWeight(
      weightGrams: newWeightGrams,
      caloriesPer100g: baseCaloriesPer100g!,
      proteinPer100g: baseProteinPer100g!,
      carbsPer100g: baseCarbsPer100g!,
      fatsPer100g: baseFatsPer100g!,
    );
    return copyWith(
      weightGrams: newWeightGrams,
      calories: scaled.calories,
      proteinG: scaled.proteinG,
      carbsG: scaled.carbsG,
      fatsG: scaled.fatsG,
    );
  }

  MealEntry copyWith({
    String? id,
    String? foodName,
    List<String>? ingredients,
    double? quantity,
    FoodUnit? unit,
    double? weightGrams,
    double? calories,
    double? proteinG,
    double? carbsG,
    double? fatsG,
    MealType? mealType,
    DateTime? dateTime,
    MealSource? source,
    bool? isAiEstimated,
    double? baseCaloriesPer100g,
    double? baseProteinPer100g,
    double? baseCarbsPer100g,
    double? baseFatsPer100g,
  }) {
    return MealEntry(
      id: id ?? this.id,
      foodName: foodName ?? this.foodName,
      ingredients: ingredients ?? this.ingredients,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      weightGrams: weightGrams ?? this.weightGrams,
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatsG: fatsG ?? this.fatsG,
      mealType: mealType ?? this.mealType,
      dateTime: dateTime ?? this.dateTime,
      source: source ?? this.source,
      isAiEstimated: isAiEstimated ?? this.isAiEstimated,
      baseCaloriesPer100g: baseCaloriesPer100g ?? this.baseCaloriesPer100g,
      baseProteinPer100g: baseProteinPer100g ?? this.baseProteinPer100g,
      baseCarbsPer100g: baseCarbsPer100g ?? this.baseCarbsPer100g,
      baseFatsPer100g: baseFatsPer100g ?? this.baseFatsPer100g,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'foodName': foodName,
      'ingredients': ingredients,
      'quantity': quantity,
      'unit': unit.value,
      'weightGrams': weightGrams,
      'calories': calories,
      'proteinG': proteinG,
      'carbsG': carbsG,
      'fatsG': fatsG,
      'mealType': mealType.value,
      'dateTime': Timestamp.fromDate(dateTime),
      'source': source.value,
      'isAiEstimated': isAiEstimated,
      'baseCaloriesPer100g': baseCaloriesPer100g,
      'baseProteinPer100g': baseProteinPer100g,
      'baseCarbsPer100g': baseCarbsPer100g,
      'baseFatsPer100g': baseFatsPer100g,
    };
  }

  factory MealEntry.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawIngredients = data['ingredients'];
    return MealEntry(
      id: doc.id,
      foodName: (data['foodName'] as String?) ?? '',
      ingredients: rawIngredients is List
          ? rawIngredients.map((e) => e.toString()).toList()
          : const [],
      quantity: (data['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: FoodUnit.fromString(data['unit'] as String?),
      weightGrams: (data['weightGrams'] as num?)?.toDouble() ?? 100.0,
      calories: (data['calories'] as num?)?.toDouble() ?? 0.0,
      proteinG: (data['proteinG'] as num?)?.toDouble() ?? 0.0,
      carbsG: (data['carbsG'] as num?)?.toDouble() ?? 0.0,
      fatsG: (data['fatsG'] as num?)?.toDouble() ?? 0.0,
      mealType: MealType.fromString(data['mealType'] as String?),
      dateTime: _parseDateTime(data['dateTime']),
      source: MealSource.fromString(data['source'] as String?),
      isAiEstimated: (data['isAiEstimated'] as bool?) ?? false,
      baseCaloriesPer100g: (data['baseCaloriesPer100g'] as num?)?.toDouble(),
      baseProteinPer100g: (data['baseProteinPer100g'] as num?)?.toDouble(),
      baseCarbsPer100g: (data['baseCarbsPer100g'] as num?)?.toDouble(),
      baseFatsPer100g: (data['baseFatsPer100g'] as num?)?.toDouble(),
    );
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
