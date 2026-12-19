import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';

import '../../core/constants/app_constants.dart';
import '../models/daily_summary.dart';

class AiNutritionEstimate {
  const AiNutritionEstimate({
    required this.foodName,
    required this.ingredients,
    required this.weightGrams,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
  });

  final String foodName;
  final List<String> ingredients;
  final double weightGrams;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
}

class AiServiceException implements Exception {
  const AiServiceException(this.message, {this.isTimeout = false});

  final String message;
  final bool isTimeout;

  @override
  String toString() => 'AiServiceException($message, timeout: $isTimeout)';
}

/// Stateless wrapper around Firebase AI Logic (`firebase_ai`) for Gemini
/// Text-to-Macros, Photo-to-Macros, and Daily Insight generation.
/// No API keys are stored on device.
class AiNutritionService {
  AiNutritionService({String modelName = 'gemini-2.5-flash'})
      : _modelName = modelName;

  final String _modelName;

  Schema get _nutritionSchema => Schema.object(
        description: 'Structured nutrition estimate for a food or meal.',
        properties: {
          'foodName': Schema.string(
            description: 'Clean concise meal or food name.',
          ),
          'ingredients': Schema.array(
            description: 'List of identified food items or ingredients.',
            items: Schema.string(),
          ),
          'weightGrams': Schema.number(
            description: 'Total estimated weight in grams (> 0).',
          ),
          'calories': Schema.number(
            description: 'Total calories (kcal) for the specified portion.',
          ),
          'proteinG': Schema.number(
            description: 'Total protein in grams for the specified portion.',
          ),
          'carbsG': Schema.number(
            description: 'Total carbohydrates in grams for the specified portion.',
          ),
          'fatsG': Schema.number(
            description: 'Total fats in grams for the specified portion.',
          ),
          'caloriesPer100g': Schema.number(
            description: 'Equivalent calories per 100g of this food.',
          ),
          'proteinPer100g': Schema.number(
            description: 'Equivalent protein in grams per 100g.',
          ),
          'carbsPer100g': Schema.number(
            description: 'Equivalent carbohydrates in grams per 100g.',
          ),
          'fatsPer100g': Schema.number(
            description: 'Equivalent fats in grams per 100g.',
          ),
        },
        optionalProperties: ['ingredients'],
      );

  GenerativeModel _structuredModel() {
    return FirebaseAI.googleAI().generativeModel(
      model: _modelName,
      generationConfig: GenerationConfig(
        temperature: 0.2,
        responseMimeType: 'application/json',
        responseSchema: _nutritionSchema,
      ),
    );
  }

  /// Estimates calories, macros, and per-100g baseline from meal text + quantity + unit.
  Future<AiNutritionEstimate> estimateFromText({
    required String foodDescription,
    required double quantity,
    required FoodUnit unit,
  }) async {
    try {
      final prompt = '''
You are a certified nutritionist. Estimate the nutritional facts for:
- Food/Meal: "$foodDescription"
- Quantity: $quantity
- Unit: ${unit.value}

Return realistic, standard USDA-aligned nutrition values in JSON matching the schema.
Ensure all numbers are non-negative and weightGrams > 0.
''';
      final response = await _structuredModel()
          .generateContent([Content.text(prompt)])
          .timeout(AppLimits.aiTimeout);

      return _parseEstimateResponse(
        response.text,
        fallbackName: foodDescription.trim(),
      );
    } on TimeoutException {
      throw const AiServiceException('AI request timed out', isTimeout: true);
    } catch (e) {
      if (e is AiServiceException) rethrow;
      throw AiServiceException('AI text estimation failed: $e');
    }
  }

  /// Identifies meal items, estimates weights, and calculates macros from a food photo.
  Future<AiNutritionEstimate> estimateFromPhoto({
    required Uint8List imageBytes,
    String mimeType = 'image/jpeg',
  }) async {
    try {
      final prompt = Content.multi([
        const TextPart('''
You are a certified nutritionist analyzing a meal photo.
Identify all visible food items, estimate their combined portion weight in grams,
and calculate total calories (kcal), protein (g), carbs (g), fats (g), and per-100g equivalents.
Return JSON strictly matching the schema.
'''),
        InlineDataPart(mimeType, imageBytes),
      ]);

      final response = await _structuredModel()
          .generateContent([prompt])
          .timeout(AppLimits.aiTimeout);

      return _parseEstimateResponse(
        response.text,
        fallbackName: 'Scanned Meal',
      );
    } on TimeoutException {
      throw const AiServiceException('AI photo request timed out', isTimeout: true);
    } catch (e) {
      if (e is AiServiceException) rethrow;
      throw AiServiceException('AI photo estimation failed: $e');
    }
  }

