import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/dates/date_change_direction.dart';
import 'package:floww/config/utils/dates/day_rollover_timer.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/nutrition/models/diet_plan.dart';
import 'package:floww/core/nutrition/models/flow_category.dart';
import 'package:floww/core/nutrition/models/macro_nutrient.dart';
import 'package:floww/core/nutrition/models/meal_schedule.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/micronutrient.dart';
import 'package:floww/core/nutrition/models/nutrition_day.dart';
import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/services/diet_plan_service.dart';
import 'package:floww/core/nutrition/services/meal_schedule_service.dart';
import 'package:floww/core/nutrition/services/nutrition_goal_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/view_models/nutrition_labels.dart';
import 'package:floww/config/constants/app_features.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';

enum NutritionDayStatus { past, today, future }

class NutritionViewModel extends ChangeNotifier {
  NutritionViewModel(this._logService, this._dietPlanService, this._goalService)
    : _selectedDate = AppDateUtils.dateOnly(DateTime.now()) {
    _watchGoal();
    _watchSelectedDay();
    _scheduleService.schedule.addListener(notifyListeners);
    _scheduleService.restore();
    _dayRollover = DayRolloverTimer(_onNewDay);
    _dietPlan = _dietPlanService.cachedProgress;
    _dietPlanLoaded = _dietPlan != null;
    loadDietPlan();
  }

  static const int _selectableRangeDays = 5 * 365;
  static const int _weekdayReferenceDays = 6;
  static const int _excellentPoints = 20;
  static const int _greatPoints = 12;

  final NutritionLogService _logService;
  final DietPlanService _dietPlanService;
  final NutritionGoalService _goalService;
  final MealScheduleService _scheduleService = MealScheduleService.instance;

  NutritionGoal _goal = NutritionGoal.defaults;

  DateTime _selectedDate;
  DateChangeDirection _dateDirection = DateChangeDirection.forward;
  late NutritionDay _day = NutritionDay(date: _selectedDate, goal: _goal);
  bool _isLoading = true;
  String? _errorMessage;
  DietPlanProgress? _dietPlan;
  bool _dietPlanLoaded = false;
  StreamSubscription<NutritionLogs>? _daySubscription;
  StreamSubscription<NutritionGoal>? _goalSubscription;
  Timer? _staleTimer;
  late final DayRolloverTimer _dayRollover;
  bool _disposed = false;

  NutritionGoal get goal => _goal;

  DateTime get selectedDate => _selectedDate;

  DateChangeDirection get dateDirection => _dateDirection;

  DateTime get _today => AppDateUtils.dateOnly(DateTime.now());

  int? _firstRecordYear;

  Future<int> firstRecordYear() async {
    final cached = _firstRecordYear;
    if (cached != null) return cached;
    final first = await _logService.fetchFirstLogDate();
    return _firstRecordYear = (first ?? _today).year;
  }

  DateTime get firstSelectableDate =>
      AppDateUtils.addDays(_today, -_selectableRangeDays);

  DateTime get lastSelectableDate =>
      AppDateUtils.addDays(_today, _selectableRangeDays);

  bool get canGoPrevious => _selectedDate.isAfter(firstSelectableDate);

  bool get canGoNext => _selectedDate.isBefore(lastSelectableDate);

  NutritionDayStatus get dayStatus => _statusOf(_day.date);

  NutritionDayStatus _statusOf(DateTime date) {
    final today = _today;
    if (AppDateUtils.isSameDay(date, today)) {
      return NutritionDayStatus.today;
    }
    return date.isAfter(today)
        ? NutritionDayStatus.future
        : NutritionDayStatus.past;
  }

  NutritionDay get day => _day;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get canLog => dayStatus != NutritionDayStatus.past;

  bool get showDetails => dayStatus == NutritionDayStatus.today || _day.hasLogs;

  bool get showEmptyState => !_isLoading && !showDetails;

  bool get showStartTracking =>
      dayStatus == NutritionDayStatus.today && !_day.hasFood;

  bool get showFlowImpact => dayStatus == NutritionDayStatus.past;

  bool get showDietPlan =>
      AppFeatures.dietPlan &&
      dayStatus == NutritionDayStatus.today &&
      _day.hasFood &&
      _dietPlanLoaded;

