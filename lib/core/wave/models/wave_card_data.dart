import 'package:flutter/material.dart';

import 'package:floww/core/nutrition/models/food_catalog.dart';
import 'package:floww/core/nutrition/models/food_model.dart';
import 'package:floww/config/constants/app_icons.dart';

class WaveDailyBrief {
  const WaveDailyBrief({
    required this.greeting,
    required this.userName,
    required this.flowScore,
    required this.modeLabel,
    required this.workoutTitle,
    required this.workoutDetail,
    required this.calories,
    required this.proteinDetail,
    required this.focusItems,
  });

  final String greeting;
  final String userName;
  final int flowScore;
  final String modeLabel;
  final String workoutTitle;
  final String workoutDetail;
  final int calories;
  final String proteinDetail;
  final List<String> focusItems;
}

enum WavePlanAction {
  startWorkout,
  resumeWorkout,
  viewWorkoutSummary,
  logMeal,
  viewMeals,
  logWater,
  viewWater,
}

enum WaveConfirmationAction {
  openWorkout,
  openMemory,
  openPlan,
  undo,
  navigate,
  upgrade,
}

enum WaveConfirmationTone { success, water, memory, warning, premium }

class WavePlanItem {
  const WavePlanItem({
    required this.icon,
    required this.label,
    required this.title,
    required this.detail,
    required this.actionLabel,
    required this.action,
    this.sessionId,
  });

  final IconData icon;
  final String label;
  final String title;
  final String detail;
  final String actionLabel;
  final WavePlanAction action;
  final String? sessionId;
}

class WaveInjurySwap {
  const WaveInjurySwap({
    required this.title,
    required this.removing,
    required this.adding,
    required this.rationale,
    this.removingEntryId,
    this.addingExerciseId,
  });

  final String title;
  final String removing;
  final String adding;
  final String rationale;
  final String? removingEntryId;
  final String? addingExerciseId;
}

class WaveScoreFactor {
  const WaveScoreFactor({
    required this.icon,
    required this.label,
    required this.value,
  });

  static const int _lowBelow = 60;
  static const String noDataLabel = 'No data';

  final IconData icon;
  final String label;
  final int? value;

  bool get hasData => value != null;

  bool get isLow => value != null && value! < _lowBelow;

  double get fraction => (value ?? 0) / 100;

  String get valueLabel => value?.toString() ?? noDataLabel;
}

class WaveScoreReport {
  const WaveScoreReport({
    required this.score,
    required this.potentialLabel,
    required this.pointsLeft,
    required this.factors,
  });

  final int score;
  final String potentialLabel;
  final int pointsLeft;
  final List<WaveScoreFactor> factors;

  int get lowFactorCount => factors.where((factor) => factor.isLow).length;

  String get summary {
    final low = lowFactorCount;
    if (low == 1) return '1 factor pulling your score down';
    if (low > 1) return '$low factors pulling your score down';
    if (pointsLeft > 0) return 'No major drags · $pointsLeft pts left today';
    return 'Nothing pulling your score down';
  }
}

enum WaveFeeling {
  great,
  normal,
  fatigued,
  sore;

  IconData get icon => switch (this) {
    WaveFeeling.great => AppIcons.mood,
    WaveFeeling.normal => AppIcons.moodOkay,
    WaveFeeling.fatigued => AppIcons.moodLow,
    WaveFeeling.sore => AppIcons.recovery,
  };

  String get label => switch (this) {
    WaveFeeling.great => 'Great',
    WaveFeeling.normal => 'Normal',
    WaveFeeling.fatigued => 'Fatigued',
    WaveFeeling.sore => 'Sore',
  };

  String get response => switch (this) {
    WaveFeeling.great => "Let's keep the momentum!",
    WaveFeeling.normal => 'Steady work. Recovery stays on plan.',
    WaveFeeling.fatigued => "Noted. I'll lighten tomorrow's load.",
    WaveFeeling.sore => "I'll add extra recovery before your next session.",
  };
}

enum WaveMealSlot {
  breakfast,
  lunch,
  dinner,
  snack;

  IconData get icon => switch (this) {
    WaveMealSlot.breakfast => AppIcons.wakeEarly,
    WaveMealSlot.lunch => AppIcons.sunlight,
    WaveMealSlot.dinner => AppIcons.sleep,
    WaveMealSlot.snack => AppIcons.cookie,
  };

  String get label => switch (this) {
    WaveMealSlot.breakfast => 'Breakfast',
    WaveMealSlot.lunch => 'Lunch',
    WaveMealSlot.dinner => 'Dinner',
    WaveMealSlot.snack => 'Snack',
  };
}

class WaveQuickFood {
  const WaveQuickFood({required this.name, this.catalog, this.template});

  factory WaveQuickFood.fromCatalog(CatalogFood food) =>
      WaveQuickFood(name: food.name, catalog: food);

  factory WaveQuickFood.fromLoggedFood(FoodModel food) =>
      WaveQuickFood(name: food.name, template: food);

  final String name;
  final CatalogFood? catalog;
  final FoodModel? template;
}

class WaveDietMeal {
  const WaveDietMeal({
    required this.icon,
    required this.name,
    required this.calories,
  });

  final IconData icon;
  final String name;
  final int calories;
}

class WaveDietPlan {
  const WaveDietPlan({
    required this.title,
    required this.description,
    required this.meals,
  });

  final String title;
  final String description;
  final List<WaveDietMeal> meals;

  int get totalCalories =>
      meals.fold(0, (total, meal) => total + meal.calories);
}
