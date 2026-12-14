import 'dart:math' as math;

import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/profile/models/profile_account.dart';

class NutritionGoalCalculator {
  const NutritionGoalCalculator();

  static const int minimumCalories = 1200;
  static const int maximumCalories = 5000;
  static const int _maleFloor = 1500;
  static const int _femaleFloor = 1200;
  static const int _neutralFloor = 1350;

  static const double _weightFactor = 10;
  static const double _heightFactor = 6.25;
  static const double _ageFactor = 5;
  static const double _maleOffset = 5;
  static const double _femaleOffset = -161;
  static const double _neutralOffset = -78;

  static const double _sedentary = 1.2;
  static const double _lightlyActive = 1.3;
  static const double _active = 1.4;
  static const double _veryActive = 1.5;

  static const double _trainingKcalPerKgMinute = 0.05;

  static const double _loseFatFactor = 0.8;
  static const double _recompositionFactor = 0.9;
  static const double _gainMuscleFactor = 1.1;
  static const double _smallSurplusFactor = 1.05;
  static const Set<String> _smallSurplusLevels = {'IA', 'AD'};
  static const String _skipMeals = 'I often skip meals or eat very little';
  static const int _maintenanceDays = 14;

  static const double _deficitProteinPerKg = 2.0;
  static const double _maintenanceProteinPerKg = 1.6;
  static const double _minProteinPerKg = 1.2;
  static const double _maxProteinPerKg = 2.2;
  static const double _minCalorieFactor = 0.85;
  static const double _maxCalorieFactor = 1.15;
  static const double _obeseBmi = 30;
  static const double _healthyBmiCeiling = 25;
  static const double _cmPerMeter = 100;
  static const int _minWaterMl = 2000;
  static const int _maxWaterMl = 4000;

  static const double _fatCalorieShare = 0.25;
  static const double _sugarCalorieShare = 0.1;
  static const double _proteinKcalPerGram = 4;
  static const double _carbsKcalPerGram = 4;
  static const double _fatKcalPerGram = 9;

  static const double _fiberPerThousandCalories = 14;
  static const double _waterMlPerKg = 35;
  static const int _sodiumMg = 2300;

  NutritionGoal build(ProfileAccount account) {
    final weightKg = account.weightKg;
    final heightCm = account.heightCm;
    final age = account.ageYears;

    if (weightKg == null || weightKg <= 0 || heightCm == null || age == null) {
      return _withWaterTarget(NutritionGoal.defaults, account);
    }

    final bmr =
        _weightFactor * weightKg +
        _heightFactor * heightCm -
        _ageFactor * age +
        _sexOffset(account.biologicalSex);

    final screening = account.healthScreening;
    final adapt = account.nutritionAdapt;
    final maintenance =
        adapt.maintenanceKcal ??
        bmr * _activityMultiplier(account) + _trainingKcal(account, weightKg);
    final goalFactor = adapt.holdsOn(DateTime.now())
        ? 1.0
        : _goalFactor(account);
    final boost = goalFactor < 1 ? adapt.boost : 1.0;
    final calorieFactor = (account.calorieFactor ?? 1).clamp(
      _minCalorieFactor,
      _maxCalorieFactor,
    );
    final calories = _clampCalories(
      math.max(
        maintenance * goalFactor * boost * calorieFactor,
        maintenance * (1 - screening.maxDeficitShare),
      ),
      floor: calorieFloorOf(bmr, account.biologicalSex),
    );

    final proteinPerKg = math.min(
      (account.proteinPerKg ?? _proteinPerKg(account.goal)).clamp(
        _minProteinPerKg,
        _maxProteinPerKg,
      ),
      screening.proteinPerKgCap ?? double.infinity,
    );
    final proteinG = referenceWeightOf(account, weightKg) * proteinPerKg;
    final fatG = calories * _fatCalorieShare / _fatKcalPerGram;
    final carbsG = math.max(
      0.0,
      (calories - proteinG * _proteinKcalPerGram - fatG * _fatKcalPerGram) /
          _carbsKcalPerGram,
    );

    return NutritionGoal(
      calories: calories,
      proteinG: proteinG.round(),
      carbsG: carbsG.round(),
      fatsG: fatG.round(),
      fiberG: (calories / 1000 * _fiberPerThousandCalories).round(),
      sugarG: (calories * _sugarCalorieShare / _carbsKcalPerGram).round(),
      sodiumMg: _sodiumMg,
      waterMl: _waterMlOf(account, weightKg),
    );
  }

