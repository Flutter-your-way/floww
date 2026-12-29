import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/nutrition/models/custom_food.dart';
import 'package:floww/core/nutrition/models/food_catalog.dart';
import 'package:floww/core/nutrition/models/food_log.dart';
import 'package:floww/core/nutrition/models/food_model.dart';
import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/services/custom_food_service.dart';
import 'package:floww/core/nutrition/services/food_scan_service.dart';
import 'package:floww/core/nutrition/services/meal_schedule_service.dart';
import 'package:floww/core/nutrition/services/nutrition_goal_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/view_models/nutrition_labels.dart';
import 'package:floww/core/nutrition/view_models/portion_selection.dart';

class LogFoodViewModel extends ChangeNotifier {
  LogFoodViewModel(
    this._logService,
    DateTime date,
    this._meal, {
    CustomFoodService? customFoodService,
    FoodScanService? foodService,
    NutritionGoalService? goalService,
  }) : _date = AppDateUtils.dateOnly(date),
       _foodService = foodService ?? FoodScanService(),
       goal = (goalService ?? NutritionGoalService()).load() {
    _customSubscription = (customFoodService ?? CustomFoodService())
        .watchFoods()
        .listen(
          (foods) => _customFoods = foods,
          onError: (Object error) =>
              debugPrint('custom foods watch failed: $error'),
        );
    _subscription = _logService
        .watchLogs(_date, AppDateUtils.addDays(_date, 1))
        .listen(
          (logs) {
            _dayLogs = logs.foods;
            notifyListeners();
          },
          onError: (Object error) =>
              debugPrint('log food watch failed: $error'),
        );
  }

  static const int maxLength = 300;
  static const int _minLength = 2;
  static const String _failedMessage =
      'WAVE could not read this. Please try again.';
  static final RegExp _servingsPattern = RegExp(
    r'^(\d+(?:\.\d+)?)\s*[x×]?\s+(.+)$',
    caseSensitive: false,
  );

  final NutritionLogService _logService;
  final FoodScanService _foodService;
  final DateTime _date;
  final Future<NutritionGoal> goal;
  MealType _meal;
  String _text = '';
  int _inputRevision = 0;
  List<FoodLog> _dayLogs = const [];
  List<CustomFood> _customFoods = const [];
  final List<String> _loggedIds = [];
  StreamSubscription<List<CustomFood>>? _customSubscription;
  StreamSubscription<NutritionLogs>? _subscription;
  bool _isEstimating = false;
  bool _isQuotaReached = false;
  String? _errorMessage;
  bool _disposed = false;

  DateTime get date => _date;

  NutritionLogService get logService => _logService;

  MealType get meal => _meal;

  List<MealType> get meals =>
      MealScheduleService.instance.current.mealsWith([_meal]);

  int get inputRevision => _inputRevision;

  bool get isEstimating => _isEstimating;

  bool get isQuotaReached => _isQuotaReached;

  String? get errorMessage => _errorMessage;

  bool get canSubmit => !_isEstimating && _text.trim().length >= _minLength;

  List<FoodLog> get logged => [
    for (final id in _loggedIds.reversed)
      ..._dayLogs.where((log) => log.id == id),
  ];

  String detailLabelOf(FoodLog log) =>
      '${log.mealType.label} · ${log.food.servingDescription}';

  String macrosLabelOf(FoodLog log) => NutritionLabels.macroLine(
    log.macros.proteinG,
    log.macros.carbsG,
    log.macros.fatG,
  );

  String caloriesLabelOf(FoodLog log) =>
      NutritionLabels.kcal(log.macros.calories);

  void updateText(String text) {
    final couldSubmit = canSubmit;
    _text = text;
    if (canSubmit != couldSubmit) notifyListeners();
  }

  void selectMeal(MealType meal) {
    _meal = meal;
    notifyListeners();
  }

  Future<FoodModel?> estimate() async {
    if (!canSubmit) return null;
    final text = _text.trim();
    _isEstimating = true;
    _isQuotaReached = false;
    _errorMessage = null;
    notifyListeners();

    try {
      return _savedFoodOf(text) ??
          (await _foodService.describeFood(
            text,
          )).copyWith(id: _logService.newFoodLogId());
    } on FoodScanException catch (e) {
      _isQuotaReached = e.code == FoodScanErrorCode.quotaExceeded;
      _errorMessage = e.message;
    } on NutritionLogException catch (e) {
      _errorMessage = e.message;
    } catch (e, stackTrace) {
      debugPrint('describe food failed: $e\n$stackTrace');
      _errorMessage = _failedMessage;
    } finally {
      _isEstimating = false;
      notifyListeners();
    }
    return null;
  }

  void markLogged(String id) {
    _loggedIds.add(id);
    _text = '';
    _inputRevision++;
    notifyListeners();
  }

  Future<void> remove(String id) async {
    _errorMessage = null;
    try {
      await _logService.deleteFoodLog(id);
    } on NutritionLogException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  FoodModel? _savedFoodOf(String text) {
    final serving = _savedServingOf(text);
    if (serving == null) return null;
    final userId = _logService.userId;
    if (userId == null) throw NutritionLogException('Please sign in again.');
    return serving.toFoodModel(
      id: _logService.newFoodLogId(),
      userId: userId,
      createdAt: DateTime.now(),
    );
  }

  CatalogFood? _savedServingOf(String text) {
    final exact = _createdFoodNamed(text);
    if (exact != null) return exact;

    final match = _servingsPattern.firstMatch(text);
    if (match == null) return null;
    final servings = double.parse(match.group(1)!);
    final food = _createdFoodNamed(match.group(2)!);
    if (food == null || servings <= 0) return null;
    final portion = PortionSelection(
      serving: food.serving,
      weightG: food.weightG,
      servings: servings,
    );
    return food.scaled(portion.factor, serving: portion.servingLabel);
  }

  CatalogFood? _createdFoodNamed(String name) {
    final wanted = _nameKey(name);
    for (final food in _customFoods) {
      if (!CustomFoodService.isEstimate(food) &&
          _nameKey(food.name) == wanted) {
        return food.catalog;
      }
    }
    return null;
  }

  static String _nameKey(String name) =>
      name.trim().toLowerCase().replaceFirst(RegExp(r's$'), '');

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _customSubscription?.cancel();
    super.dispose();
  }
}
