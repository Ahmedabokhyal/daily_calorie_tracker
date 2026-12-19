import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';

class BarcodeFoodProduct {
  const BarcodeFoodProduct({
    required this.barcode,
    required this.name,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
    required this.servingGrams,
  });

  final String barcode;
  final String name;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double servingGrams;
}

/// Stateless REST client for Open Food Facts API v2.
class BarcodeFoodService {
  BarcodeFoodService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Fetches packaged food nutrition from Open Food Facts.
  /// Returns `null` if the product does not exist or has incomplete nutrition data.
  Future<BarcodeFoodProduct?> fetchProduct(String rawBarcode) async {
    final barcode = rawBarcode.trim();
    if (barcode.isEmpty) return null;

    final uri = Uri.parse(
      'https://world.openfoodfacts.org/api/v2/product/$barcode.json',
    );

    final response = await _client.get(
      uri,
      headers: const {
        'User-Agent': 'DailyCalorieTrackerFlutter/1.0 (https://example.com)',
        'Accept': 'application/json',
      },
    ).timeout(AppLimits.barcodeTimeout);

    if (response.statusCode != 200) {
      return null;
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    if (decoded['status'] != 1) return null;

    final product = decoded['product'];
    if (product is! Map<String, dynamic>) return null;

    final nutriments = product['nutriments'];
    if (nutriments is! Map<String, dynamic>) return null;

    final productName = _extractProductName(product) ?? 'Product $barcode';
    final calories100 = _parseCaloriesPer100g(nutriments);
    final protein100 = _toDouble(nutriments['proteins_100g']) ?? 0.0;
    final carbs100 = _toDouble(nutriments['carbohydrates_100g']) ?? 0.0;
    final fats100 = _toDouble(nutriments['fat_100g']) ?? 0.0;

    if (calories100 == null) {
      return null;
    }

    final servingGrams = _toDouble(product['serving_quantity']) ?? 100.0;

    return BarcodeFoodProduct(
      barcode: barcode,
      name: productName,
      caloriesPer100g: calories100,
      proteinPer100g: protein100,
      carbsPer100g: carbs100,
      fatsPer100g: fats100,
      servingGrams: servingGrams > 0 ? servingGrams : 100.0,
    );
  }

  String? _extractProductName(Map<String, dynamic> product) {
    for (final key in ['product_name', 'product_name_en', 'product_name_ar', 'generic_name']) {
      final value = (product[key] as String?)?.trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }

  double? _parseCaloriesPer100g(Map<String, dynamic> nutriments) {
    final kcal = _toDouble(nutriments['energy-kcal_100g']) ??
        _toDouble(nutriments['energy-kcal']);
    if (kcal != null) return kcal;

    // Fallback: convert kJ to kcal (1 kcal ≈ 4.184 kJ)
    final kj = _toDouble(nutriments['energy-kj_100g']) ??
        _toDouble(nutriments['energy_100g']);
    if (kj != null) return (kj / 4.184);
    return null;
  }

  double? _toDouble(dynamic value) {
    if (value is num) {
      final d = value.toDouble();
      return d.isFinite && d >= 0 ? d : null;
    }
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null && parsed.isFinite && parsed >= 0) return parsed;
    }
    return null;
  }
}
