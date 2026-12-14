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
    required this.isLow,
  });

  final IconData icon;
  final String label;
  final int value;
  final bool isLow;

  double get fraction => value / 100;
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
    WaveFeeling.fatigued => "Noted — I'll lighten tomorrow's load.",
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
  const WaveQuickFood({
    required this.icon,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.catalog,
    this.template,
  });

  factory WaveQuickFood.fromCatalog(CatalogFood food) => WaveQuickFood(
    icon: WaveFoodIcon.of(food.name),
    name: food.name,
    calories: food.calories.round(),
    protein: food.proteinG.round(),
    carbs: food.carbsG.round(),
    fat: food.fatG.round(),
    catalog: food,
  );

  factory WaveQuickFood.fromLoggedFood(FoodModel food) {
    final macros = food.nutrition.macros;
    return WaveQuickFood(
      icon: WaveFoodIcon.of(food.name),
      name: food.name,
      calories: macros.calories.round(),
      protein: macros.proteinG.round(),
      carbs: macros.carbsG.round(),
      fat: macros.fatG.round(),
      template: food,
    );
  }

  final IconData icon;
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final CatalogFood? catalog;
  final FoodModel? template;
}

class WaveFoodIcon {
  WaveFoodIcon._();

  static const IconData fallback = AppIcons.meal;

  static const Map<String, IconData> _byKeyword = {
    'eggplant': AppIcons.brinjal,
    'protein shake': AppIcons.whey,
    'whey': AppIcons.whey,
    'rice': AppIcons.rice,
    'chicken': AppIcons.chicken,
    'egg': AppIcons.egg,
    'lentil': AppIcons.dal,
    'dal': AppIcons.dal,
    'bean': AppIcons.dal,
    'roti': AppIcons.roti,
    'chapati': AppIcons.roti,
    'paratha': AppIcons.roti,
    'naan': AppIcons.roti,
    'bread': AppIcons.bread,
    'toast': AppIcons.bread,
    'paneer': AppIcons.paneer,
    'cheese': AppIcons.paneer,
    'curd': AppIcons.curd,
    'yogurt': AppIcons.curd,
    'milk': AppIcons.milk,
    'ghee': AppIcons.ghee,
    'butter': AppIcons.ghee,
    'banana': AppIcons.banana,
    'apple': AppIcons.apple,
    'avocado': AppIcons.avocado,
    'mango': AppIcons.mango,
    'orange': AppIcons.orange,
    'grape': AppIcons.grapes,
    'strawberr': AppIcons.strawberry,
    'watermelon': AppIcons.watermelon,
    'cherr': AppIcons.cherry,
    'lemon': AppIcons.lemon,
    'almond': AppIcons.nuts,
    'peanut': AppIcons.nuts,
    'walnut': AppIcons.nuts,
    'cashew': AppIcons.nuts,
    'nut': AppIcons.nuts,
    'oat': AppIcons.oats,
    'salmon': AppIcons.fish,
    'tuna': AppIcons.fish,
    'prawn': AppIcons.fish,
    'fish': AppIcons.fish,
    'beef': AppIcons.protein,
    'steak': AppIcons.protein,
    'mutton': AppIcons.protein,
    'broccoli': AppIcons.broccoli,
    'spinach': AppIcons.leafyGreens,
    'salad': AppIcons.leafyGreens,
    'green': AppIcons.leafyGreens,
    'sweet potato': AppIcons.potato,
    'potato': AppIcons.potato,
    'carrot': AppIcons.carrot,
    'tomato': AppIcons.tomato,
    'onion': AppIcons.onion,
    'cucumber': AppIcons.cucumber,
    'corn': AppIcons.corn,
    'mushroom': AppIcons.mushroom,
    'capsicum': AppIcons.capsicum,
    'pepper': AppIcons.capsicum,
    'chilli': AppIcons.chilli,
    'brinjal': AppIcons.brinjal,
    'quinoa': AppIcons.rice,
    'tofu': AppIcons.tofu,
    'pasta': AppIcons.noodles,
    'noodle': AppIcons.noodles,
    'idli': AppIcons.idli,
    'dosa': AppIcons.dosa,
    'samosa': AppIcons.samosa,
    'pizza': AppIcons.pizza,
    'burger': AppIcons.burger,
    'fries': AppIcons.fries,
    'juice': AppIcons.juice,
    'smoothie': AppIcons.smoothie,
    'soda': AppIcons.soda,
    'cola': AppIcons.soda,
    'chai': AppIcons.chai,
    'tea': AppIcons.chai,
    'coffee': AppIcons.coffee,
    'ice cream': AppIcons.iceCream,
    'cookie': AppIcons.cookie,
    'biscuit': AppIcons.cookie,
    'chocolate': AppIcons.chocolate,
    'oil': AppIcons.fat,
    'protein': AppIcons.whey,
  };

  static IconData of(String name) {
    final normalized = name.toLowerCase();
    for (final entry in _byKeyword.entries) {
      if (normalized.contains(entry.key)) return entry.value;
    }
    return fallback;
  }
}

class WaveMealTotals {
  const WaveMealTotals({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.itemCount,
  });

  static const empty = WaveMealTotals(
    calories: 0,
    protein: 0,
    carbs: 0,
    fat: 0,
    itemCount: 0,
  );

  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int itemCount;

  bool get isEmpty => itemCount == 0;

  String get itemCountLabel => itemCount == 1 ? '1 item' : '$itemCount items';

  String get logLabel => itemCount == 1 ? 'Log 1 Item' : 'Log $itemCount Items';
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
