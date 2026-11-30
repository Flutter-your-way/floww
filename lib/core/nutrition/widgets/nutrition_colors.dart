import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/nutrition/models/macro_nutrient.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/nutrition_day.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/models/weekly_metric.dart';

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

LinearGradient nutrientLimitFill(BuildContext context) =>
    context.gradients.destructiveFill;

extension MealTypeStyle on MealType {
  IconData get icon => switch (this) {
    MealType.breakfast => Icons.wb_twilight_rounded,
    MealType.morningSnack => Icons.coffee_rounded,
    MealType.lunch => Icons.wb_sunny_rounded,
    MealType.dinner => Icons.nightlight_round,
    MealType.snacks => Icons.cookie_outlined,
  };

  String get iconAsset => switch (this) {
    MealType.breakfast => AppImages.breakfastIcon,
    MealType.morningSnack => AppImages.snacksIcon,
    MealType.lunch => AppImages.lunchIcon,
    MealType.dinner => AppImages.dinnerIcon,
    MealType.snacks => AppImages.snacksIcon,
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
    MicronutrientKind.water => Icons.water_drop_rounded,
    MicronutrientKind.fiber => Icons.eco_rounded,
    MicronutrientKind.sugar => Icons.icecream_outlined,
    MicronutrientKind.sodium => Icons.grain_rounded,
  };

  bool get isLimit =>
      this == MicronutrientKind.sugar || this == MicronutrientKind.sodium;

  LinearGradient fillOf(BuildContext context) => switch (this) {
    MicronutrientKind.water => context.gradients.hydrationFill,
    MicronutrientKind.fiber => context.gradients.fiberFill,
    MicronutrientKind.sugar => context.gradients.sugarFill,
    MicronutrientKind.sodium => context.gradients.violetFill,
  };

  String get iconAsset => switch (this) {
    MicronutrientKind.water => AppImages.waterIcon,
    MicronutrientKind.fiber => AppImages.fiberIcon,
    MicronutrientKind.sugar => AppImages.sugarIcon,
    MicronutrientKind.sodium => AppImages.sodiumIcon,
  };
}