  /// Generates a short 1-2 sentence personalized daily nutrition tip in `en` or `ar`.
  Future<String?> generateDailyInsight({
    required DailySummary summary,
    required FitnessGoal goal,
    required String languageCode,
  }) async {
    try {
      final langLabel = languageCode == 'ar' ? 'Arabic' : 'English';
      final prompt = '''
Write a concise, encouraging 1 to 2 sentence nutrition tip in $langLabel.
User goal: ${goal.value}
Calories: ${summary.consumedCalories.round()} / ${summary.targetCalories.round()} kcal
Protein: ${summary.consumedProteinG.round()} / ${summary.targetProteinG.round()} g
Carbs: ${summary.consumedCarbsG.round()} / ${summary.targetCarbsG.round()} g
Fats: ${summary.consumedFatsG.round()} / ${summary.targetFatsG.round()} g
Keep it practical and directly actionable for the rest of today. No markdown, plain text only.
''';
      final model = FirebaseAI.googleAI().generativeModel(
        model: _modelName,
        generationConfig: GenerationConfig(
          temperature: 0.5,
          maxOutputTokens: 120,
        ),
      );
      final response = await model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 10));
      final text = response.text?.trim();
      return (text != null && text.isNotEmpty) ? text : null;
    } catch (_) {
      return null;
    }
  }

  AiNutritionEstimate _parseEstimateResponse(
    String? rawText, {
    required String fallbackName,
  }) {
    if (rawText == null || rawText.trim().isEmpty) {
      throw const AiServiceException('Empty AI response');
    }

    final decoded = jsonDecode(rawText);
    if (decoded is! Map<String, dynamic>) {
      throw const AiServiceException('Malformed AI JSON payload');
    }

    final weightGrams = _nonNegDouble(decoded['weightGrams'], fallback: 100.0);
    final safeWeight = weightGrams > 0 ? weightGrams : 100.0;
    final calories = _nonNegDouble(decoded['calories']);
    final proteinG = _nonNegDouble(decoded['proteinG']);
    final carbsG = _nonNegDouble(decoded['carbsG']);
    final fatsG = _nonNegDouble(decoded['fatsG']);

    final cal100 = _nonNegDouble(
      decoded['caloriesPer100g'],
      fallback: (calories / safeWeight) * 100.0,
    );
    final prot100 = _nonNegDouble(
      decoded['proteinPer100g'],
      fallback: (proteinG / safeWeight) * 100.0,
    );
    final carbs100 = _nonNegDouble(
      decoded['carbsPer100g'],
      fallback: (carbsG / safeWeight) * 100.0,
    );
    final fats100 = _nonNegDouble(
      decoded['fatsPer100g'],
      fallback: (fatsG / safeWeight) * 100.0,
    );

    final rawIngredients = decoded['ingredients'];
    final ingredients = rawIngredients is List
        ? rawIngredients.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    final name = (decoded['foodName'] as String?)?.trim();

    return AiNutritionEstimate(
      foodName: (name != null && name.isNotEmpty) ? name : fallbackName,
      ingredients: ingredients,
      weightGrams: _round1(safeWeight),
      calories: _round1(calories),
      proteinG: _round1(proteinG),
      carbsG: _round1(carbsG),
      fatsG: _round1(fatsG),
      caloriesPer100g: _round1(cal100),
      proteinPer100g: _round1(prot100),
      carbsPer100g: _round1(carbs100),
      fatsPer100g: _round1(fats100),
    );
  }

  double _nonNegDouble(dynamic value, {double fallback = 0.0}) {
    if (value is num) {
      final d = value.toDouble();
      return d.isFinite && d >= 0 ? d : fallback;
    }
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null && parsed.isFinite && parsed >= 0) return parsed;
    }
    return fallback;
  }

  double _round1(double v) => (v * 10).round() / 10.0;
}
