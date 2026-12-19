import 'package:flutter/foundation.dart';

import '../../../../data/models/analytics_summary.dart';
import '../../../../data/models/user_profile.dart';
import '../../../../data/repositories/meal_repository.dart';

enum AnalyticsPeriod { weekly, monthly }

/// ViewModel managing Weekly & Monthly analytics fetched from Cloud Firestore.
/// Preserves `null` for unlogged days and averages ONLY across logged days.
class AnalyticsViewModel extends ChangeNotifier {
  AnalyticsViewModel(this._mealRepo);

  final MealRepository _mealRepo;

  String? _uid;
  UserProfile? _profile;

  AnalyticsPeriod _period = AnalyticsPeriod.weekly;
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  AnalyticsSummary? _summary;
  bool _isLoading = false;
  String? _errorMessage;

  AnalyticsPeriod get period => _period;
  DateTime get selectedMonth => _selectedMonth;
  AnalyticsSummary? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get canGoNextMonth {
    final now = DateTime.now();
    return _selectedMonth.year < now.year ||
        (_selectedMonth.year == now.year && _selectedMonth.month < now.month);
  }

  void syncUser({
    required String? uid,
    required UserProfile? profile,
  }) {
    final changed = _uid != uid ||
        _profile?.dailyCalorieTarget != profile?.dailyCalorieTarget;
    _uid = uid;
    _profile = profile;

    if (uid == null || profile == null) {
      _summary = null;
      notifyListeners();
      return;
    }

    if (changed || _summary == null) {
      load();
    }
  }

  void setPeriod(AnalyticsPeriod value) {
    if (_period == value) return;
    _period = value;
    load();
  }

  void previousMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    load();
  }

  void nextMonth() {
    if (!canGoNextMonth) return;
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    load();
  }

  Future<void> load() async {
    final uid = _uid;
    final profile = _profile;
    if (uid == null || profile == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final DateTime start;
      final DateTime end;

      if (_period == AnalyticsPeriod.weekly) {
        end = DateTime(now.year, now.month, now.day);
        start = end.subtract(const Duration(days: 6));
      } else {
        start = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
        final lastDayOfMonth =
            DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
        end = lastDayOfMonth;
      }

      final meals = await _mealRepo.getMealsForDateRange(
        uid: uid,
        startDate: start,
        endDateInclusive: end,
      );

      _summary = AnalyticsSummary.compute(
        startDate: start,
        endDate: end,
        meals: meals,
        dailyCalorieTarget: profile.dailyCalorieTarget,
        includeWeeklyBreakdown: _period == AnalyticsPeriod.monthly,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
