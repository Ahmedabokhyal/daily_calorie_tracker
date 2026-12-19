import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/meal_entry.dart';
import '../../../../data/repositories/meal_repository.dart';

/// Shared ViewModel for Add Manual, Scan Meal, Barcode Scan, and Edit Meal flows.
class LogMealViewModel extends ChangeNotifier {
  LogMealViewModel(this._mealRepo);

  final MealRepository _mealRepo;

  bool _isBusy = false;
  MealLookupErrorType? _lastError;

  bool get isBusy => _isBusy;
  MealLookupErrorType? get lastError => _lastError;

  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  /// Cache-Aside + AI Text-to-Macros auto-save.
  Future<MealEntry?> submitManualWithLookup({
    required String uid,
    required String foodName,
    required double quantity,
    required FoodUnit unit,
    required MealType mealType,
    required DateTime dateTime,
  }) async {
    if (_isBusy) return null;
    _setBusy(true);
    try {
      final saved = await _mealRepo.logManualWithCacheAside(
        uid: uid,
        foodName: foodName,
        quantity: quantity,
        unit: unit,
        mealType: mealType,
        dateTime: dateTime,
      );
      _lastError = null;
      return saved;
    } on MealLookupException catch (e) {
      _lastError = e.type;
      return null;
    } catch (_) {
      _lastError = MealLookupErrorType.offlineOrNetwork;
      return null;
    } finally {
      _setBusy(false);
    }
  }

  /// Direct manual entry fallback when offline, rate-limited, or barcode missing.
  Future<MealEntry?> saveDirectManualMeal({
    required String uid,
    required String foodName,
    required double quantity,
    required FoodUnit unit,
    required double weightGrams,
    required double calories,
    required double proteinG,
    required double carbsG,
    required double fatsG,
    required MealType mealType,
    required DateTime dateTime,
  }) async {
    if (_isBusy) return null;
    _setBusy(true);
    try {
      final safeWeight = weightGrams > 0 ? weightGrams : 100.0;
      final entry = MealEntry(
        id: '',
        foodName: foodName.trim(),
        quantity: quantity,
        unit: unit,
        weightGrams: safeWeight,
        calories: calories,
        proteinG: proteinG,
        carbsG: carbsG,
        fatsG: fatsG,
        mealType: mealType,
        dateTime: dateTime,
        source: MealSource.manualUser,
        isAiEstimated: false,
        baseCaloriesPer100g: (calories / safeWeight) * 100.0,
        baseProteinPer100g: (proteinG / safeWeight) * 100.0,
        baseCarbsPer100g: (carbsG / safeWeight) * 100.0,
        baseFatsPer100g: (fatsG / safeWeight) * 100.0,
      );
      final saved = await _mealRepo.saveDirectManualMeal(uid, entry);
      _lastError = null;
      return saved;
    } catch (_) {
      _lastError = MealLookupErrorType.offlineOrNetwork;
      return null;
    } finally {
      _setBusy(false);
    }
  }

  /// AI Photo-to-Macros direct auto-save (never uploads raw image to Firestore).
  Future<MealEntry?> scanMealPhoto({
    required String uid,
    required Uint8List imageBytes,
    required MealType mealType,
    required DateTime dateTime,
    String mimeType = 'image/jpeg',
  }) async {
    if (_isBusy) return null;
    _setBusy(true);
    try {
      final saved = await _mealRepo.logPhotoMeal(
        uid: uid,
        imageBytes: imageBytes,
        mealType: mealType,
        dateTime: dateTime,
        mimeType: mimeType,
      );
      _lastError = null;
      return saved;
    } on MealLookupException catch (e) {
      _lastError = e.type;
      return null;
    } catch (_) {
      _lastError = MealLookupErrorType.aiFailed;
      return null;
    } finally {
      _setBusy(false);
    }
  }

  /// Barcode Cloud Cache-Aside (`foods_cache` -> Open Food Facts) auto-save.
  Future<MealEntry?> scanBarcode({
    required String uid,
    required String barcode,
    required MealType mealType,
    required DateTime dateTime,
  }) async {
    if (_isBusy) return null;
    _setBusy(true);
    try {
      final saved = await _mealRepo.logBarcodeMeal(
        uid: uid,
        barcode: barcode,
        mealType: mealType,
        dateTime: dateTime,
      );
      _lastError = null;
      return saved;
    } on MealLookupException catch (e) {
      _lastError = e.type;
      return null;
    } catch (_) {
      _lastError = MealLookupErrorType.offlineOrNetwork;
      return null;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> updateMeal(String uid, MealEntry updated) async {
    if (_isBusy) return false;
    _setBusy(true);
    try {
      await _mealRepo.updateMeal(uid, updated);
      return true;
    } catch (_) {
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> deleteMeal(String uid, String mealId) async {
    if (_isBusy) return false;
    _setBusy(true);
    try {
      await _mealRepo.deleteMeal(uid, mealId);
      return true;
    } catch (_) {
      return false;
    } finally {
      _setBusy(false);
    }
  }

  String localizedError(AppLocalizations l10n, MealLookupErrorType type) {
    switch (type) {
      case MealLookupErrorType.aiTimeout:
        return l10n.errAiTimeout;
      case MealLookupErrorType.aiRateLimit:
        return l10n.errAiRateLimit(AppLimits.dailyAiRequestLimit);
      case MealLookupErrorType.aiFailed:
        return l10n.errAiFailed;
      case MealLookupErrorType.barcodeNotFound:
        return l10n.barcodeNotFound;
      case MealLookupErrorType.offlineOrNetwork:
        return l10n.errOfflineFallback;
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
