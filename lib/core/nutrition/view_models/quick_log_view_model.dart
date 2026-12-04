import 'package:flutter/foundation.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/nutrition/models/food_catalog.dart';
import 'package:floww/core/nutrition/models/food_log.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/nutrient_input.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/services/meal_schedule_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';

class QuickLogViewModel extends ChangeNotifier {
  QuickLogViewModel(this._logService, this._date, this._meal, this.focus);

  static const String entryName = 'Quick add';
  static const String _serving = '1 entry';
  static const String emptyMessage = 'Enter at least one value to log.';

  static const List<FoodNutrient> nutrients = [
    FoodNutrient.calories,
    FoodNutrient.protein,
    FoodNutrient.carbs,
    FoodNutrient.fat,
    FoodNutrient.fiber,
    FoodNutrient.sugar,
  ];

  static FoodNutrient nutrientOf(NutrientTone tone) => switch (tone) {
    NutrientTone.protein => FoodNutrient.protein,
    NutrientTone.carbs => FoodNutrient.carbs,
    NutrientTone.fats => FoodNutrient.fat,
    NutrientTone.fiber => FoodNutrient.fiber,
    NutrientTone.sugar => FoodNutrient.sugar,
  };

  final NutritionLogService _logService;
  final DateTime _date;
  final FoodNutrient focus;
  MealType _meal;
  final Map<FoodNutrient, String> _texts = {};
  bool _isSaving = false;
  String? _errorMessage;
  bool _disposed = false;

  MealType get meal => _meal;

  List<MealType> get meals =>
      MealScheduleService.instance.current.mealsWith([_meal]);

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  List<NutrientInput> get inputs => [
    for (final nutrient in nutrients)
      NutrientInput(nutrient: nutrient, text: _texts[nutrient] ?? ''),
  ];

  double _valueOf(FoodNutrient nutrient) =>
      double.tryParse(_texts[nutrient]?.trim() ?? '') ?? 0;

  bool get _hasValue => nutrients.any((nutrient) => _valueOf(nutrient) > 0);

  void selectMeal(MealType meal) {
    _meal = meal;
    notifyListeners();
  }

  void update(FoodNutrient nutrient, String value) {
    _texts[nutrient] = value;
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> save() async {
    if (_isSaving) return false;
    if (!_hasValue) {
      _errorMessage = emptyMessage;
      notifyListeners();
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userId = _logService.userId;
      if (userId == null) {
        throw NutritionLogException('Please sign in again.');
      }
      final now = DateTime.now();
      final entry = CatalogFood(
        name: entryName,
        serving: _serving,
        weightG: 0,
        calories: _valueOf(FoodNutrient.calories),
        proteinG: _valueOf(FoodNutrient.protein),
        carbsG: _valueOf(FoodNutrient.carbs),
        fatG: _valueOf(FoodNutrient.fat),
        fiberG: _valueOf(FoodNutrient.fiber),
        sugarG: _valueOf(FoodNutrient.sugar),
      );
      await _logService.addFoodLog(
        FoodLog(
          food: entry.toFoodModel(
            id: _logService.newFoodLogId(),
            userId: userId,
            createdAt: now,
          ),
          mealType: _meal,
          loggedAt: AppDateUtils.atTimeOf(_date, now),
        ),
      );
      return true;
    } on NutritionLogException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
