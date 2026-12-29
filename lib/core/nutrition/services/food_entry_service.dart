import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/nutrition/models/food_catalog.dart';
import 'package:floww/core/nutrition/models/food_log.dart';
import 'package:floww/core/nutrition/models/food_model.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';

class FoodEntryService {
  FoodEntryService(this._logService);

  final NutritionLogService _logService;

  Future<FoodLog> add(
    FoodModel food, {
    required DateTime date,
    required MealType meal,
  }) async {
    final log = FoodLog(
      food: food,
      mealType: meal,
      loggedAt: AppDateUtils.atTimeOf(date, DateTime.now()),
    );
    await _logService.addFoodLog(log);
    return log;
  }

  Future<FoodLog> addServing(
    CatalogFood food, {
    required DateTime date,
    required MealType meal,
  }) async {
    final userId = _logService.userId;
    if (userId == null) throw NutritionLogException('Please sign in again.');
    return add(
      food.toFoodModel(
        id: _logService.newFoodLogId(),
        userId: userId,
        createdAt: DateTime.now(),
      ),
      date: date,
      meal: meal,
    );
  }

  Future<FoodLog> repeat(FoodLog log, {required DateTime date}) async {
    if (_logService.userId == null) {
      throw NutritionLogException('Please sign in again.');
    }
    return add(
      log.food.copyWith(
        id: _logService.newFoodLogId(),
        createdAt: DateTime.now().toUtc(),
      ),
      date: date,
      meal: log.mealType,
    );
  }
}