  String get titlePrefix => _statusOf(_selectedDate) == NutritionDayStatus.today
      ? 'Today\'s'
      : '${AppDateUtils.weekdayName(_selectedDate)}\'s';

  String get dateLabel => AppDateUtils.dayMonth(
    _selectedDate,
    withYear: _selectedDate.year != _today.year,
  );

  String get weekRangeLabel {
    final start = AppDateUtils.startOfWeek(_selectedDate);
    final end = AppDateUtils.endOfWeek(_selectedDate);
    return '${AppDateUtils.dayMonth(start)} — ${AppDateUtils.dayMonth(end)}';
  }

  String get _dayReference {
    final date = _day.date;
    final distance = AppDateUtils.daysBetween(_today, date).abs();
    return distance <= _weekdayReferenceDays
        ? AppDateUtils.weekdayName(date)
        : AppDateUtils.dayMonth(date);
  }

  String get readOnlyLabel {
    final date = _day.date;
    final isYesterday = AppDateUtils.isSameDay(
      date,
      AppDateUtils.addDays(_today, -1),
    );
    final reference = AppDateUtils.relativeDay(date);
    return '${isYesterday ? '$reference\'s' : reference} — historical data '
        '(read-only)';
  }

  String get emptyTitle => dayStatus == NutritionDayStatus.past
      ? 'Nothing logged'
      : 'Nothing logged yet';

  String get emptyMessage => switch (dayStatus) {
    NutritionDayStatus.future =>
      'This date is in the future. Plan your meals ahead or come back on '
          '$_dayReference to log your nutrition.',
    NutritionDayStatus.today =>
      'Scan your meal or tap Log Food to start tracking today\'s nutrition.',
    NutritionDayStatus.past =>
      'No meals were logged on $_dayReference. Past days are read-only so '
          'your FLOWW Points stay fair.',
  };

  String get tipTitle => switch (dayStatus) {
    NutritionDayStatus.future => 'Plan Ahead',
    NutritionDayStatus.today => 'Scan Tip',
    NutritionDayStatus.past => 'Stay Consistent',
  };

  String get tipMessage => switch (dayStatus) {
    NutritionDayStatus.future =>
      'Pre-logging meals for upcoming days helps you stay on track with your '
          'calorie and macro goals.',
    NutritionDayStatus.today =>
      'Snap your plate before you start eating. A full plate gives WAVE the '
          'most accurate portion estimate.',
    NutritionDayStatus.past =>
      'Logging every day keeps your weekly averages and WAVE insights '
          'accurate.',
  };

  String get calorieGoalLabel => NumberFormatter.grouped(goal.calories);

  String get proteinGoalLabel => '${goal.proteinG}g';

  String get carbsGoalLabel => '${goal.carbsG}g';

  String get fatsGoalLabel => '${goal.fatsG}g';

  String get caloriesConsumedLabel => NutritionLabels.number(_day.calories);

  String get caloriesRemainingLabel =>
      NutritionLabels.number(math.max(0, goal.calories - _day.calories));

  double get calorieProgress => _day.calories / goal.calories;

  String get calorieShareLabel =>
      '${NutritionLabels.percent(calorieProgress)} of goal';

  List<MacroProgressItem> get macros => [
    for (final macro in MacroNutrient.values)
      MacroProgressItem(
        tone: switch (macro) {
          MacroNutrient.protein => NutrientTone.protein,
          MacroNutrient.carbs => NutrientTone.carbs,
          MacroNutrient.fats => NutrientTone.fats,
        },
        label: macro.label,
        icon: macro.icon,
        amountLabel: NutritionLabels.number(_day.macroSplit.gramsOf(macro)),
        goalLabel: '/${_day.goalGramsOf(macro)}g',
        percentLabel: NutritionLabels.percent(_macroProgress(macro)),
        progress: _macroProgress(macro),
      ),
    MacroProgressItem(
      tone: NutrientTone.fiber,
      label: 'Fiber',
      icon: AppIcons.fiber,
      amountLabel: NutritionLabels.number(_day.fiberG),
      goalLabel: '/${goal.fiberG}g',
      percentLabel: NutritionLabels.percent(_day.fiberG / goal.fiberG),
      progress: _day.fiberG / goal.fiberG,
    ),
    MacroProgressItem(
      tone: NutrientTone.sugar,
      label: 'Sugar',
      icon: AppIcons.sugars,
      amountLabel: NutritionLabels.number(_day.sugarG),
      goalLabel: '/${goal.sugarG}g max',
      percentLabel: NutritionLabels.percent(_day.sugarG / goal.sugarG),
      progress: _day.sugarG / goal.sugarG,
      isOverLimit: _day.sugarG > goal.sugarG,
    ),
  ];

  double _macroProgress(MacroNutrient macro) =>
      _day.macroSplit.gramsOf(macro) / _day.goalGramsOf(macro);

  MicronutrientTileItem get water => MicronutrientTileItem(
    kind: MicronutrientKind.water,
    label: 'Water',
    valueLabel: NutritionLabels.liters(_day.waterMl),
    goalLabel: '/${NutritionLabels.liters(goal.waterMl.toDouble())}L',
    percentLabel: NutritionLabels.percent(_day.waterMl / goal.waterMl),
    progress: _day.waterMl / goal.waterMl,
  );

  List<MicronutrientRowItem> get limitNutrients => [
    MicronutrientRowItem(
      kind: MicronutrientKind.sodium,
      label: 'Sodium',
      amountLabel: NutritionLabels.milligrams(_day.sodiumMg),
      goalLabel: '${NumberFormatter.grouped(goal.sodiumMg)}mg max',
      progress: _day.sodiumMg / goal.sodiumMg,
      isOverLimit: _day.sodiumMg > goal.sodiumMg,
    ),
  ];

  List<MicronutrientRowItem> get micronutrients => [
    for (final nutrient in Micronutrient.values) _micronutrientRow(nutrient),
  ];

  String get micronutrientsSummaryLabel {
    final met = Micronutrient.values
        .where((n) => _day.micronutrientTotal(n) >= n.dailyValue)
        .length;
    return '$met of ${Micronutrient.values.length} vitamins & minerals met';
  }

  String? get micronutrientsNote {
    final missing = _day.foodsWithoutMicronutrients;
    if (missing == 0) return null;
    return 'No vitamin or mineral data for '
        '${NutritionLabels.count(missing, 'food', 'foods')} yet. New foods can '
        'take a moment to fill in, and quick entries only count macros.';
  }

  MicronutrientRowItem _micronutrientRow(Micronutrient nutrient) {
    final amount = _day.micronutrientTotal(nutrient);
    final unit = nutrient.unit.label;
    return MicronutrientRowItem(
      label: nutrient.label,
      amountLabel: '${NutritionLabels.micro(amount)}$unit',
      goalLabel: '${NutritionLabels.micro(nutrient.dailyValue)}$unit',
      progress: amount / nutrient.dailyValue,
    );
  }

  MealSchedule get _schedule => _scheduleService.current;

  int get mealsPerDay => _schedule.mealsPerDay;

  String get mealsPerDayLabel => '$mealsPerDay meals';

  List<MealCountOption> get mealCountOptions => [
    for (final count in MealSchedule.options)
      MealCountOption(
        count: count,
        label: count == MealSchedule.defaultMeals
            ? '$count meals a day (default)'
            : '$count meals a day',
        isSelected: count == mealsPerDay,
      ),
  ];

  Future<void> setMealsPerDay(int count) =>
      _scheduleService.setMealsPerDay(count);

  List<MealBreakdownItem> get meals {
    final targets = _schedule.calorieTargets(goal.calories);
    return [
      for (final meal in _schedule.mealsWith(_day.loggedMeals))
        _mealItem(meal, targets[meal]),
    ];
  }

  MealBreakdownItem _mealItem(MealType meal, int? target) {
    final count = _day.logsFor(meal).length;
    final calories = _day.caloriesFor(meal);
    final targetLabel = target == null
        ? null
        : 'Target ${NutritionLabels.kcal(target.toDouble())}';
    final emptyHint = canLog ? 'Tap to add food' : 'Nothing logged';
    final share = target == null || target == 0
        ? (_day.calories == 0 ? 0.0 : calories / _day.calories)
        : calories / target;
    return MealBreakdownItem(
      meal: meal,
      subtitle: count == 0
          ? [?targetLabel, emptyHint].join(' · ')
          : NutritionLabels.count(count, 'item', 'items'),
      caloriesLabel: NutritionLabels.kcal(calories),
      shareLabel: target == null
          ? 'Extra meal'
          : 'of ${NutritionLabels.kcal(target.toDouble())}',
      share: share,
      hasItems: count > 0,
    );
  }

  int get flowPoints => _day.totalFlowPoints;

  int get flowPointsMax => FlowCategory.dailyMax;

  String get flowPointsHeadline {
    if (flowPoints >= _excellentPoints) return 'Excellent';
    if (flowPoints >= _greatPoints) return 'Great';
    return flowPoints > 0 ? 'Good start' : '';
  }

  String get flowPointsMessage {
    final dayWord = dayStatus == NutritionDayStatus.today
        ? 'today'
        : 'that day';
    if (flowPoints == 0) {
      return canLog
          ? 'Log your first meal to start building your nutrition FLOWW points.'
          : 'No nutrition FLOWW points were earned that day.';
    }
    if (flowPoints >= _excellentPoints) {
      return 'You\'re making excellent nutritional choices $dayWord.';
    }
    if (flowPoints >= _greatPoints) {
      return 'You\'re on track — keep your macros balanced $dayWord.';
    }
    return 'Every meal you log adds more FLOWW points.';
  }

  String get flowImpactMaxLabel => '+${FlowCategory.dailyMax} FLOWW';

  String get flowPointsInfoMessage =>
      'Your nutrition log earns FLOWW Points ($flowPoints/$flowPointsMax). '
      'Every meal you log brings you closer to your daily FLOWW Score goal.\n'
      'Above $_excellentPoints is excellent — keep it up!';

  String get flowPointsTotalLabel => NutritionLabels.points(flowPoints);

  List<FlowPointRow> get flowPointRows => [
    for (final category in FlowCategory.values)
      if (_hasFlowData(category))
        FlowPointRow(
          label: category.label,
          detail: _flowDetail(category),
          pointsLabel: NutritionLabels.points(_day.pointsFor(category)),
          progress: _day.pointsFor(category) / category.maxPerDay,
        ),
  ];

  bool _hasFlowData(FlowCategory category) => switch (category) {
    FlowCategory.calories => _day.calories > 0,
    FlowCategory.protein => _day.proteinG > 0,
    FlowCategory.carbs => _day.carbsG > 0,
    FlowCategory.fats => _day.fatG > 0,
    FlowCategory.water => _day.waterMl > 0,
    FlowCategory.fiber => _day.fiberG > 0,
    FlowCategory.mealTiming => _day.loggedMeals.isNotEmpty,
    FlowCategory.sugar => _day.sugarG > 0,
    FlowCategory.sodium => _day.sodiumMg > 0,
  };

  String _flowDetail(FlowCategory category) => switch (category) {
    FlowCategory.calories =>
      '${NutritionLabels.number(_day.calories)} / '
          '${NumberFormatter.grouped(goal.calories)} kcal',
    FlowCategory.protein =>
      '${NutritionLabels.grams(_day.proteinG)} / ${goal.proteinG}g · '
          '${NutritionLabels.percent(_day.proteinG / goal.proteinG)}',
    FlowCategory.carbs =>
      '${NutritionLabels.grams(_day.carbsG)} / ${goal.carbsG}g',
    FlowCategory.fats => '${NutritionLabels.grams(_day.fatG)} / ${goal.fatsG}g',
    FlowCategory.water =>
      '${NutritionLabels.liters(_day.waterMl)} / '
          '${NutritionLabels.liters(goal.waterMl.toDouble())}L · '
          '${NutritionLabels.percent(_day.waterMl / goal.waterMl)}',
    FlowCategory.fiber =>
      '${NutritionLabels.grams(_day.fiberG)} / ${goal.fiberG}g',
    FlowCategory.mealTiming =>
      '${_day.loggedMeals.length} of $mealsPerDay meals logged',
    FlowCategory.sugar =>
      '${NutritionLabels.grams(_day.sugarG)} / ${goal.sugarG}g limit',
    FlowCategory.sodium =>
      '${NutritionLabels.milligrams(_day.sodiumMg)} / '
          '${NumberFormatter.grouped(goal.sodiumMg)}mg limit',
  };

  String get dietPlanNextLabel {
    final plan = _dietPlan;
    if (plan == null) return 'Start your 30-day plan';
    if (plan.isFinished) return 'Plan complete · Start a new 30 days';
    return 'Next: Day ${plan.currentDayNumber.clamp(1, DietPlan.lengthDays)}';
  }

  String get dietPlanDaysLabel {
    final plan = _dietPlan;
    if (plan == null) {
      return '${DietPlan.lengthDays} days · built from your goals';
    }
    return '${plan.completedDays.length}/${DietPlan.lengthDays} days done';
  }

  String get dietPlanPercentLabel =>
      NutritionLabels.percent(_dietPlan?.completion ?? 0);

  double get dietPlanProgress => _dietPlan?.completion ?? 0;

  void previousDay() {
    if (canGoPrevious) _setDate(AppDateUtils.addDays(_selectedDate, -1));
  }

  void nextDay() {
    if (canGoNext) _setDate(AppDateUtils.addDays(_selectedDate, 1));
  }

  void selectDate(DateTime date) => _setDate(AppDateUtils.dateOnly(date));

  Future<void> loadDietPlan() async {
    if (!AppFeatures.dietPlan) return;
    try {
      _dietPlan = await _dietPlanService.loadProgress(
        targetCalories: goal.calories,
      );
    } catch (e) {
      debugPrint('loadDietPlan failed: $e');
      _dietPlan = null;
    }
    _dietPlanLoaded = true;
    notifyListeners();
  }

  void _onNewDay() {
    final previousDay = AppDateUtils.addDays(_today, -1);
    if (AppDateUtils.isSameDay(_selectedDate, previousDay)) {
      _setDate(_today);
    } else {
      notifyListeners();
    }
    loadDietPlan();
  }

  void _setDate(DateTime date) {
    if (AppDateUtils.isSameDay(date, _selectedDate)) return;
    _dateDirection = date.isAfter(_selectedDate)
        ? DateChangeDirection.forward
        : DateChangeDirection.backward;
    _selectedDate = date;
    _watchSelectedDay();
    notifyListeners();
  }

  void _watchGoal() {
    _goalSubscription = _goalService.watch().listen((goal) {
      if (goal.calories == _goal.calories &&
          goal.proteinG == _goal.proteinG &&
          goal.waterMl == _goal.waterMl) {
        return;
      }
      _goal = goal;
      _watchSelectedDay();
      loadDietPlan();
      notifyListeners();
    }, onError: (Object error) => debugPrint('nutrition goal failed: $error'));
  }

  void _watchSelectedDay() {
    _daySubscription?.cancel();
    final date = _selectedDate;
    _staleTimer?.cancel();
    if (!AppDateUtils.isSameDay(_day.date, date)) {
      _staleTimer = Timer(
        AppMotion.contentHeightHold,
        () => _dropStaleDay(date),
      );
    }
    _daySubscription = _logService
        .watchLogs(date, AppDateUtils.addDays(date, 1))
        .listen(
          (logs) {
            _staleTimer?.cancel();
            _day = NutritionDay(
              date: date,
              goal: goal,
              foodLogs: logs.foods,
              waterLogs: logs.waters,
            );
            _isLoading = false;
            notifyListeners();
          },
          onError: (Object error) {
            debugPrint('watch nutrition day failed: $error');
            _isLoading = false;
            _errorMessage = 'Could not load your nutrition logs.';
            notifyListeners();
          },
        );
  }

  void _dropStaleDay(DateTime date) {
    if (!AppDateUtils.isSameDay(_selectedDate, date)) return;
    if (AppDateUtils.isSameDay(_day.date, date)) return;
    _day = NutritionDay(date: date, goal: goal);
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _dayRollover.cancel();
    _daySubscription?.cancel();
    _scheduleService.schedule.removeListener(notifyListeners);
    _goalSubscription?.cancel();
    _staleTimer?.cancel();
    super.dispose();
  }
}
