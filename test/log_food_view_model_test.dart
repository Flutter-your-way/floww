import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:floww/core/nutrition/models/custom_food.dart';
import 'package:floww/core/nutrition/models/food_log.dart';
import 'package:floww/core/nutrition/models/food_model.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/services/food_scan_service.dart';
import 'package:floww/core/nutrition/view_models/food_log_history_view_model.dart';
import 'package:floww/core/nutrition/view_models/log_food_view_model.dart';

import 'fakes/fake_custom_food_service.dart';
import 'fakes/fake_food_scan_service.dart';
import 'fakes/fake_nutrition_goal_service.dart';
import 'fakes/fake_nutrition_log_service.dart';

final _date = DateTime(2026, 8, 3);

CustomFood _created(String id, String name) => CustomFood(
  id: id,
  name: name,
  serving: '1 bottle',
  weightG: 0,
  calories: 200,
  proteinG: 30,
  carbsG: 10,
  fatG: 4,
  createdAt: _date,
);

void main() {
  late FoodModel meal;

  setUpAll(() {
    meal = FoodModel.fromJson(
      jsonDecode(File('test/fixtures/food_model.json').readAsStringSync())
          as Map<String, dynamic>,
    );
  });

  Future<LogFoodViewModel> build(
    FakeNutritionLogService logs,
    FakeFoodScanService ai, {
    List<CustomFood> foods = const [],
  }) async {
    final viewModel = LogFoodViewModel(
      logs,
      _date,
      MealType.lunch,
      customFoodService: FakeCustomFoodService(foods: foods),
      foodService: ai,
      goalService: FakeNutritionGoalService(),
    );
    addTearDown(viewModel.dispose);
    await pumpEventQueue();
    return viewModel;
  }

  test('typed food is estimated and only listed once it is logged', () async {
    final logs = FakeNutritionLogService();
    final ai = FakeFoodScanService(result: meal);
    final viewModel = await build(logs, ai);

    expect(viewModel.canSubmit, isFalse);
    viewModel.updateText('  chicken rice bowl ');
    expect(viewModel.canSubmit, isTrue);

    final food = await viewModel.estimate();
    expect(ai.described, ['chicken rice bowl']);
    expect(food!.id, 'log-1');
    expect(food.nutrition.macros.calories, meal.nutrition.macros.calories);
    expect(logs.foodLogs, isEmpty);
    expect(viewModel.logged, isEmpty);
    expect(viewModel.canSubmit, isTrue);

    await logs.addFoodLog(
      FoodLog(food: food, mealType: MealType.lunch, loggedAt: _date),
    );
    viewModel.markLogged(food.id);
    await pumpEventQueue();
    expect(viewModel.logged.single.id, food.id);
    expect(viewModel.canSubmit, isFalse);
    expect(viewModel.inputRevision, 1);

    await viewModel.remove(food.id);
    await pumpEventQueue();
    expect(logs.foodLogs, isEmpty);
    expect(viewModel.logged, isEmpty);
  });

  test('a created food uses its own numbers without asking the AI', () async {
    final ai = FakeFoodScanService(result: meal);
    final viewModel = await build(
      FakeNutritionLogService(),
      ai,
      foods: [_created('custom-1', 'Protein Shake')],
    );

    final foods = <FoodModel>[];
    for (final text in ['protein shake', '2 protein shakes', '1.5x shake']) {
      viewModel.updateText(text);
      foods.add((await viewModel.estimate())!);
    }

    expect(foods.take(2).map((food) => food.nutrition.macros.calories), [
      200,
      400,
    ]);
    expect(foods[1].servingDescription, '2 × 1 bottle');
    expect(ai.described, ['1.5x shake']);
  });

  test('saved scan estimates never replace the AI answer', () async {
    final ai = FakeFoodScanService(result: meal);
    final viewModel = await build(
      FakeNutritionLogService(),
      ai,
      foods: [_created('estimate-eggs', 'Eggs')],
    );

    viewModel.updateText('2 eggs');
    await viewModel.estimate();

    expect(ai.described, ['2 eggs']);
  });

  test('a failed estimate keeps the text', () async {
    final viewModel = await build(
      FakeNutritionLogService(),
      FakeFoodScanService(
        error: FoodScanException(FoodScanErrorCode.quotaExceeded, 'Limit'),
      ),
    );

    viewModel.updateText('rice');
    expect(await viewModel.estimate(), isNull);

    expect(viewModel.errorMessage, 'Limit');
    expect(viewModel.isQuotaReached, isTrue);
    expect(viewModel.canSubmit, isTrue);
    expect(viewModel.inputRevision, 0);
  });

  test('tapping a past food logs the same food again today', () async {
    final logs = FakeNutritionLogService()
      ..foodLogs.add(
        testFoodLog(
          id: 'old',
          meal: MealType.dinner,
          at: _date,
          calories: 320,
          name: 'Dal and rice',
        ),
      );
    final viewModel = FoodLogHistoryViewModel(logs);
    addTearDown(viewModel.dispose);
    await pumpEventQueue();

    final item = viewModel.groups.single.items.single;
    expect(await viewModel.relog(item), isTrue);

    final copy = logs.foodLogs.last;
    expect(logs.foodLogs, hasLength(2));
    expect(copy.id, isNot('old'));
    expect(copy.mealType, MealType.dinner);
    expect(copy.macros.calories, 320);
    expect(copy.loggedAt.isBefore(viewModel.today), isFalse);
  });
}
