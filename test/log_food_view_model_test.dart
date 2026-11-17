import 'package:flutter_test/flutter_test.dart';

import 'package:floww/core/nutrition/models/food_catalog.dart';
import 'package:floww/core/nutrition/models/food_model.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/view_models/log_food_view_model.dart';

import 'fakes/fake_custom_food_service.dart';
import 'fakes/fake_food_scan_service.dart';
import 'fakes/fake_nutrition_goal_service.dart';
import 'fakes/fake_nutrition_log_service.dart';

extension on LogFoodViewModel {
  Future<void> add(CatalogFood food) async {
    if (!isAdded(food)) await savePortion(food, food);
  }

  Future<void> toggle(CatalogFood food) =>
      isAdded(food) ? remove(food) : savePortion(food, food);
}

LogFoodViewModel _viewModel(FakeNutritionLogService service, MealType meal) =>
    LogFoodViewModel(
      service,
      _date,
      meal,
      '',
      FakeCustomFoodService(),
      FakeFoodScanService(),
      FakeNutritionGoalService(),
    );

final _date = DateTime(2026, 8, 3);

void main() {
  final chicken = FoodCatalog.items.firstWhere(
    (food) => food.name == 'Chicken Breast',
  );

  test('adding a catalog food logs it to the selected meal and day', () async {
    final service = FakeNutritionLogService();
    final viewModel = _viewModel(service, MealType.lunch);
    await pumpEventQueue();

    await viewModel.add(chicken);
    await pumpEventQueue();

    final log = service.foodLogs.single;
    expect(log.mealType, MealType.lunch);
    expect(log.loggedAt.year, 2026);
    expect(log.loggedAt.month, 8);
    expect(log.loggedAt.day, 3);
    expect(log.food.source, FoodSource.manual);
    expect(log.food.userId, 'user-1');
    expect(log.macros.calories, 165);
    expect(log.food.nutrition.minerals.sodiumMg, 74);
    expect(viewModel.isAdded(chicken), isTrue);
    expect(viewModel.errorMessage, isNull);

    await viewModel.add(chicken);
    expect(service.foodLogs, hasLength(1));
    viewModel.dispose();
  });

  test('toggling a logged food unlogs it from the selected meal', () async {
    final service = FakeNutritionLogService();
    final viewModel = _viewModel(service, MealType.lunch);
    await viewModel.toggle(chicken);
    await pumpEventQueue();
    expect(viewModel.isAdded(chicken), isTrue);

    await viewModel.toggle(chicken);
    await pumpEventQueue();

    expect(service.foodLogs, isEmpty);
    expect(viewModel.isAdded(chicken), isFalse);
    expect(viewModel.isSaving(chicken), isFalse);
    expect(viewModel.errorMessage, isNull);
    viewModel.dispose();
  });

  test('unlogging only removes the food from the selected meal', () async {
    final service = FakeNutritionLogService();
    final viewModel = _viewModel(service, MealType.lunch);
    await viewModel.add(chicken);
    await pumpEventQueue();
    viewModel.selectMeal(MealType.dinner);
    await viewModel.add(chicken);
    await pumpEventQueue();

    await viewModel.remove(chicken);
    await pumpEventQueue();

    expect(service.foodLogs.single.mealType, MealType.lunch);
    expect(viewModel.isAdded(chicken), isFalse);
    viewModel.dispose();
  });

  test('added state is per meal', () async {
    final service = FakeNutritionLogService();
    final viewModel = _viewModel(service, MealType.lunch);
    await viewModel.add(chicken);
    await pumpEventQueue();

    viewModel.selectMeal(MealType.dinner);

    expect(viewModel.isAdded(chicken), isFalse);
    viewModel.dispose();
  });

  test('search filters the catalog by name', () {
    final viewModel = _viewModel(FakeNutritionLogService(), MealType.breakfast);

    viewModel.search('  yog ');

    expect(viewModel.results.map((food) => food.name), ['Greek Yogurt']);
    expect(viewModel.caloriesLabelOf(viewModel.results.first), '130 kcal');
    expect(viewModel.macrosLabelOf(chicken), 'P:31g · C:0g · F:3.6g');

    viewModel.search('zzz');
    expect(viewModel.results, isEmpty);
    viewModel.dispose();
  });

  test('signed-out users see an error instead of a silent failure', () async {
    final service = FakeNutritionLogService(userId: null);
    final viewModel = _viewModel(service, MealType.snacks);

    await viewModel.add(chicken);

    expect(service.foodLogs, isEmpty);
    expect(viewModel.errorMessage, 'Please sign in again.');
    expect(viewModel.isSaving(chicken), isFalse);
    viewModel.dispose();
  });
}
