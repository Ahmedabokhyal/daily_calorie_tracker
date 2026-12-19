import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';

import '../constants/app_constants.dart';

extension GenderL10n on Gender {
  String label(AppLocalizations l10n) {
    switch (this) {
      case Gender.male:
        return l10n.genderMale;
      case Gender.female:
        return l10n.genderFemale;
    }
  }
}

extension ActivityLevelL10n on ActivityLevel {
  String label(AppLocalizations l10n) {
    switch (this) {
      case ActivityLevel.sedentary:
        return l10n.activitySedentary;
      case ActivityLevel.lightlyActive:
        return l10n.activityLightlyActive;
      case ActivityLevel.moderatelyActive:
        return l10n.activityModeratelyActive;
      case ActivityLevel.veryActive:
        return l10n.activityVeryActive;
      case ActivityLevel.extraActive:
        return l10n.activityExtraActive;
    }
  }

  String description(AppLocalizations l10n) {
    switch (this) {
      case ActivityLevel.sedentary:
        return l10n.activitySedentaryDesc;
      case ActivityLevel.lightlyActive:
        return l10n.activityLightlyActiveDesc;
      case ActivityLevel.moderatelyActive:
        return l10n.activityModeratelyActiveDesc;
      case ActivityLevel.veryActive:
        return l10n.activityVeryActiveDesc;
      case ActivityLevel.extraActive:
        return l10n.activityExtraActiveDesc;
    }
  }
}

extension FitnessGoalL10n on FitnessGoal {
  String label(AppLocalizations l10n) {
    switch (this) {
      case FitnessGoal.weightLoss:
        return l10n.goalWeightLoss;
      case FitnessGoal.maintain:
        return l10n.goalMaintain;
      case FitnessGoal.muscleGain:
        return l10n.goalMuscleGain;
    }
  }

  String description(AppLocalizations l10n) {
    switch (this) {
      case FitnessGoal.weightLoss:
        return l10n.goalWeightLossDesc;
      case FitnessGoal.maintain:
        return l10n.goalMaintainDesc;
      case FitnessGoal.muscleGain:
        return l10n.goalMuscleGainDesc;
    }
  }
}

extension MealTypeL10n on MealType {
  String label(AppLocalizations l10n) {
    switch (this) {
      case MealType.breakfast:
        return l10n.mealTypeBreakfast;
      case MealType.lunch:
        return l10n.mealTypeLunch;
      case MealType.dinner:
        return l10n.mealTypeDinner;
      case MealType.snacks:
        return l10n.mealTypeSnacks;
    }
  }
}

extension FoodUnitL10n on FoodUnit {
  String label(AppLocalizations l10n) {
    switch (this) {
      case FoodUnit.g:
        return l10n.unitG;
      case FoodUnit.kg:
        return l10n.unitKg;
      case FoodUnit.ml:
        return l10n.unitMl;
      case FoodUnit.cup:
        return l10n.unitCup;
      case FoodUnit.slice:
        return l10n.unitSlice;
      case FoodUnit.piece:
        return l10n.unitPiece;
      case FoodUnit.tbsp:
        return l10n.unitTbsp;
      case FoodUnit.tsp:
        return l10n.unitTsp;
      case FoodUnit.serving:
        return l10n.unitServing;
    }
  }
}
