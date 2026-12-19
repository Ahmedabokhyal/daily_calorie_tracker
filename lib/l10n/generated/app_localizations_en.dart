// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Calorie & Nutrition Tracker';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonRequired => 'Required';

  @override
  String get commonKcal => 'kcal';

  @override
  String get commonGrams => 'g';

  @override
  String get commonCm => 'cm';

  @override
  String get commonKg => 'kg';

  @override
  String get commonPercent => '%';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navProfile => 'Profile';

  @override
  String get authWelcomeTitle => 'Welcome Back';

  @override
  String get authWelcomeSubtitle =>
      'Sign in to track your daily calories and macros';

  @override
  String get authCreateAccountTitle => 'Create Account';

  @override
  String get authCreateAccountSubtitle =>
      'Start your personalized nutrition journey';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm Password';

  @override
  String get authSignIn => 'Sign In';

  @override
  String get authSignUp => 'Sign Up';

  @override
  String get authSignOut => 'Sign Out';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authForgotPassword => 'Forgot Password?';

  @override
  String get authResetPasswordTitle => 'Reset Password';

  @override
  String get authResetPasswordHint =>
      'Enter your email to receive a password reset link.';

  @override
  String get authResetPasswordSent =>
      'Password reset email sent. Check your inbox.';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authOrDivider => 'or';

  @override
  String get authErrInvalidCredentials =>
      'Invalid email or password. Please try again.';

  @override
  String get authErrEmailInUse => 'An account with this email already exists.';

  @override
  String get authErrWeakPassword => 'Password must be at least 6 characters.';

  @override
  String get authErrInvalidEmail => 'Please enter a valid email address.';

  @override
  String get authErrNetwork =>
      'Network unavailable. Please check your internet connection.';

  @override
  String get authErrCancelled => 'Sign-in was cancelled.';

  @override
  String get authErrUnknown => 'Authentication failed. Please try again.';

  @override
  String get valRequiredField => 'This field is required';

  @override
  String get valInvalidNumber => 'Enter a valid number';

  @override
  String get valPositiveNumber => 'Value must be greater than zero';

  @override
  String get valAgeRange => 'Age must be between 10 and 120';

  @override
  String get valHeightRange => 'Height must be between 80 and 250 cm';

  @override
  String get valWeightRange => 'Weight must be between 25 and 300 kg';

  @override
  String get valBodyFatRange => 'Body fat must be between 3% and 70%';

  @override
  String get valMuscleMassRange => 'Muscle mass must be between 5 and 120 kg';

  @override
  String get valBmrRange => 'BMR must be between 500 and 5000 kcal';

  @override
  String get valPasswordMismatch => 'Passwords do not match';

  @override
  String get valPasswordMinLength => 'Password must be at least 6 characters';

  @override
  String get onboardingStep1Title => 'Basic Information';

  @override
  String get onboardingStep1Subtitle =>
      'Tell us about yourself to calculate your daily targets';

  @override
  String get onboardingStep2Title => 'InBody Measurements';

  @override
  String get onboardingStep2Subtitle =>
      'Optional body composition data for higher precision';

  @override
  String get onboardingStep3Title => 'Your Fitness Goal';

  @override
  String get onboardingStep3Subtitle =>
      'Review our recommendation or choose your own goal';

  @override
  String get onboardingHasInBodyQuestion =>
      'Do you have an InBody (Body Composition) report?';

  @override
  String get onboardingInBodyNote =>
      'All fields below are individually optional. You can add or update them anytime in Profile Settings.';

  @override
  String get onboardingFinish => 'Finish Setup';

  @override
  String get onboardingRecommendedBadge => 'Recommended for you';

  @override
  String onboardingGoalReasonInBody(String value) {
    return 'Recommended based on your InBody body fat percentage ($value%).';
  }

  @override
  String onboardingGoalReasonBmi(String value) {
    return 'Recommended based on your calculated BMI ($value).';
  }

  @override
  String get onboardingGoalOverrideNote =>
      'You can freely choose a different goal below at any time.';

  @override
  String get onboardingTargetsPreview => 'Estimated Daily Targets';

  @override
  String get onboardingBmrSourceInBody => 'Using your InBody BMR';

  @override
  String get onboardingBmrSourceMifflin => 'Calculated via Mifflin-St Jeor';

  @override
  String get fieldName => 'Full Name';

  @override
  String get fieldGender => 'Gender';

  @override
  String get fieldAge => 'Age (years)';

  @override
  String get fieldHeight => 'Height (cm)';

  @override
  String get fieldWeight => 'Weight (kg)';

  @override
  String get fieldActivityLevel => 'Activity Level';

  @override
  String get fieldBodyFat => 'Body Fat Percentage (%)';

  @override
  String get fieldMuscleMass => 'Skeletal Muscle Mass (kg)';

  @override
  String get fieldBmr => 'Basal Metabolic Rate (BMR, kcal)';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get activitySedentary => 'Sedentary';

  @override
  String get activitySedentaryDesc => 'Little or no exercise';

  @override
  String get activityLightlyActive => 'Lightly Active';

  @override
  String get activityLightlyActiveDesc => 'Light exercise 1–3 days/week';

  @override
  String get activityModeratelyActive => 'Moderately Active';

  @override
  String get activityModeratelyActiveDesc => 'Moderate exercise 3–5 days/week';

  @override
  String get activityVeryActive => 'Very Active';

  @override
  String get activityVeryActiveDesc => 'Hard exercise 6–7 days/week';

  @override
  String get activityExtraActive => 'Extra Active';

  @override
  String get activityExtraActiveDesc =>
      'Very hard physical work or 2x training';

  @override
  String get goalWeightLoss => 'Weight Loss';

  @override
  String get goalWeightLossDesc =>
      'Calorie deficit to reduce body fat steadily';

  @override
  String get goalMaintain => 'Maintain Weight';

  @override
  String get goalMaintainDesc =>
      'Balanced calories to keep your current weight';

  @override
  String get goalMuscleGain => 'Muscle Gain';

  @override
  String get goalMuscleGainDesc =>
      'Controlled surplus with high protein to build muscle';

  @override
  String get macroCalories => 'Calories';

  @override
  String get macroProtein => 'Protein';

  @override
  String get macroCarbs => 'Carbs';

  @override
  String get macroFats => 'Fats';

  @override
  String get macroBmr => 'BMR';

  @override
  String get macroTdee => 'TDEE';

  @override
  String get dashboardQuickActions => 'Quick Actions';

  @override
  String get actionScanMeal => 'Scan Meal';

  @override
  String get actionScanMealSub => 'AI Photo';

  @override
  String get actionBarcode => 'Barcode';

  @override
  String get actionBarcodeSub => 'Packaged';

  @override
  String get actionAddManual => 'Add Manual';

  @override
  String get actionAddManualSub => 'Meal + Unit';

  @override
  String get dashboardAiInsightTitle => 'AI Daily Insight';

  @override
  String get dashboardAiInsightLoading => 'Analyzing today\'s intake...';

  @override
  String get dashboardAiInsightEmpty =>
      'Log your first meal today to receive personalized nutrition tips.';

  @override
  String dashboardRemainingKcal(String value) {
    return '$value kcal remaining';
  }

  @override
  String dashboardOverTargetKcal(String value) {
    return '$value kcal over target';
  }

  @override
  String dashboardMacroOver(String value) {
    return '+${value}g over';
  }

  @override
  String dashboardOfTarget(String target) {
    return 'of $target';
  }

  @override
  String get dashboardNoMealsDay => 'No meals logged for this day yet.';

  @override
  String dashboardMealSaved(String name, String calories) {
    return 'Saved \"$name\" ($calories kcal)';
  }

  @override
  String dashboardMealDeleted(String name) {
    return 'Deleted \"$name\"';
  }

  @override
  String get dashboardMealUndone => 'Meal action undone';

  @override
  String get mealTypeBreakfast => 'Breakfast';

  @override
  String get mealTypeLunch => 'Lunch';

  @override
  String get mealTypeDinner => 'Dinner';

  @override
  String get mealTypeSnacks => 'Snacks';

  @override
  String get unitG => 'g';

  @override
  String get unitKg => 'kg';

  @override
  String get unitMl => 'ml';

  @override
  String get unitCup => 'cup';

  @override
  String get unitSlice => 'slice';

  @override
  String get unitPiece => 'piece';

  @override
  String get unitTbsp => 'tbsp';

  @override
  String get unitTsp => 'tsp';

  @override
  String get unitServing => 'serving';

  @override
  String get logManualTitle => 'Add Meal Manually';

  @override
  String get logManualFoodLabel => 'Meal / Food Name or Description';

  @override
  String get logManualFoodHint => 'e.g., grilled chicken breast, boiled eggs';

  @override
  String get logManualQuantity => 'Quantity';

  @override
  String get logManualUnit => 'Unit';

  @override
  String get logManualMealType => 'Meal Type';

  @override
  String get logManualDateTime => 'Date & Time';

  @override
  String get logManualEstimateAndSave => 'Estimate & Save Meal';

  @override
  String get logManualFallbackToggle =>
      'Enter nutrition values manually instead';

  @override
  String get logManualSaveDirect => 'Save Meal';

  @override
  String get logManualFallbackBanner =>
      'Couldn\'t fetch automatic nutrition data. Enter the values manually below to save.';

  @override
  String get logManualWeightGrams => 'Estimated Weight (g)';

  @override
  String get scanMealTitle => 'Scan Meal (AI Photo)';

  @override
  String get scanMealSubtitle =>
      'Take a clear photo of your plate or pick one from your gallery. AI will identify items, estimate portions, and save automatically.';

  @override
  String get scanMealCamera => 'Take Photo';

  @override
  String get scanMealGallery => 'Choose from Gallery';

  @override
  String get scanMealAnalyzing => 'Analyzing your meal with AI...';

  @override
  String get scanMealAiDisclaimer =>
      'AI estimates are approximate and can be adjusted anytime by tapping the saved meal.';

  @override
  String get barcodeTitle => 'Scan Barcode';

  @override
  String get barcodeInstruction => 'Align the product barcode inside the frame';

  @override
  String get barcodeSearching => 'Looking up product nutrition...';

  @override
  String get barcodeNotFound =>
      'Product not found or offline. Opening manual entry.';

  @override
  String get barcodePermissionDenied =>
      'Camera permission is required to scan barcodes.';

  @override
  String get barcodeManualFallback => 'Enter Manually';

  @override
  String get editMealTitle => 'Edit Meal';

  @override
  String get editMealAiBadge => 'AI Estimated';

  @override
  String get editMealAiBanner =>
      'These values were originally estimated by AI. Feel free to adjust them.';

  @override
  String get editMealAutoScaleHint =>
      'Changing weight or quantity automatically recalculates macros based on per-100g data.';

  @override
  String get editMealDeleteConfirmTitle => 'Delete Meal?';

  @override
  String get editMealDeleteConfirmBody =>
      'This meal will be removed from your daily log.';

  @override
  String get editMealUpdated => 'Meal updated successfully';

  @override
  String get errAiTimeout =>
      'AI request timed out. Please enter the meal manually.';

  @override
  String errAiRateLimit(int limit) {
    return 'Daily AI limit reached ($limit/day). You can still log cached or manual meals.';
  }

  @override
  String get errAiFailed =>
      'Could not estimate nutrition right now. Switching to manual entry.';

  @override
  String get errOfflineFallback =>
      'You appear to be offline. You can enter nutrition values manually.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get analyticsTitle => 'Analytics & Progress';

  @override
  String get analyticsWeekly => 'Weekly';

  @override
  String get analyticsMonthly => 'Monthly';

  @override
  String get analyticsPrevMonth => 'Previous Month';

  @override
  String get analyticsNextMonth => 'Next Month';

  @override
  String get analyticsCalorieChartTitle => 'Calories vs Daily Target';

  @override
  String get analyticsMacroChartTitle => 'Macronutrient Distribution';

  @override
  String get analyticsWeeklySummary => 'Weekly Summary';

  @override
  String get analyticsMonthlySummary => 'Monthly Summary';

  @override
  String get analyticsWeeklyBreakdown => 'Weekly Breakdown';

  @override
  String analyticsWeekLabel(int number) {
    return 'Week $number';
  }

  @override
  String get analyticsTotalMeals => 'Total Meals Logged';

  @override
  String get analyticsAvgDailyCalories => 'Avg Daily Calories';

  @override
  String get analyticsLoggedDays => 'Logged Days';

  @override
  String get analyticsDailyTarget => 'Daily Target';

  @override
  String get analyticsNoData => 'No meals logged in this period yet.';

  @override
  String get analyticsUnloggedGapNote =>
      'Days without logged meals are excluded from the daily average.';

  @override
  String get profileTitle => 'Profile & Settings';

  @override
  String get profileBodyStats => 'Body Measurements';

  @override
  String get profileInBodySection => 'InBody Measurements (Optional)';

  @override
  String get profileGoalSection => 'Fitness Goal & Targets';

  @override
  String get profileAppSettings => 'App Settings';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileTheme => 'Appearance';

  @override
  String get profileThemeSystem => 'System';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profileLangEnglish => 'English';

  @override
  String get profileLangArabic => 'العربية';

  @override
  String get profileSaveChanges => 'Save Profile Changes';

  @override
  String get profileUpdated => 'Profile and daily targets updated';

  @override
  String profileGoalRecalculatedNotice(String goal) {
    return 'Recommended goal updated to $goal based on your new measurements. Your selected goal remains unchanged unless you pick it.';
  }

  @override
  String get profileClearInBody => 'Clear InBody Data';

  @override
  String get profileSignOutConfirm => 'Are you sure you want to sign out?';
}
