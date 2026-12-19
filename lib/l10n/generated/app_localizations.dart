import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Calorie & Nutrition Tracker'**
  String get appTitle;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @commonKcal.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get commonKcal;

  /// No description provided for @commonGrams.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get commonGrams;

  /// No description provided for @commonCm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get commonCm;

  /// No description provided for @commonKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get commonKg;

  /// No description provided for @commonPercent.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get commonPercent;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalytics;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get authWelcomeTitle;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to track your daily calories and macros'**
  String get authWelcomeSubtitle;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccountTitle;

  /// No description provided for @authCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start your personalized nutrition journey'**
  String get authCreateAccountSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignIn;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUp;

  /// No description provided for @authSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get authSignOut;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPasswordTitle;

  /// No description provided for @authResetPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a password reset link.'**
  String get authResetPasswordHint;

  /// No description provided for @authResetPasswordSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent. Check your inbox.'**
  String get authResetPasswordSent;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authOrDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOrDivider;

  /// No description provided for @authErrInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please try again.'**
  String get authErrInvalidCredentials;

  /// No description provided for @authErrEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get authErrEmailInUse;

  /// No description provided for @authErrWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authErrWeakPassword;

  /// No description provided for @authErrInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authErrInvalidEmail;

  /// No description provided for @authErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable. Please check your internet connection.'**
  String get authErrNetwork;

  /// No description provided for @authErrCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get authErrCancelled;

  /// No description provided for @authErrUnknown.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get authErrUnknown;

  /// No description provided for @valRequiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get valRequiredField;

  /// No description provided for @valInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get valInvalidNumber;

  /// No description provided for @valPositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Value must be greater than zero'**
  String get valPositiveNumber;

  /// No description provided for @valAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Age must be between 10 and 120'**
  String get valAgeRange;

  /// No description provided for @valHeightRange.
  ///
  /// In en, this message translates to:
  /// **'Height must be between 80 and 250 cm'**
  String get valHeightRange;

  /// No description provided for @valWeightRange.
  ///
  /// In en, this message translates to:
  /// **'Weight must be between 25 and 300 kg'**
  String get valWeightRange;

  /// No description provided for @valBodyFatRange.
  ///
  /// In en, this message translates to:
  /// **'Body fat must be between 3% and 70%'**
  String get valBodyFatRange;

  /// No description provided for @valMuscleMassRange.
  ///
  /// In en, this message translates to:
  /// **'Muscle mass must be between 5 and 120 kg'**
  String get valMuscleMassRange;

  /// No description provided for @valBmrRange.
  ///
  /// In en, this message translates to:
  /// **'BMR must be between 500 and 5000 kcal'**
  String get valBmrRange;

  /// No description provided for @valPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get valPasswordMismatch;

  /// No description provided for @valPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get valPasswordMinLength;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself to calculate your daily targets'**
  String get onboardingStep1Subtitle;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'InBody Measurements'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional body composition data for higher precision'**
  String get onboardingStep2Subtitle;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Your Fitness Goal'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Review our recommendation or choose your own goal'**
  String get onboardingStep3Subtitle;

  /// No description provided for @onboardingHasInBodyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you have an InBody (Body Composition) report?'**
  String get onboardingHasInBodyQuestion;

  /// No description provided for @onboardingInBodyNote.
  ///
  /// In en, this message translates to:
  /// **'All fields below are individually optional. You can add or update them anytime in Profile Settings.'**
  String get onboardingInBodyNote;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish Setup'**
  String get onboardingFinish;

  /// No description provided for @onboardingRecommendedBadge.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get onboardingRecommendedBadge;

  /// No description provided for @onboardingGoalReasonInBody.
  ///
  /// In en, this message translates to:
  /// **'Recommended based on your InBody body fat percentage ({value}%).'**
  String onboardingGoalReasonInBody(String value);

  /// No description provided for @onboardingGoalReasonBmi.
  ///
  /// In en, this message translates to:
  /// **'Recommended based on your calculated BMI ({value}).'**
  String onboardingGoalReasonBmi(String value);

  /// No description provided for @onboardingGoalOverrideNote.
  ///
  /// In en, this message translates to:
  /// **'You can freely choose a different goal below at any time.'**
  String get onboardingGoalOverrideNote;

  /// No description provided for @onboardingTargetsPreview.
  ///
  /// In en, this message translates to:
  /// **'Estimated Daily Targets'**
  String get onboardingTargetsPreview;

  /// No description provided for @onboardingBmrSourceInBody.
  ///
  /// In en, this message translates to:
  /// **'Using your InBody BMR'**
  String get onboardingBmrSourceInBody;

  /// No description provided for @onboardingBmrSourceMifflin.
  ///
  /// In en, this message translates to:
  /// **'Calculated via Mifflin-St Jeor'**
  String get onboardingBmrSourceMifflin;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fieldName;

  /// No description provided for @fieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get fieldGender;

  /// No description provided for @fieldAge.
  ///
  /// In en, this message translates to:
  /// **'Age (years)'**
  String get fieldAge;

  /// No description provided for @fieldHeight.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get fieldHeight;

  /// No description provided for @fieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get fieldWeight;

  /// No description provided for @fieldActivityLevel.
  ///
  /// In en, this message translates to:
  /// **'Activity Level'**
  String get fieldActivityLevel;

  /// No description provided for @fieldBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body Fat Percentage (%)'**
  String get fieldBodyFat;

  /// No description provided for @fieldMuscleMass.
  ///
  /// In en, this message translates to:
  /// **'Skeletal Muscle Mass (kg)'**
  String get fieldMuscleMass;

  /// No description provided for @fieldBmr.
  ///
  /// In en, this message translates to:
  /// **'Basal Metabolic Rate (BMR, kcal)'**
  String get fieldBmr;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @activitySedentary.
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get activitySedentary;

  /// No description provided for @activitySedentaryDesc.
  ///
  /// In en, this message translates to:
  /// **'Little or no exercise'**
  String get activitySedentaryDesc;

  /// No description provided for @activityLightlyActive.
  ///
  /// In en, this message translates to:
  /// **'Lightly Active'**
  String get activityLightlyActive;

  /// No description provided for @activityLightlyActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Light exercise 1–3 days/week'**
  String get activityLightlyActiveDesc;

  /// No description provided for @activityModeratelyActive.
  ///
  /// In en, this message translates to:
  /// **'Moderately Active'**
  String get activityModeratelyActive;

  /// No description provided for @activityModeratelyActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Moderate exercise 3–5 days/week'**
  String get activityModeratelyActiveDesc;

  /// No description provided for @activityVeryActive.
  ///
  /// In en, this message translates to:
  /// **'Very Active'**
  String get activityVeryActive;

  /// No description provided for @activityVeryActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Hard exercise 6–7 days/week'**
  String get activityVeryActiveDesc;

  /// No description provided for @activityExtraActive.
  ///
  /// In en, this message translates to:
  /// **'Extra Active'**
  String get activityExtraActive;

  /// No description provided for @activityExtraActiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Very hard physical work or 2x training'**
  String get activityExtraActiveDesc;

  /// No description provided for @goalWeightLoss.
  ///
  /// In en, this message translates to:
  /// **'Weight Loss'**
  String get goalWeightLoss;

  /// No description provided for @goalWeightLossDesc.
  ///
  /// In en, this message translates to:
  /// **'Calorie deficit to reduce body fat steadily'**
  String get goalWeightLossDesc;

  /// No description provided for @goalMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain Weight'**
  String get goalMaintain;

  /// No description provided for @goalMaintainDesc.
  ///
  /// In en, this message translates to:
  /// **'Balanced calories to keep your current weight'**
  String get goalMaintainDesc;

  /// No description provided for @goalMuscleGain.
  ///
  /// In en, this message translates to:
  /// **'Muscle Gain'**
  String get goalMuscleGain;

  /// No description provided for @goalMuscleGainDesc.
  ///
  /// In en, this message translates to:
  /// **'Controlled surplus with high protein to build muscle'**
  String get goalMuscleGainDesc;

  /// No description provided for @macroCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get macroCalories;

  /// No description provided for @macroProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get macroProtein;

  /// No description provided for @macroCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get macroCarbs;

  /// No description provided for @macroFats.
  ///
  /// In en, this message translates to:
  /// **'Fats'**
  String get macroFats;

  /// No description provided for @macroBmr.
  ///
  /// In en, this message translates to:
  /// **'BMR'**
  String get macroBmr;

  /// No description provided for @macroTdee.
  ///
  /// In en, this message translates to:
  /// **'TDEE'**
  String get macroTdee;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get dashboardQuickActions;

  /// No description provided for @actionScanMeal.
  ///
  /// In en, this message translates to:
  /// **'Scan Meal'**
  String get actionScanMeal;

  /// No description provided for @actionScanMealSub.
  ///
  /// In en, this message translates to:
  /// **'AI Photo'**
  String get actionScanMealSub;

  /// No description provided for @actionBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get actionBarcode;

  /// No description provided for @actionBarcodeSub.
  ///
  /// In en, this message translates to:
  /// **'Packaged'**
  String get actionBarcodeSub;

  /// No description provided for @actionAddManual.
  ///
  /// In en, this message translates to:
  /// **'Add Manual'**
  String get actionAddManual;

  /// No description provided for @actionAddManualSub.
  ///
  /// In en, this message translates to:
  /// **'Meal + Unit'**
  String get actionAddManualSub;

  /// No description provided for @dashboardAiInsightTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Daily Insight'**
  String get dashboardAiInsightTitle;

  /// No description provided for @dashboardAiInsightLoading.
  ///
  /// In en, this message translates to:
  /// **'Analyzing today\'s intake...'**
  String get dashboardAiInsightLoading;

  /// No description provided for @dashboardAiInsightEmpty.
  ///
  /// In en, this message translates to:
  /// **'Log your first meal today to receive personalized nutrition tips.'**
  String get dashboardAiInsightEmpty;

  /// No description provided for @dashboardRemainingKcal.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal remaining'**
  String dashboardRemainingKcal(String value);

  /// No description provided for @dashboardOverTargetKcal.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal over target'**
  String dashboardOverTargetKcal(String value);

  /// No description provided for @dashboardMacroOver.
  ///
  /// In en, this message translates to:
  /// **'+{value}g over'**
  String dashboardMacroOver(String value);

  /// No description provided for @dashboardOfTarget.
  ///
  /// In en, this message translates to:
  /// **'of {target}'**
  String dashboardOfTarget(String target);

  /// No description provided for @dashboardNoMealsDay.
  ///
  /// In en, this message translates to:
  /// **'No meals logged for this day yet.'**
  String get dashboardNoMealsDay;

  /// No description provided for @dashboardMealSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved \"{name}\" ({calories} kcal)'**
  String dashboardMealSaved(String name, String calories);

  /// No description provided for @dashboardMealDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\"'**
  String dashboardMealDeleted(String name);

  /// No description provided for @dashboardMealUndone.
  ///
  /// In en, this message translates to:
  /// **'Meal action undone'**
  String get dashboardMealUndone;

  /// No description provided for @mealTypeBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealTypeBreakfast;

  /// No description provided for @mealTypeLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealTypeLunch;

  /// No description provided for @mealTypeDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealTypeDinner;

  /// No description provided for @mealTypeSnacks.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get mealTypeSnacks;

  /// No description provided for @unitG.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get unitG;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitMl.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// No description provided for @unitCup.
  ///
  /// In en, this message translates to:
  /// **'cup'**
  String get unitCup;

  /// No description provided for @unitSlice.
  ///
  /// In en, this message translates to:
  /// **'slice'**
  String get unitSlice;

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get unitPiece;

  /// No description provided for @unitTbsp.
  ///
  /// In en, this message translates to:
  /// **'tbsp'**
  String get unitTbsp;

  /// No description provided for @unitTsp.
  ///
  /// In en, this message translates to:
  /// **'tsp'**
  String get unitTsp;

  /// No description provided for @unitServing.
  ///
  /// In en, this message translates to:
  /// **'serving'**
  String get unitServing;

  /// No description provided for @logManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Meal Manually'**
  String get logManualTitle;

  /// No description provided for @logManualFoodLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal / Food Name or Description'**
  String get logManualFoodLabel;

  /// No description provided for @logManualFoodHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., grilled chicken breast, boiled eggs'**
  String get logManualFoodHint;

  /// No description provided for @logManualQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get logManualQuantity;

  /// No description provided for @logManualUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get logManualUnit;

  /// No description provided for @logManualMealType.
  ///
  /// In en, this message translates to:
  /// **'Meal Type'**
  String get logManualMealType;

  /// No description provided for @logManualDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get logManualDateTime;

  /// No description provided for @logManualEstimateAndSave.
  ///
  /// In en, this message translates to:
  /// **'Estimate & Save Meal'**
  String get logManualEstimateAndSave;

  /// No description provided for @logManualFallbackToggle.
  ///
  /// In en, this message translates to:
  /// **'Enter nutrition values manually instead'**
  String get logManualFallbackToggle;

  /// No description provided for @logManualSaveDirect.
  ///
  /// In en, this message translates to:
  /// **'Save Meal'**
  String get logManualSaveDirect;

  /// No description provided for @logManualFallbackBanner.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t fetch automatic nutrition data. Enter the values manually below to save.'**
  String get logManualFallbackBanner;

  /// No description provided for @logManualWeightGrams.
  ///
  /// In en, this message translates to:
  /// **'Estimated Weight (g)'**
  String get logManualWeightGrams;

  /// No description provided for @scanMealTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Meal (AI Photo)'**
  String get scanMealTitle;

  /// No description provided for @scanMealSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of your plate or pick one from your gallery. AI will identify items, estimate portions, and save automatically.'**
  String get scanMealSubtitle;

  /// No description provided for @scanMealCamera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get scanMealCamera;

  /// No description provided for @scanMealGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get scanMealGallery;

  /// No description provided for @scanMealAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your meal with AI...'**
  String get scanMealAnalyzing;

  /// No description provided for @scanMealAiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI estimates are approximate and can be adjusted anytime by tapping the saved meal.'**
  String get scanMealAiDisclaimer;

  /// No description provided for @barcodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get barcodeTitle;

  /// No description provided for @barcodeInstruction.
  ///
  /// In en, this message translates to:
  /// **'Align the product barcode inside the frame'**
  String get barcodeInstruction;

  /// No description provided for @barcodeSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking up product nutrition...'**
  String get barcodeSearching;

  /// No description provided for @barcodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found or offline. Opening manual entry.'**
  String get barcodeNotFound;

  /// No description provided for @barcodePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to scan barcodes.'**
  String get barcodePermissionDenied;

  /// No description provided for @barcodeManualFallback.
  ///
  /// In en, this message translates to:
  /// **'Enter Manually'**
  String get barcodeManualFallback;

  /// No description provided for @editMealTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Meal'**
  String get editMealTitle;

  /// No description provided for @editMealAiBadge.
  ///
  /// In en, this message translates to:
  /// **'AI Estimated'**
  String get editMealAiBadge;

  /// No description provided for @editMealAiBanner.
  ///
  /// In en, this message translates to:
  /// **'These values were originally estimated by AI. Feel free to adjust them.'**
  String get editMealAiBanner;

  /// No description provided for @editMealAutoScaleHint.
  ///
  /// In en, this message translates to:
  /// **'Changing weight or quantity automatically recalculates macros based on per-100g data.'**
  String get editMealAutoScaleHint;

  /// No description provided for @editMealDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Meal?'**
  String get editMealDeleteConfirmTitle;

  /// No description provided for @editMealDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This meal will be removed from your daily log.'**
  String get editMealDeleteConfirmBody;

  /// No description provided for @editMealUpdated.
  ///
  /// In en, this message translates to:
  /// **'Meal updated successfully'**
  String get editMealUpdated;

  /// No description provided for @errAiTimeout.
  ///
  /// In en, this message translates to:
  /// **'AI request timed out. Please enter the meal manually.'**
  String get errAiTimeout;

  /// No description provided for @errAiRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily AI limit reached ({limit}/day). You can still log cached or manual meals.'**
  String errAiRateLimit(int limit);

  /// No description provided for @errAiFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not estimate nutrition right now. Switching to manual entry.'**
  String get errAiFailed;

  /// No description provided for @errOfflineFallback.
  ///
  /// In en, this message translates to:
  /// **'You appear to be offline. You can enter nutrition values manually.'**
  String get errOfflineFallback;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errGeneric;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics & Progress'**
  String get analyticsTitle;

  /// No description provided for @analyticsWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get analyticsWeekly;

  /// No description provided for @analyticsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get analyticsMonthly;

  /// No description provided for @analyticsPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous Month'**
  String get analyticsPrevMonth;

  /// No description provided for @analyticsNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next Month'**
  String get analyticsNextMonth;

  /// No description provided for @analyticsCalorieChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Calories vs Daily Target'**
  String get analyticsCalorieChartTitle;

  /// No description provided for @analyticsMacroChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Macronutrient Distribution'**
  String get analyticsMacroChartTitle;

  /// No description provided for @analyticsWeeklySummary.
  ///
  /// In en, this message translates to:
  /// **'Weekly Summary'**
  String get analyticsWeeklySummary;

  /// No description provided for @analyticsMonthlySummary.
  ///
  /// In en, this message translates to:
  /// **'Monthly Summary'**
  String get analyticsMonthlySummary;

  /// No description provided for @analyticsWeeklyBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Weekly Breakdown'**
  String get analyticsWeeklyBreakdown;

  /// No description provided for @analyticsWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Week {number}'**
  String analyticsWeekLabel(int number);

  /// No description provided for @analyticsTotalMeals.
  ///
  /// In en, this message translates to:
  /// **'Total Meals Logged'**
  String get analyticsTotalMeals;

  /// No description provided for @analyticsAvgDailyCalories.
  ///
  /// In en, this message translates to:
  /// **'Avg Daily Calories'**
  String get analyticsAvgDailyCalories;

  /// No description provided for @analyticsLoggedDays.
  ///
  /// In en, this message translates to:
  /// **'Logged Days'**
  String get analyticsLoggedDays;

  /// No description provided for @analyticsDailyTarget.
  ///
  /// In en, this message translates to:
  /// **'Daily Target'**
  String get analyticsDailyTarget;

  /// No description provided for @analyticsNoData.
  ///
  /// In en, this message translates to:
  /// **'No meals logged in this period yet.'**
  String get analyticsNoData;

  /// No description provided for @analyticsUnloggedGapNote.
  ///
  /// In en, this message translates to:
  /// **'Days without logged meals are excluded from the daily average.'**
  String get analyticsUnloggedGapNote;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Settings'**
  String get profileTitle;

  /// No description provided for @profileBodyStats.
  ///
  /// In en, this message translates to:
  /// **'Body Measurements'**
  String get profileBodyStats;

  /// No description provided for @profileInBodySection.
  ///
  /// In en, this message translates to:
  /// **'InBody Measurements (Optional)'**
  String get profileInBodySection;

  /// No description provided for @profileGoalSection.
  ///
  /// In en, this message translates to:
  /// **'Fitness Goal & Targets'**
  String get profileGoalSection;

  /// No description provided for @profileAppSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get profileAppSettings;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileTheme;

  /// No description provided for @profileThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get profileThemeSystem;

  /// No description provided for @profileThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profileThemeDark;

  /// No description provided for @profileLangEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileLangEnglish;

  /// No description provided for @profileLangArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get profileLangArabic;

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Profile Changes'**
  String get profileSaveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile and daily targets updated'**
  String get profileUpdated;

  /// No description provided for @profileGoalRecalculatedNotice.
  ///
  /// In en, this message translates to:
  /// **'Recommended goal updated to {goal} based on your new measurements. Your selected goal remains unchanged unless you pick it.'**
  String profileGoalRecalculatedNotice(String goal);

  /// No description provided for @profileClearInBody.
  ///
  /// In en, this message translates to:
  /// **'Clear InBody Data'**
  String get profileClearInBody;

  /// No description provided for @profileSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get profileSignOutConfirm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
