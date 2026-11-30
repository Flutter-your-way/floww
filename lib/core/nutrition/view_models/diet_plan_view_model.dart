import 'package:flutter/foundation.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/nutrition/models/diet_plan.dart';
import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/services/diet_plan_service.dart';
import 'package:floww/core/nutrition/services/nutrition_goal_service.dart';
import 'package:floww/core/nutrition/view_models/nutrition_labels.dart';

class DietPlanViewModel extends ChangeNotifier {
  DietPlanViewModel(this._planService, this._goalService) {
    load();
  }

  final DietPlanService _planService;
  final NutritionGoalService _goalService;
  NutritionGoal _goal = NutritionGoal.defaults;
  DietPlanProgress? _progress;
  bool _isLoading = true;
  String? _errorMessage;
  int? _expandedDay;
  bool _disposed = false;
  bool _isRestarting = false;

  bool get isLoading => _isLoading;

  bool get hasPlan => _progress != null;

  bool get isFinished => _progress?.isFinished ?? false;

  bool get isRestarting => _isRestarting;

  String get finishedTitle => 'You finished your 30-day plan';

  String get finishedMessage =>
      _errorMessage ??
      'WAVE builds a fresh 30 days from your current calorie target. '
          'Your logged meals stay in your history.';

  String get restartLabel => 'Start a new 30 days';

  String get emptyMessage =>
      _errorMessage ?? 'Sign in to get your 30-day WAVE diet plan.';

  DietPlan get _plan => _progress!.plan;

  String get createdLabel =>
      'Created ${AppDateUtils.monthDayYear(_plan.startDate)} · '
      '${NumberFormatter.grouped(_plan.targetCalories)} kcal/day target';

  String get progressLabel =>
      '${_progress!.completedDays.length} / ${DietPlan.lengthDays} days completed';

  String get percentLabel => NutritionLabels.percent(_progress!.completion);

  double get progress => _progress!.completion;

  String get startLabel => 'Day 1';

  String get endLabel => 'Day ${DietPlan.lengthDays}';

  List<DietPlanDayItem> get days => [
    for (final day in _plan.days)
      DietPlanDayItem(
        dayNumber: day.dayNumber,
        caloriesLabel: '${NumberFormatter.grouped(day.calories)} kcal total',
        isCompleted: _progress!.completedDays.contains(day.dayNumber),
        isMissed:
            day.dayNumber < _progress!.currentDayNumber &&
            !_progress!.completedDays.contains(day.dayNumber),
        isToday: day.dayNumber == _progress!.currentDayNumber,
        isExpanded: day.dayNumber == _expandedDay,
        proteinLabel: '${day.proteinG}g',
        carbsLabel: '${day.carbsG}g',
        fatLabel: '${day.fatG}g',
        meals: [
          for (final meal in day.meals)
            DietPlanMealItem(
              meal: meal.mealType,
              name: meal.name,
              macrosLabel:
                  '${_servingsLabel(meal.servings)}'
                  'P ${meal.proteinG}g   C ${meal.carbsG}g   F ${meal.fatG}g',
              caloriesLabel: '${meal.calories} kcal',
            ),
        ],
      ),
  ];

  static String _servingsLabel(double? servings) {
    if (servings == null) return '';
    final amount = servings == servings.roundToDouble()
        ? servings.toStringAsFixed(0)
        : servings.toString();
    return '$amount ${servings == 1 ? 'serving' : 'servings'} · ';
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _goal = await _goalService.load();
      _progress = await _planService.loadProgress(
        targetCalories: _goal.calories,
        startIfMissing: true,
      );
      final progress = _progress;
      if (progress != null && !progress.isFinished) {
        _expandedDay ??= progress.currentDayNumber;
      }
    } catch (e) {
      debugPrint('load diet plan failed: $e');
      _errorMessage = 'Could not load your diet plan. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> restart() async {
    if (_isRestarting) return;
    _isRestarting = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _progress = await _planService.restart(targetCalories: _goal.calories);
      _expandedDay = _progress?.currentDayNumber;
    } catch (e) {
      debugPrint('restart diet plan failed: $e');
      _errorMessage = 'Could not start a new plan. Please try again.';
    } finally {
      _isRestarting = false;
      notifyListeners();
    }
  }

  void toggleDay(int dayNumber) {
    _expandedDay = _expandedDay == dayNumber ? null : dayNumber;
    notifyListeners();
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
