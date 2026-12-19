# Daily Calorie & Nutrition Tracker (Flutter)

A bilingual (**English LTR / Arabic RTL**) Flutter mobile app for tracking daily calories, macronutrients, and fitness goals (**Weight Loss**, **Maintain Weight**, **Muscle Gain**), built with **Feature-First MVVM**, **Firebase Authentication**, **Cloud Firestore** (with offline persistence), **Firebase AI Logic (Gemini)**, **Open Food Facts**, and **fl_chart**.

## Architecture (`View → ViewModel → Repository → Service`)
- `lib/core/` — Constants, `NutritionCalculator` (Mifflin-St Jeor, InBody BMR override, BF%/BMI goal recommendation, food key normalization, live weight scaling), Material 3 Light/Dark theme (`Cairo` for AR, `Inter` for EN), `LocaleProvider`, and `AppRouter` (`go_router`).
- `lib/data/` — Immutable models (`UserProfile`, `MealEntry`, `CachedFood`, `DailySummary`, `AnalyticsSummary`), stateless services (`AuthService`, `FirestoreService`, `AiNutritionService`, `BarcodeFoodService`, `PreferencesService`), and repositories (`AuthRepository`, `ProfileRepository`, `MealRepository` with **Cloud Cache-Aside** flow).
- `lib/ui/` — Feature-First screens & `ChangeNotifier` ViewModels (`auth`, `onboarding`, `dashboard`, `log_meal`, `analytics`, `profile`) plus shared widgets (`CalorieRing`, `MacroProgressBar`, `QuickActionCard`, `MealCard`, `MainShell`).
- `lib/l10n/` — Full EN/AR localization (`app_en.arb`, `app_ar.arb`).
- `firestore.rules` — Owner-scoped security rules for `users/{uid}` and `meals`, plus authenticated read/create/update access for shared `foods_cache`.

---

## Setup & Running Locally

> **Note:** Native platform folders (`android/`, `ios/`) and Firebase config (`lib/firebase_options.dart`) should be initialized with your local Flutter & FlutterFire CLI.

1. **Generate platform runners** (if not already present):
   ```bash
   flutter create --platforms=android,ios .
   ```
2. **Install dependencies & generate localization classes:**
   ```bash
   flutter pub get
   flutter gen-l10n
   ```
3. **Connect your Firebase project** (enables Firebase Auth, Cloud Firestore, and Firebase AI Logic):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
4. **In Firebase Console:**
   - Enable **Email/Password** and **Google** providers in **Firebase Authentication**.
   - Create a **Cloud Firestore** database and deploy `firestore.rules`:
     ```bash
     firebase deploy --only firestore:rules
     ```
   - Enable **Firebase AI Logic (Gemini Developer API)** for your Firebase project so `firebase_ai` works without storing any API keys in client code.
5. **Android / iOS Permissions:**
   - **Android (`android/app/src/main/AndroidManifest.xml`):** Add `<uses-permission android:name="android.permission.CAMERA"/>` and `<uses-permission android:name="android.permission.INTERNET"/>`.
   - **iOS (`ios/Runner/Info.plist`):** Add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`.
6. **Run tests & launch:**
   ```bash
   flutter test
   flutter run
   ```
