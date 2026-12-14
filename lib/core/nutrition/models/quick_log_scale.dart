import 'package:floww/core/nutrition/models/nutrient_input.dart';

class QuickLogScale {
  const QuickLogScale({
    required this.step,
    required this.max,
    required this.presets,
    this.majorEvery = 10,
    this.midEvery = 5,
  });

  final double step;
  final double max;
  final List<double> presets;
  final int majorEvery;
  final int midEvery;

  int get tickCount => (max / step).round() + 1;

  double valueAt(int index) => index * step;

  int indexOf(double value) => (value / step).round().clamp(0, tickCount - 1);

  bool isMajor(int index) => index % majorEvery == 0;

  bool isMid(int index) => !isMajor(index) && index % midEvery == 0;

  static String format(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  static QuickLogScale of(FoodNutrient nutrient) => switch (nutrient) {
    FoodNutrient.calories => const QuickLogScale(
      step: 10,
      max: 2000,
      presets: [100, 250, 500, 800],
    ),
    FoodNutrient.protein => const QuickLogScale(
      step: 1,
      max: 200,
      presets: [10, 20, 30, 50],
    ),
    FoodNutrient.carbs => const QuickLogScale(
      step: 1,
      max: 300,
      presets: [15, 30, 60, 90],
    ),
    FoodNutrient.fat => const QuickLogScale(
      step: 1,
      max: 150,
      presets: [5, 10, 20, 30],
    ),
    FoodNutrient.fiber => const QuickLogScale(
      step: 1,
      max: 60,
      presets: [3, 5, 10, 15],
    ),
    FoodNutrient.sugar => const QuickLogScale(
      step: 1,
      max: 150,
      presets: [5, 10, 25, 40],
    ),
    FoodNutrient.sodium => const QuickLogScale(
      step: 10,
      max: 3000,
      presets: [100, 250, 500, 1000],
    ),
    FoodNutrient.water => const QuickLogScale(
      step: 10,
      max: 3000,
      presets: [200, 250, 500, 750],
    ),
  };
}
