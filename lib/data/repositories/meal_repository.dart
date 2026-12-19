import 'dart:async';
import 'dart:typed_data';

import '../../core/constants/app_constants.dart';
import '../../core/utils/nutrition_calculator.dart';
import '../models/cached_food.dart';
import '../models/daily_summary.dart';
import '../models/meal_entry.dart';
import '../services/ai_nutrition_service.dart';
import '../services/barcode_food_service.dart';
import '../services/firestore_service.dart';

enum MealLookupErrorType {
  aiTimeout,
  aiRateLimit,
  aiFailed,
  barcodeNotFound,
  offlineOrNetwork,
}

class MealLookupException implements Exception {
  const MealLookupException(this.type, [this.details]);

  final MealLookupErrorType type;
  final String? details;

  @override
  String toString() => 'MealLookupException($type, $details)';
}

/// Single source of truth for meal logs, analytics queries, and the
/// Cloud Cache-Aside lookup flow (`foods_cache` -> API -> `foods_cache` -> `users/{uid}/meals`).
class MealRepository {
  MealRepository({
    required FirestoreService firestoreService,
    required AiNutritionService aiNutritionService,
    required BarcodeFoodService barcodeFoodService,
  })  : _firestore = firestoreService,
        _ai = aiNutritionService,
        _barcode = barcodeFoodService;

  final FirestoreService _firestore;
  final AiNutritionService _ai;
  final BarcodeFoodService _barcode;

  // ---------------------------------------------------------------------------
  // Queries & Streams
  // ---------------------------------------------------------------------------

  Stream<List<MealEntry>> watchMealsForDate(String uid, DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return _firestore.watchMealsInRange(
      uid: uid,
      startInclusive: start,
      endExclusive: end,
    );
  }

  Future<List<MealEntry>> getMealsForDateRange({
    required String uid,
    required DateTime startDate,
    required DateTime endDateInclusive,
  }) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final endExclusive = DateTime(
      endDateInclusive.year,
      endDateInclusive.month,
      endDateInclusive.day,
    ).add(const Duration(days: 1));

