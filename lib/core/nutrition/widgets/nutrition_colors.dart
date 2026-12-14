import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/nutrition/models/macro_nutrient.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/nutrition_day.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/models/nutrient_input.dart';
import 'package:floww/core/nutrition/models/weekly_metric.dart';
import 'package:floww/config/constants/app_icons.dart';

extension MacroNutrientStyle on MacroNutrient {
  Color colorOf(BuildContext context) => switch (this) {
    MacroNutrient.protein => context.colors.proteinAccent,
    MacroNutrient.carbs => context.colors.carbsAccent,
    MacroNutrient.fats => context.colors.fatAccent,
  };

  LinearGradient fillOf(BuildContext context) => switch (this) {
    MacroNutrient.protein => context.gradients.proteinFill,
    MacroNutrient.carbs => context.gradients.carbsFill,
    MacroNutrient.fats => context.gradients.fatsFill,
  };
}

extension NutrientToneStyle on NutrientTone {
  LinearGradient fillOf(BuildContext context) => switch (this) {
    NutrientTone.protein => context.gradients.proteinFill,
    NutrientTone.carbs => context.gradients.carbsFill,
    NutrientTone.fats => context.gradients.fatsFill,
    NutrientTone.fiber => context.gradients.fiberFill,
    NutrientTone.sugar => context.gradients.sugarFill,
  };
}

extension FoodNutrientStyle on FoodNutrient {
  LinearGradient fillOf(BuildContext context) => switch (this) {
    FoodNutrient.calories => context.gradients.caloriesFill,
    FoodNutrient.protein => context.gradients.proteinFill,
    FoodNutrient.carbs => context.gradients.carbsFill,
    FoodNutrient.fat => context.gradients.fatsFill,
    FoodNutrient.fiber => context.gradients.fiberFill,
    FoodNutrient.sugar => context.gradients.sugarFill,
    FoodNutrient.sodium => context.gradients.violetFill,
    FoodNutrient.water => context.gradients.hydrationFill,
  };
}

LinearGradient nutrientLimitFill(BuildContext context) =>
    context.gradients.destructiveFill;

extension MealTypeStyle on MealType {
  IconData get icon => switch (this) {
    MealType.breakfast => AppIcons.wakeEarly,
    MealType.morningSnack => AppIcons.coffee,
    MealType.lunch => AppIcons.sunlight,
    MealType.dinner => AppIcons.sleep,
    MealType.snacks => AppIcons.cookie,
  };

  String get photo => switch (this) {
    MealType.breakfast => AppImages.breakfastPhoto,
    MealType.morningSnack => AppImages.snacksPhoto,
    MealType.lunch => AppImages.lunchPhoto,
    MealType.dinner => AppImages.dinnerPhoto,
    MealType.snacks => AppImages.snacksPhoto,
  };

  Color colorOf(BuildContext context) => switch (this) {
    MealType.breakfast ||
    MealType.morningSnack ||
    MealType.lunch => context.colors.accentOrange,
    MealType.dinner || MealType.snacks => context.colors.textPrimary,
  };

  LinearGradient fillOf(BuildContext context) => switch (this) {
    MealType.breakfast => context.gradients.fatsFill,
    MealType.morningSnack => context.gradients.sugarFill,
    MealType.lunch => context.gradients.caloriesFill,
    MealType.dinner => context.gradients.violetFill,
    MealType.snacks => context.gradients.proteinFill,
  };
}

extension WeeklyMetricStyle on WeeklyMetric {
  Color colorOf(BuildContext context) => switch (this) {
    WeeklyMetric.calories => context.colors.accentOrange,
    WeeklyMetric.protein => context.colors.proteinAccent,
    WeeklyMetric.fiber => context.colors.fiberAccent,
  };

  LinearGradient fillOf(BuildContext context) => switch (this) {
    WeeklyMetric.calories => context.gradients.caloriesFill,
    WeeklyMetric.protein => context.gradients.proteinFill,
    WeeklyMetric.fiber => context.gradients.fiberFill,
  };
}

extension DayLogStatusStyle on DayLogStatus {
  Color colorOf(BuildContext context) => switch (this) {
    DayLogStatus.full => context.colors.primary,
    DayLogStatus.partial => context.colors.accentOrangeMuted,
    DayLogStatus.none => context.colors.backgroundElevated,
  };

  String get label => switch (this) {
    DayLogStatus.full => 'Full day logged',
    DayLogStatus.partial => 'Partial',
    DayLogStatus.none => 'Not logged',
  };
}

extension MicronutrientKindStyle on MicronutrientKind {
  IconData get icon => switch (this) {
    MicronutrientKind.water => AppIcons.water,
    MicronutrientKind.fiber => AppIcons.fiber,
    MicronutrientKind.sugar => AppIcons.sugars,
    MicronutrientKind.sodium => AppIcons.sodium,
  };

  bool get isLimit =>
      this == MicronutrientKind.sugar || this == MicronutrientKind.sodium;

  LinearGradient fillOf(BuildContext context) => switch (this) {
    MicronutrientKind.water => context.gradients.hydrationFill,
    MicronutrientKind.fiber => context.gradients.fiberFill,
    MicronutrientKind.sugar => context.gradients.sugarFill,
    MicronutrientKind.sodium => context.gradients.violetFill,
  };
}
