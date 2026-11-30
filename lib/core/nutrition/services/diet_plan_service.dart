import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/nutrition/models/diet_plan.dart';
import 'package:floww/core/nutrition/models/food_log.dart';
import 'package:floww/core/nutrition/services/diet_plan_menu_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/settings/services/settings_service.dart';

class DietPlanProgress {
  const DietPlanProgress({
    required this.plan,
    required this.completedDays,
    required this.currentDayNumber,
  });

  final DietPlan plan;
  final Set<int> completedDays;
  final int currentDayNumber;

  bool get isFinished => currentDayNumber > DietPlan.lengthDays;

  double get completion => completedDays.length / DietPlan.lengthDays;
}

class DietPlanService {
  DietPlanService(
    this._logService, {
    SettingsService? settingsService,
    DietPlanMenuService? menuService,
  }) : _settingsService = settingsService ?? SettingsService(),
       _menuService = menuService ?? DietPlanMenuService();

  static const double _completionThreshold = 0.8;

  static DietPlanProgress? _cachedProgress;

  final NutritionLogService _logService;
  final SettingsService _settingsService;
  final DietPlanMenuService _menuService;

  DietPlanProgress? get cachedProgress => _cachedProgress;

  Future<DietPlanProgress?> loadProgress({
    required int targetCalories,
    bool startIfMissing = false,
    bool restartIfFinished = false,
  }) async {
    final uid = _logService.userId;
    if (uid == null) {
      _cachedProgress = null;
      return null;
    }

    final today = AppDateUtils.dateOnly(DateTime.now());
    var startedAt = await _settingsService.dietPlanStartedAt();
    if (startedAt == null) {
      if (!startIfMissing) {
        _cachedProgress = null;
        return null;
      }
      startedAt = today;
      await _settingsService.setDietPlanStartedAt(today);
    } else if (restartIfFinished &&
        AppDateUtils.daysBetween(startedAt, today) >= DietPlan.lengthDays) {
      startedAt = today;
      await _settingsService.setDietPlanStartedAt(today);
    }

    final menu = await _menuService.load(
      userId: uid,
      startDate: startedAt,
      targetCalories: targetCalories,
    );
    final plan = DietPlan.generate(
      startDate: startedAt,
      targetCalories: targetCalories,
      menu: menu,
    );
    final tomorrow = AppDateUtils.addDays(today, 1);
    final until = tomorrow.isBefore(plan.endDate) ? tomorrow : plan.endDate;
    final logs = until.isAfter(plan.startDate)
        ? await _logService.fetchFoodLogs(plan.startDate, until)
        : const <FoodLog>[];

    final caloriesByDay = <int, double>{};
    for (final log in logs) {
      final dayNumber = plan.dayNumberFor(log.loggedAt);
      caloriesByDay[dayNumber] =
          (caloriesByDay[dayNumber] ?? 0) + log.macros.calories;
    }

    final completedDays = {
      for (final day in plan.days)
        if ((caloriesByDay[day.dayNumber] ?? 0) >=
            day.calories * _completionThreshold)
          day.dayNumber,
    };

    final progress = DietPlanProgress(
      plan: plan,
      completedDays: completedDays,
      currentDayNumber: plan.dayNumberFor(today),
    );
    _cachedProgress = progress;
    return progress;
  }

  Future<DietPlanProgress?> restart({required int targetCalories}) async {
    if (_logService.userId == null) return null;
    await _settingsService.setDietPlanStartedAt(
      AppDateUtils.dateOnly(DateTime.now()),
    );
    return loadProgress(targetCalories: targetCalories);
  }
}
