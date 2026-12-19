import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../models/cached_food.dart';
import '../models/meal_entry.dart';
import '../models/user_profile.dart';

/// Stateless wrapper around Cloud Firestore with built-in offline persistence.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Explicitly configures Cloud Firestore offline persistence.
  void configurePersistence() {
    _firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  // ---------------------------------------------------------------------------
  // User Profile (`users/{uid}`)
  // ---------------------------------------------------------------------------

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(FirestorePaths.users).doc(uid);

  Future<UserProfile?> getUserProfile(String uid) async {
    final snap = await _userDoc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return UserProfile.fromFirestore(snap);
  }

  Stream<UserProfile?> watchUserProfile(String uid) {
    return _userDoc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return UserProfile.fromFirestore(snap);
    });
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _userDoc(profile.uid).set(
      profile.toFirestore(),
      SetOptions(merge: true),
    );
  }

  // ---------------------------------------------------------------------------
  // Meals (`users/{uid}/meals/{mealId}`)
  // ---------------------------------------------------------------------------

  CollectionReference<Map<String, dynamic>> _mealsCol(String uid) =>
      _userDoc(uid).collection(FirestorePaths.mealsSubcollection);

  Future<MealEntry> addMeal(String uid, MealEntry meal) async {
    final docRef = meal.id.isEmpty ? _mealsCol(uid).doc() : _mealsCol(uid).doc(meal.id);
    final toSave = meal.copyWith(id: docRef.id);
    await docRef.set(toSave.toFirestore());
    return toSave;
  }

  Future<void> updateMeal(String uid, MealEntry meal) async {
    await _mealsCol(uid).doc(meal.id).set(meal.toFirestore());
  }

  Future<void> deleteMeal(String uid, String mealId) async {
    await _mealsCol(uid).doc(mealId).delete();
  }

  Stream<List<MealEntry>> watchMealsInRange({
    required String uid,
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) {
    return _mealsCol(uid)
        .where(
          'dateTime',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startInclusive),
        )
        .where(
          'dateTime',
          isLessThan: Timestamp.fromDate(endExclusive),
        )
        .orderBy('dateTime', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map(MealEntry.fromFirestore).toList(),
        );
  }

  Future<List<MealEntry>> getMealsInRange({
    required String uid,
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final snap = await _mealsCol(uid)
        .where(
          'dateTime',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startInclusive),
        )
        .where(
          'dateTime',
          isLessThan: Timestamp.fromDate(endExclusive),
        )
        .orderBy('dateTime', descending: false)
        .get();
    return snap.docs.map(MealEntry.fromFirestore).toList();
  }

  // ---------------------------------------------------------------------------
  // Shared Food Cache (`foods_cache/{normalizedKey}`)
  // ---------------------------------------------------------------------------

  DocumentReference<Map<String, dynamic>> _foodCacheDoc(String normalizedKey) =>
      _firestore.collection(FirestorePaths.foodsCache).doc(normalizedKey);

  Future<CachedFood?> getCachedFood(String normalizedKey) async {
    if (normalizedKey.isEmpty) return null;
    final snap = await _foodCacheDoc(normalizedKey).get();
    if (!snap.exists || snap.data() == null) return null;
    return CachedFood.fromFirestore(snap);
  }

  Future<void> saveCachedFood(CachedFood food) async {
    if (food.normalizedKey.isEmpty) return;
    await _foodCacheDoc(food.normalizedKey).set(
      food.toFirestore(),
      SetOptions(merge: true),
    );
  }

  // ---------------------------------------------------------------------------
  // Per-User Daily AI Rate Limiting (`users/{uid}/ai_usage/{yyyy-MM-dd}`)
  // ---------------------------------------------------------------------------

  Future<int> getDailyAiRequestCount(String uid, DateTime date) async {
    final key = _dateKey(date);
    final snap = await _userDoc(uid)
        .collection(FirestorePaths.aiUsageSubcollection)
        .doc(key)
        .get();
    if (!snap.exists || snap.data() == null) return 0;
    return (snap.data()!['count'] as num?)?.toInt() ?? 0;
  }

  Future<void> incrementDailyAiRequestCount(String uid, DateTime date) async {
    final key = _dateKey(date);
    await _userDoc(uid)
        .collection(FirestorePaths.aiUsageSubcollection)
        .doc(key)
        .set(
      {
        'count': FieldValue.increment(1),
        'updatedAt': Timestamp.now(),
      },
      SetOptions(merge: true),
    );
  }

  String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
