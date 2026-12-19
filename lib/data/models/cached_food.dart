import 'package:cloud_firestore/cloud_firestore.dart';

/// Shared global food catalog entry stored in `foods_cache/{normalizedKey}`.
/// Used by Cloud Cache-Aside lookup to reuse AI & Open Food Facts results across all users.
class CachedFood {
  const CachedFood({
    required this.normalizedKey,
    required this.displayName,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
    required this.source,
    required this.updatedAt,
    this.barcode,
    this.defaultServingGrams = 100.0,
    this.unitGramMap = const {},
    this.isAiEstimated = false,
  });

  final String normalizedKey;
  final String displayName;
  final String? barcode;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;
  final double defaultServingGrams;
  final Map<String, double> unitGramMap;
  final String source; // 'ai' or 'open_food_facts'
  final bool isAiEstimated;
  final DateTime updatedAt;

  Map<String, dynamic> toFirestore() {
    return {
      'normalizedKey': normalizedKey,
      'displayName': displayName,
      'barcode': barcode,
      'caloriesPer100g': caloriesPer100g,
      'proteinPer100g': proteinPer100g,
      'carbsPer100g': carbsPer100g,
      'fatsPer100g': fatsPer100g,
      'defaultServingGrams': defaultServingGrams,
      'unitGramMap': unitGramMap,
      'source': source,
      'isAiEstimated': isAiEstimated,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory CachedFood.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawMap = data['unitGramMap'];
    final parsedUnitMap = <String, double>{};
    if (rawMap is Map) {
      rawMap.forEach((k, v) {
        if (v is num) parsedUnitMap[k.toString()] = v.toDouble();
      });
    }

    return CachedFood(
      normalizedKey: (data['normalizedKey'] as String?) ?? doc.id,
      displayName: (data['displayName'] as String?) ?? doc.id,
      barcode: data['barcode'] as String?,
      caloriesPer100g: (data['caloriesPer100g'] as num?)?.toDouble() ?? 0.0,
      proteinPer100g: (data['proteinPer100g'] as num?)?.toDouble() ?? 0.0,
      carbsPer100g: (data['carbsPer100g'] as num?)?.toDouble() ?? 0.0,
      fatsPer100g: (data['fatsPer100g'] as num?)?.toDouble() ?? 0.0,
      defaultServingGrams:
          (data['defaultServingGrams'] as num?)?.toDouble() ?? 100.0,
      unitGramMap: parsedUnitMap,
      source: (data['source'] as String?) ?? 'ai',
      isAiEstimated: (data['isAiEstimated'] as bool?) ?? false,
      updatedAt: data['updatedAt'] is Timestamp
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