  static double _sexOffset(String? biologicalSex) => switch (biologicalSex) {
    'Male' => _maleOffset,
    'Female' => _femaleOffset,
    _ => _neutralOffset,
  };

  static double _activityMultiplier(ProfileAccount account) =>
      switch (account.activityLevel) {
        'Sedentary' => _sedentary,
        'Lightly Active' => _lightlyActive,
        'Active' => _active,
        'Very Active' => _veryActive,
        _ => _lightlyActive,
      };

  static double _trainingKcal(ProfileAccount account, double weightKg) {
    final days = account.trainingDaysPerWeek ?? 0;
    final minutes = account.sessionMinutes ?? 0;
    return _trainingKcalPerKgMinute *
        weightKg *
        days *
        minutes /
        DateTime.daysPerWeek;
  }

  static bool inMaintenanceWindow(ProfileAccount account, {DateTime? now}) {
    if (account.eatingNow != _skipMeals) return false;
    final since = account.onboardedAt;
    if (since == null) return true;
    return (now ?? DateTime.now()).difference(since).inDays < _maintenanceDays;
  }

  static double _goalFactor(ProfileAccount account) {
    if (inMaintenanceWindow(account)) return 1;
    return switch (account.goal) {
      'Lose Fat' => _loseFatFactor,
      'Recomposition' => _recompositionFactor,
      'Gain Muscle' =>
        _smallSurplusLevels.contains(account.provisionalLevel)
            ? _smallSurplusFactor
            : _gainMuscleFactor,
      _ => 1,
    };
  }

  static double _proteinPerKg(String? goal) => switch (goal) {
    'Lose Fat' || 'Recomposition' => _deficitProteinPerKg,
    _ => _maintenanceProteinPerKg,
  };

  static double referenceWeightOf(ProfileAccount account, double weightKg) {
    final heightCm = account.heightCm;
    if (heightCm == null || heightCm <= 0) return weightKg;
    final meters = heightCm / _cmPerMeter;
    if (weightKg / (meters * meters) < _obeseBmi) return weightKg;
    final target = account.targetWeightKg;
    if (target != null && target > 0 && target < weightKg) return target;
    return _healthyBmiCeiling * meters * meters;
  }

  static int calorieFloorOf(double bmr, String? biologicalSex) => [
    bmr.round(),
    minimumCalories,
    switch (biologicalSex) {
      'Male' => _maleFloor,
      'Female' => _femaleFloor,
      _ => _neutralFloor,
    },
  ].reduce(math.max);

  static int _clampCalories(double calories, {required int floor}) =>
      calories.round().clamp(floor, math.max(floor, maximumCalories));

  static int _waterMlOf(ProfileAccount account, double weightKg) {
    final liters = account.waterTargetLiters;
    if (liters != null && liters > 0) return (liters * 1000).round();
    return (weightKg * _waterMlPerKg).round().clamp(_minWaterMl, _maxWaterMl);
  }

  static NutritionGoal _withWaterTarget(
    NutritionGoal goal,
    ProfileAccount account,
  ) {
    final liters = account.waterTargetLiters;
    if (liters == null || liters <= 0) return goal;
    return NutritionGoal(
      calories: goal.calories,
      proteinG: goal.proteinG,
      carbsG: goal.carbsG,
      fatsG: goal.fatsG,
      fiberG: goal.fiberG,
      sugarG: goal.sugarG,
      sodiumMg: goal.sodiumMg,
      waterMl: (liters * 1000).round(),
    );
  }
}
