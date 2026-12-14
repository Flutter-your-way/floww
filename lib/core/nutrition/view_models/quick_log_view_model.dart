import 'package:flutter/foundation.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/nutrition/models/food_catalog.dart';
import 'package:floww/core/nutrition/models/food_log.dart';
import 'package:floww/core/nutrition/models/macro_nutrient.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/nutrient_input.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/models/quick_log_scale.dart';
import 'package:floww/core/nutrition/services/meal_schedule_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';

class QuickLogViewModel extends ChangeNotifier {
  QuickLogViewModel(this._logService, this._date, this._meal, this.focus);

  static const String _serving = '1 entry';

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
  late final QuickLogScale scale = QuickLogScale.of(focus);
  double _value = 0;
  bool _isSaving = false;
  String? _errorMessage;
  bool _disposed = false;

  MealType get meal => _meal;

  String get title => 'Log ${focus.label}';

  String get subtitle =>
      'Add ${focus.label.toLowerCase()} without picking a food';

  String get entryName => 'Quick ${focus.label.toLowerCase()}';

  String get emptyMessage =>
      'Scroll to how much ${focus.label.toLowerCase()} to log.';

  double get value => _value;

  String get valueLabel => QuickLogScale.format(_value);

  String get unit => focus.unit;

  String presetLabelOf(double preset) =>
      '${QuickLogScale.format(preset)} ${focus.unit}';

  List<MealType> get meals =>
      MealScheduleService.instance.current.mealsWith([_meal]);

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  double _valueOf(FoodNutrient nutrient) => nutrient == focus ? _value : 0;

  double get calories => switch (focus) {
    FoodNutrient.calories => _value,
    FoodNutrient.protein => _value * MacroNutrient.protein.kcalPerGram,
    FoodNutrient.carbs => _value * MacroNutrient.carbs.kcalPerGram,
    FoodNutrient.fat => _value * MacroNutrient.fats.kcalPerGram,
    _ => 0,
  };

  bool get _hasValue => _value > 0;

  void selectMeal(MealType meal) {
    _meal = meal;
    notifyListeners();
  }

  void setValue(double value) {
    if (value == _value) return;
    _value = value;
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
        calories: calories,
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
