import 'package:flutter_test/flutter_test.dart';

import 'package:floww/core/nutrition/models/diet_plan.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';

void main() {
  final start = DateTime(2026, 7, 26, 15, 30);

  test('generates 30 consecutive days of four meals', () {
    final plan = DietPlan.generate(startDate: start, targetCalories: 2450);

    expect(plan.startDate, DateTime(2026, 7, 26));
    expect(plan.days, hasLength(DietPlan.lengthDays));
    for (final day in plan.days) {
      expect(day.date, DateTime(2026, 7, 26 + day.dayNumber - 1));
      expect(day.meals.map((meal) => meal.mealType), const [
        MealType.breakfast,
        MealType.lunch,
        MealType.dinner,
        MealType.snacks,
      ]);
    }
    expect(plan.endDate, DateTime(2026, 8, 25));
  });

  test('daily calories stay close to the target on average', () {
    final plan = DietPlan.generate(startDate: start, targetCalories: 2200);
    final average =
        plan.days.fold(0, (total, day) => total + day.calories) /
        plan.days.length;

    expect(average, closeTo(2200, 2200 * 0.05));
    expect(plan.days.map((day) => day.calories).toSet().length, greaterThan(1));
  });

  test('the same start and target always produce the same plan', () {
    final first = DietPlan.generate(startDate: start, targetCalories: 2450);
    final second = DietPlan.generate(startDate: start, targetCalories: 2450);

    expect(
      first.days.map((day) => day.meals.map((meal) => meal.name).join('|')),
      second.days.map((day) => day.meals.map((meal) => meal.name).join('|')),
    );
  });

  test('maps calendar dates to plan day numbers', () {
    final plan = DietPlan.generate(startDate: start, targetCalories: 2450);

    expect(plan.dayNumberFor(DateTime(2026, 7, 26, 23)), 1);
    expect(plan.dayNumberFor(DateTime(2026, 7, 28)), 3);
    expect(plan.dayNumberFor(DateTime(2026, 7, 25)), 0);
  });

  group('YMove menu', menuTests);
}

Map<String, dynamic> _menuJson({int days = DietPlan.lengthDays}) => {
  'startDate': '2026-07-26',
  'targetCalories': 2000,
  'days': [
    for (var day = 1; day <= days; day++)
      {
        'dayNumber': day,
        'meals': [
          for (final type in ['breakfast', 'lunch', 'dinner', 'snack'])
            {
              'mealType': type,
              'name': '$type $day',
              'recipeId': 'r$day$type',
              'imageUrl': null,
              'servings': 1.5,
              'calories': 500,
              'proteinG': 30,
              'carbsG': 50,
              'fatG': 20,
            },
        ],
      },
  ],
};

void menuTests() {
  final start = DateTime(2026, 7, 26);

  test('parses a stored YMove menu', () {
    final menu = DietPlanMenu.fromJson(_menuJson());

    expect(menu, isNotNull);
    expect(menu!.days, hasLength(DietPlan.lengthDays));
    expect(menu.days.first.map((meal) => meal.mealType), const [
      MealType.breakfast,
      MealType.lunch,
      MealType.dinner,
      MealType.snacks,
    ]);
    expect(menu.days.first.first.servings, 1.5);
  });

  test('rejects a menu shorter than the plan', () {
    expect(DietPlanMenu.fromJson(_menuJson(days: 7)), isNull);
    expect(DietPlanMenu.fromJson({'startDate': '2026-07-26'}), isNull);
  });

  test('uses the menu and rescales it to the current target', () {
    final menu = DietPlanMenu.fromJson(_menuJson())!;
    final plan = DietPlan.generate(
      startDate: start,
      targetCalories: 2500,
      menu: menu,
    );

    expect(plan.days, hasLength(DietPlan.lengthDays));
    expect(plan.days.first.meals.first.name, 'breakfast 1');
    expect(plan.days.first.meals.first.calories, 625);
    expect(plan.days.first.meals.first.servings, 2.0);
    expect(plan.days[29].meals.last.name, 'snack 30');
  });

  test('falls back to built-in meals without a menu', () {
    final plan = DietPlan.generate(startDate: start, targetCalories: 2000);

    expect(plan.days.first.meals.first.servings, isNull);
  });
}
