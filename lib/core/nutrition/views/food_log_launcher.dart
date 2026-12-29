import 'package:flutter/widgets.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/sheets/app_option_sheet.dart';
import 'package:floww/core/nutrition/models/food_log_method.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/scanned_food.dart';
import 'package:floww/core/nutrition/services/nutrition_goal_service.dart';
import 'package:floww/core/nutrition/views/create_food_sheet.dart';
import 'package:floww/core/nutrition/views/food_scan_result_sheet.dart';
import 'package:floww/core/nutrition/views/log_food_sheet.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class FoodLogLauncher {
  FoodLogLauncher._();

  static Future<void> choose(
    BuildContext context, {
    required DateTime date,
    MealType? meal,
  }) async {
    final method = await AppOptionSheet.show<FoodLogMethod>(
      context,
      title: meal == null ? 'Log Food' : 'Add to ${meal.label}',
      icon: AppIcons.logFood,
      options: [
        for (final method in FoodLogMethod.values)
          AppSheetOption(icon: method.icon, label: method.label, value: method),
      ],
    );
    if (method == null || !context.mounted) return;
    await open(context, method, date: date, meal: meal);
  }

  static Future<void> open(
    BuildContext context,
    FoodLogMethod method, {
    required DateTime date,
    MealType? meal,
  }) {
    final target = meal ?? MealType.forTime(DateTime.now());
    return switch (method) {
      FoodLogMethod.create => CreateFoodSheet.show(
        context,
        date: date,
        meal: target,
      ),
      FoodLogMethod.scan => _scan(context, date: date, meal: target),
      FoodLogMethod.describe => LogFoodSheet.show(
        context,
        date: date,
        meal: target,
      ),
    };
  }

  static Future<void> _scan(
    BuildContext context, {
    required DateTime date,
    required MealType meal,
  }) async {
    final goal = NutritionGoalService().load();
    final scanned = await NavigationService.instance.push(AppRouter.foodScan);
    if (scanned is! ScannedFood) return;
    final target = await goal;
    if (!context.mounted) return;
    await FoodScanResultSheet.show(
      context,
      food: scanned.food,
      photo: scanned.photo,
      goal: target,
      date: date,
      meal: meal,
    );
  }
}
