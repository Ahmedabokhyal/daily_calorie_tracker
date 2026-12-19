import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/models/daily_summary.dart';
import '../../../../data/models/meal_entry.dart';
import '../../../../data/models/user_profile.dart';
import '../../../../data/repositories/meal_repository.dart';

/// Holds Dashboard UI state: selected date, real-time daily meals stream,
/// computed `DailySummary`, AI Daily Insight, and delete/undo commands.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel(this._mealRepo);

  final MealRepository _mealRepo;

  StreamSubscription<List<MealEntry>>? _mealsSub;
  String? _activeUid;
  UserProfile? _profile;
  String _languageCode = 'en';

  DateTime _selectedDate = _dateOnly(DateTime.now());
  List<MealEntry> _meals = const [];
  bool _isLoadingMeals = false;

  String? _aiInsight;
  bool _isLoadingInsight = false;
  String _lastInsightKey = '';

  DateTime get selectedDate => _selectedDate;
  bool get isLoadingMeals => _isLoadingMeals;
  List<MealEntry> get meals => _meals;
  String? get aiInsight => _aiInsight;
  bool get isLoadingInsight => _isLoadingInsight;
  UserProfile? get profile => _profile;

  bool get isToday {
    final now = _dateOnly(DateTime.now());
    return _selectedDate == now;
  }

  DailySummary? get summary {
    final p = _profile;
    if (p == null) return null;
    return DailySummary.fromMeals(
      date: _selectedDate,
      meals: _meals,
      profile: p,
    );
  }

  /// Called when authenticated user, profile, or app language updates.
  void syncContext({
    required String? uid,
    required UserProfile? profile,
    required String languageCode,
  }) {
    final uidChanged = _activeUid != uid;
    final langChanged = _languageCode != languageCode;
    _activeUid = uid;
    _profile = profile;
    _languageCode = languageCode;

    if (uid == null) {
      _mealsSub?.cancel();
      _mealsSub = null;
      _meals = const [];
      _aiInsight = null;
      notifyListeners();
      return;
    }

    if (uidChanged || _mealsSub == null) {
      _subscribeToMeals();
    } else if (langChanged) {
      _lastInsightKey = '';
      _maybeRefreshInsight();
    } else {
      notifyListeners();
    }
  }

  void selectDate(DateTime date) {
    final target = _dateOnly(date);
    if (target == _selectedDate) return;
    _selectedDate = target;
    _aiInsight = null;
    _lastInsightKey = '';
    _subscribeToMeals();
  }

  void previousDay() => selectDate(_selectedDate.subtract(const Duration(days: 1)));

  void nextDay() {
    if (isToday) return;
    selectDate(_selectedDate.add(const Duration(days: 1)));
  }

  void goToToday() => selectDate(DateTime.now());

  Future<void> deleteMeal(MealEntry meal) async {
    final uid = _activeUid;
    if (uid == null) return;
    await _mealRepo.deleteMeal(uid, meal.id);
  }

  Future<void> restoreMeal(MealEntry meal) async {
    final uid = _activeUid;
    if (uid == null) return;
    await _mealRepo.restoreMeal(uid, meal);
  }

  Future<void> refreshAiInsight({bool force = false}) async {
    if (force) _lastInsightKey = '';
    await _maybeRefreshInsight();
  }

  void _subscribeToMeals() {
    final uid = _activeUid;
    if (uid == null) return;

    _mealsSub?.cancel();
    _isLoadingMeals = true;
    notifyListeners();

    _mealsSub = _mealRepo.watchMealsForDate(uid, _selectedDate).listen(
      (entries) {
        _meals = entries;
        _isLoadingMeals = false;
        notifyListeners();
        _maybeRefreshInsight();
      },
      onError: (_) {
        _isLoadingMeals = false;
        notifyListeners();
      },
    );
  }

  Future<void> _maybeRefreshInsight() async {
    final currentSummary = summary;
    final currentProfile = _profile;
    if (currentSummary == null || currentProfile == null) return;

    if (currentSummary.meals.isEmpty) {
      _aiInsight = null;
      _isLoadingInsight = false;
      notifyListeners();
      return;
    }

    final key =
        '${_selectedDate.toIso8601String()}_${currentSummary.meals.length}_${currentSummary.consumedCalories.round()}_$_languageCode';
    if (key == _lastInsightKey) return;
    _lastInsightKey = key;

    _isLoadingInsight = true;
    notifyListeners();

    final tip = await _mealRepo.fetchDailyInsight(
      summary: currentSummary,
      goal: currentProfile.selectedGoal,
      languageCode: _languageCode,
    );

    if (tip != null) {
      _aiInsight = tip;
    }
    _isLoadingInsight = false;
    notifyListeners();
  }

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  @override
  void dispose() {
    _mealsSub?.cancel();
    super.dispose();
  }
}