    return _firestore.getMealsInRange(
      uid: uid,
      startInclusive: start,
      endExclusive: endExclusive,
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Add Manual (Meal + Quantity + Unit) — Cloud Cache-Aside + AI Text-to-Macros
  // ---------------------------------------------------------------------------

  Future<MealEntry> logManualWithCacheAside({
    required String uid,
    required String foodName,
    required double quantity,
    required FoodUnit unit,
    required MealType mealType,
    required DateTime dateTime,
  }) async {
    final normalizedKey = NutritionCalculator.normalizeFoodKey(foodName);

    // Step 1: Check Cloud Firestore `foods_cache` (0 AI calls on hit)
    CachedFood? cached;
    try {
      cached = await _firestore.getCachedFood(normalizedKey);
    } catch (_) {
      // Offline or transient Firestore read failure -> continue to fallback check
      cached = null;
    }

    if (cached != null) {
      final weightGrams = NutritionCalculator.estimateGramsForUnit(
        quantity: quantity,
        unit: unit,
        unitGramMap: cached.unitGramMap,
        defaultServingGrams: cached.defaultServingGrams,
      );
      final scaled = NutritionCalculator.scaleNutritionForWeight(
        weightGrams: weightGrams,
        caloriesPer100g: cached.caloriesPer100g,
        proteinPer100g: cached.proteinPer100g,
        carbsPer100g: cached.carbsPer100g,
        fatsPer100g: cached.fatsPer100g,
      );

      final entry = MealEntry(
        id: '',
        foodName: cached.displayName,
        quantity: quantity,
        unit: unit,
        weightGrams: weightGrams,
        calories: scaled.calories,
        proteinG: scaled.proteinG,
        carbsG: scaled.carbsG,
        fatsG: scaled.fatsG,
        mealType: mealType,
        dateTime: dateTime,
        source: MealSource.manualCache,
        isAiEstimated: cached.isAiEstimated,
        baseCaloriesPer100g: cached.caloriesPer100g,
        baseProteinPer100g: cached.proteinPer100g,
        baseCarbsPer100g: cached.carbsPer100g,
        baseFatsPer100g: cached.fatsPer100g,
      );
      return _firestore.addMeal(uid, entry);
    }

    // Step 2: Cache miss -> enforce daily AI rate limit & call Gemini Text-to-Macros
    await _ensureWithinAiRateLimit(uid);

    final AiNutritionEstimate estimate;
    try {
      estimate = await _ai.estimateFromText(
        foodDescription: foodName,
        quantity: quantity,
        unit: unit,
      );
    } on AiServiceException catch (e) {
      throw MealLookupException(
        e.isTimeout
            ? MealLookupErrorType.aiTimeout
            : MealLookupErrorType.aiFailed,
        e.message,
      );
    }

    await _safeIncrementAiCount(uid);

    // Build custom unit gram mapping for this food if unit is not g/kg/ml
    final unitMap = <String, double>{};
    if (quantity > 0 &&
        unit != FoodUnit.g &&
        unit != FoodUnit.kg &&
        unit != FoodUnit.ml) {
      unitMap[unit.value] = estimate.weightGrams / quantity;
    }

    // Save into shared `foods_cache` for all users
    final newCached = CachedFood(
      normalizedKey: normalizedKey,
      displayName: estimate.foodName,
      caloriesPer100g: estimate.caloriesPer100g,
      proteinPer100g: estimate.proteinPer100g,
      carbsPer100g: estimate.carbsPer100g,
      fatsPer100g: estimate.fatsPer100g,
      defaultServingGrams: estimate.weightGrams,
      unitGramMap: unitMap,
      source: 'ai',
      isAiEstimated: true,
      updatedAt: DateTime.now(),
    );
    await _safeSaveCache(newCached);

    // Auto-save meal directly to `users/{uid}/meals`
    final entry = MealEntry(
      id: '',
      foodName: estimate.foodName,
      ingredients: estimate.ingredients,
      quantity: quantity,
      unit: unit,
      weightGrams: estimate.weightGrams,
      calories: estimate.calories,
      proteinG: estimate.proteinG,
      carbsG: estimate.carbsG,
      fatsG: estimate.fatsG,
      mealType: mealType,
      dateTime: dateTime,
      source: MealSource.manualAi,
      isAiEstimated: true,
      baseCaloriesPer100g: estimate.caloriesPer100g,
      baseProteinPer100g: estimate.proteinPer100g,
      baseCarbsPer100g: estimate.carbsPer100g,
      baseFatsPer100g: estimate.fatsPer100g,
    );
    return _firestore.addMeal(uid, entry);
  }

  // ---------------------------------------------------------------------------
  // 2. Scan Meal — AI Photo-to-Macros (Direct Auto-Save, No Image Upload)
  // ---------------------------------------------------------------------------

  Future<MealEntry> logPhotoMeal({
    required String uid,
    required Uint8List imageBytes,
    required MealType mealType,
    required DateTime dateTime,
    String mimeType = 'image/jpeg',
  }) async {
    await _ensureWithinAiRateLimit(uid);

    final AiNutritionEstimate estimate;
    try {
      estimate = await _ai.estimateFromPhoto(
        imageBytes: imageBytes,
        mimeType: mimeType,
      );
    } on AiServiceException catch (e) {
      throw MealLookupException(
        e.isTimeout
            ? MealLookupErrorType.aiTimeout
            : MealLookupErrorType.aiFailed,
        e.message,
      );
    }

    await _safeIncrementAiCount(uid);

    // Store ONLY structured nutrition data in Firestore (never upload raw meal image)
    final entry = MealEntry(
      id: '',
      foodName: estimate.foodName,
      ingredients: estimate.ingredients,
      quantity: 1.0,
      unit: FoodUnit.serving,
      weightGrams: estimate.weightGrams,
      calories: estimate.calories,
      proteinG: estimate.proteinG,
      carbsG: estimate.carbsG,
      fatsG: estimate.fatsG,
      mealType: mealType,
      dateTime: dateTime,
      source: MealSource.photoAi,
      isAiEstimated: true,
      baseCaloriesPer100g: estimate.caloriesPer100g,
      baseProteinPer100g: estimate.proteinPer100g,
      baseCarbsPer100g: estimate.carbsPer100g,
      baseFatsPer100g: estimate.fatsPer100g,
    );

    return _firestore.addMeal(uid, entry);
  }

  // ---------------------------------------------------------------------------
  // 3. Barcode Scan — Cloud Cache-Aside (`foods_cache` -> Open Food Facts API)
  // ---------------------------------------------------------------------------

  Future<MealEntry> logBarcodeMeal({
    required String uid,
    required String barcode,
    required MealType mealType,
    required DateTime dateTime,
  }) async {
    final cacheKey = NutritionCalculator.normalizeBarcodeKey(barcode);

    // Step 1: Check `foods_cache`
    CachedFood? cached;
    try {
      cached = await _firestore.getCachedFood(cacheKey);
    } catch (_) {
      cached = null;
    }

    if (cached != null) {
      final weight = cached.defaultServingGrams > 0
          ? cached.defaultServingGrams
          : 100.0;
      final scaled = NutritionCalculator.scaleNutritionForWeight(
        weightGrams: weight,
        caloriesPer100g: cached.caloriesPer100g,
        proteinPer100g: cached.proteinPer100g,
        carbsPer100g: cached.carbsPer100g,
        fatsPer100g: cached.fatsPer100g,
      );

      final entry = MealEntry(
        id: '',
        foodName: cached.displayName,
        quantity: 1.0,
        unit: FoodUnit.serving,
        weightGrams: weight,
        calories: scaled.calories,
        proteinG: scaled.proteinG,
        carbsG: scaled.carbsG,
        fatsG: scaled.fatsG,
        mealType: mealType,
        dateTime: dateTime,
        source: MealSource.barcodeCache,
        isAiEstimated: false,
        baseCaloriesPer100g: cached.caloriesPer100g,
        baseProteinPer100g: cached.proteinPer100g,
        baseCarbsPer100g: cached.carbsPer100g,
        baseFatsPer100g: cached.fatsPer100g,
      );
      return _firestore.addMeal(uid, entry);
    }

    // Step 2: Query Open Food Facts API
    final BarcodeFoodProduct? product;
    try {
      product = await _barcode.fetchProduct(barcode);
    } on TimeoutException {
      throw const MealLookupException(MealLookupErrorType.offlineOrNetwork);
    } catch (e) {
      throw MealLookupException(
        MealLookupErrorType.offlineOrNetwork,
        e.toString(),
      );
    }

    if (product == null) {
      throw const MealLookupException(MealLookupErrorType.barcodeNotFound);
    }

    // Save to shared `foods_cache`
    final newCached = CachedFood(
      normalizedKey: cacheKey,
      displayName: product.name,
      barcode: product.barcode,
      caloriesPer100g: product.caloriesPer100g,
      proteinPer100g: product.proteinPer100g,
      carbsPer100g: product.carbsPer100g,
      fatsPer100g: product.fatsPer100g,
      defaultServingGrams: product.servingGrams,
      source: 'open_food_facts',
      isAiEstimated: false,
      updatedAt: DateTime.now(),
    );
    await _safeSaveCache(newCached);

    final scaled = NutritionCalculator.scaleNutritionForWeight(
      weightGrams: product.servingGrams,
      caloriesPer100g: product.caloriesPer100g,
      proteinPer100g: product.proteinPer100g,
      carbsPer100g: product.carbsPer100g,
      fatsPer100g: product.fatsPer100g,
    );

    final entry = MealEntry(
      id: '',
      foodName: product.name,
      quantity: 1.0,
      unit: FoodUnit.serving,
      weightGrams: product.servingGrams,
      calories: scaled.calories,
      proteinG: scaled.proteinG,
      carbsG: scaled.carbsG,
      fatsG: scaled.fatsG,
      mealType: mealType,
      dateTime: dateTime,
      source: MealSource.barcodeApi,
      isAiEstimated: false,
      baseCaloriesPer100g: product.caloriesPer100g,
      baseProteinPer100g: product.proteinPer100g,
      baseCarbsPer100g: product.carbsPer100g,
      baseFatsPer100g: product.fatsPer100g,
    );

    return _firestore.addMeal(uid, entry);
  }

  // ---------------------------------------------------------------------------
  // Direct Manual Save / Update / Delete / Undo / Daily Insight
  // ---------------------------------------------------------------------------

  Future<MealEntry> saveDirectManualMeal(String uid, MealEntry meal) =>
      _firestore.addMeal(uid, meal);

  Future<void> updateMeal(String uid, MealEntry meal) =>
      _firestore.updateMeal(uid, meal);

  Future<void> deleteMeal(String uid, String mealId) =>
      _firestore.deleteMeal(uid, mealId);

  Future<MealEntry> restoreMeal(String uid, MealEntry meal) =>
      _firestore.addMeal(uid, meal);

  Future<String?> fetchDailyInsight({
    required DailySummary summary,
    required FitnessGoal goal,
    required String languageCode,
  }) {
    return _ai.generateDailyInsight(
      summary: summary,
      goal: goal,
      languageCode: languageCode,
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<void> _ensureWithinAiRateLimit(String uid) async {
    try {
      final used = await _firestore.getDailyAiRequestCount(uid, DateTime.now());
      if (used >= AppLimits.dailyAiRequestLimit) {
        throw const MealLookupException(MealLookupErrorType.aiRateLimit);
      }
    } catch (e) {
      if (e is MealLookupException) rethrow;
      // Offline Firestore cache miss should not block gracefully falling back
    }
  }

  Future<void> _safeIncrementAiCount(String uid) async {
    try {
      await _firestore.incrementDailyAiRequestCount(uid, DateTime.now());
    } catch (_) {
      // Non-critical counter failure should never fail meal save
    }
  }

  Future<void> _safeSaveCache(CachedFood food) async {
    try {
      await _firestore.saveCachedFood(food);
    } catch (_) {
      // Non-critical shared cache write failure should never block user meal save
    }
  }
}
