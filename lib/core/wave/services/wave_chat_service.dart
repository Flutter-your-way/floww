import 'package:floww/core/nutrition/models/water_log.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_definition.dart';
import 'package:floww/core/habits/models/habit_draft.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/core/nutrition/models/custom_food.dart';
import 'package:floww/core/nutrition/models/diet_plan.dart';
import 'package:floww/core/nutrition/models/food_catalog.dart';
import 'package:floww/core/nutrition/models/food_log.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/services/custom_food_service.dart';
import 'package:floww/core/nutrition/services/diet_plan_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/wave/models/wave_card_data.dart';
import 'package:floww/core/wave/models/wave_context.dart';
import 'package:floww/core/wave/models/wave_quick_action.dart';
import 'package:floww/core/workout/services/exercise_swap_finder.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class WaveChatService {
  WaveChatService({
    NutritionLogService? logService,
    DietPlanService? dietPlanService,
    WorkoutCatalogService? catalogService,
    WorkoutPlanService? planService,
    HabitService? habitService,
    CustomFoodService? customFoodService,
    WorkoutSessionService? sessionService,
  }) : _sessionService = sessionService ?? WorkoutSessionService(),
       _logService = logService ?? NutritionLogService(),
       _habitService = habitService ?? HabitService(),
       _customFoodService = customFoodService ?? CustomFoodService(),
       _catalogService = catalogService ?? WorkoutCatalogService() {
    _dietPlanService = dietPlanService ?? DietPlanService(_logService);
    _planService = planService ?? WorkoutPlanService(_catalogService);
  }

  static const double waterQuickAmountMl = 250;
  static const int _maxFlowScore = 100;
  static const String _noPlanTitle = 'No plan yet';

  static const Map<MuscleGroup, List<String>> _painKeywords = {
    MuscleGroup.shoulders: [
      'shoulder',
      'shoulders',
      'delt',
      'delts',
      'deltoid',
      'deltoids',
      'rotator',
    ],
    MuscleGroup.back: ['back', 'lat', 'lats', 'spine', 'lower back'],
    MuscleGroup.chest: ['chest', 'pec', 'pecs', 'pectoral', 'pectorals'],
    MuscleGroup.biceps: ['bicep', 'biceps', 'elbow', 'elbows'],
    MuscleGroup.triceps: ['tricep', 'triceps'],
    MuscleGroup.quadriceps: ['quad', 'quads', 'quadriceps', 'knee', 'knees'],
    MuscleGroup.hamstrings: ['hamstring', 'hamstrings'],
    MuscleGroup.glutes: ['glute', 'glutes', 'hip', 'hips'],
    MuscleGroup.calves: ['calf', 'calves', 'ankle', 'ankles'],
  };

  static final Map<MuscleGroup, RegExp> _painPatterns = {
    for (final entry in _painKeywords.entries)
      entry.key: RegExp(
        '\\b(?:${entry.value.map(RegExp.escape).join('|')})\\b',
      ),
  };

  static const List<String> _dietPlanKeywords = [
    'diet plan',
    'meal plan',
    'nutrition plan',
  ];

  final NutritionLogService _logService;
  final HabitService _habitService;
  final CustomFoodService _customFoodService;
  final WorkoutSessionService _sessionService;
  final WorkoutCatalogService _catalogService;
  late final DietPlanService _dietPlanService;
  late final WorkoutPlanService _planService;

  static String _catchUpDetailOf(WorkoutPlanEntity plan) =>
      'Catch-up for ${AppDateUtils.shortWeekday(plan.date)} · '
      '${plan.durationMinutes}m';

  String greetingFor(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  WaveDailyBrief briefOf(WaveContext context) {
    final workout = context.workout;
    final nutrition = context.nutrition;
    final completed = context.snapshot.completedWorkout;

    return WaveDailyBrief(
      greeting: greetingFor(DateTime.now()),
      userName: context.hasName ? context.firstName : 'there',
      flowScore: context.flowScore,
      modeLabel: context.snapshot.flowMode.mode.name.toUpperCase(),
      workoutTitle:
          context.todayCatchUp?.name ??
          workout?.title ??
          completed?.title ??
          (context.isRestDay ? 'Rest day' : _noPlanTitle),
      workoutDetail: context.todayCatchUp != null
          ? _catchUpDetailOf(context.todayCatchUp!)
          : workout != null
          ? '${workout.durationLabel} · ${workout.intensityLabel}'
          : completed != null
          ? 'Done for today'
          : context.isRestDay
          ? 'No session scheduled'
          : 'Ask me to build one',
      calories: nutrition.calorieGoal,
      proteinDetail: 'Protein ${nutrition.proteinG}/${context.goal.proteinG}g',
      focusItems: _focusItemsOf(context),
    );
  }

  List<WavePlanItem> planItemsOf(WaveContext context) {
    final nutrition = context.nutrition;
    final waterLeft = context.waterRemainingMl;
    final mealGoalReached =
        nutrition.calorieGoal > 0 &&
        nutrition.totalCalories >= nutrition.calorieGoal;

    return [
      _workoutPlanItemOf(context),
      WavePlanItem(
        icon: AppIcons.meal,
        label: 'MEAL',
        title: mealGoalReached
            ? 'Goal reached'
            : MealType.forTime(DateTime.now()).label,
        detail:
            '${nutrition.totalCalories} / ${nutrition.calorieGoal} kcal logged',
        actionLabel: mealGoalReached ? 'View Meals' : 'Log Meal',
        action: mealGoalReached
            ? WavePlanAction.viewMeals
            : WavePlanAction.logMeal,
      ),
      WavePlanItem(
        icon: AppIcons.water,
        label: 'WATER',
        title: waterLeft <= 0
            ? 'Goal reached'
            : '${_liters(waterLeft)}L Remaining',
        detail:
            '${_liters(context.waterMl)}L / '
            '${_liters(context.goal.waterMl.toDouble())}L target',
        actionLabel: waterLeft <= 0 ? 'View Water' : 'Log Water',
        action: waterLeft <= 0
            ? WavePlanAction.viewWater
            : WavePlanAction.logWater,
      ),
    ];
  }

  WavePlanItem _workoutPlanItemOf(WaveContext context) {
    final workout = context.workout;
    final catchUp = context.todayCatchUp;
    final completed = context.snapshot.completedWorkout;

    if (!context.hasActiveWorkout && completed != null) {
      return WavePlanItem(
        icon: AppIcons.workouts,
        label: 'WORKOUT',
        title: completed.title,
        detail: completed.completedLabel,
        actionLabel: 'View Summary',
        action: WavePlanAction.viewWorkoutSummary,
        sessionId: completed.sessionId,
      );
    }

    return WavePlanItem(
      icon: AppIcons.workouts,
      label: 'WORKOUT',
      title:
          catchUp?.name ??
          workout?.title ??
          (context.isRestDay ? 'Rest & recover' : _noPlanTitle),
      detail: catchUp != null
          ? _catchUpDetailOf(catchUp)
          : workout == null
          ? context.isRestDay
                ? 'No session scheduled for today'
                : 'Ask me to build one, or start a program'
          : '${workout.durationLabel} · ${workout.intensityLabel}',
      actionLabel: context.hasActiveWorkout
          ? 'Resume Workout'
          : catchUp != null
          ? 'Start Catch-up'
          : workout == null
          ? 'Browse Workouts'
          : 'Start Workout',
      action: context.hasActiveWorkout
          ? WavePlanAction.resumeWorkout
          : WavePlanAction.startWorkout,
    );
  }

  WaveScoreReport scoreReportOf(WaveContext context) {
    final breakdown = context.snapshot.flowScoreBreakdown;
    final factors = <WaveScoreFactor>[
      for (final component in breakdown.components)
        WaveScoreFactor(
          icon: _componentIcon(component.title),
          label: component.title,
          value: component.score,
        ),
      for (final metric in context.snapshot.recovery.metrics)
        WaveScoreFactor(
          icon: _recoveryIcon(metric.accent),
          label: metric.label,
          value: metric.hasData ? metric.percent : null,
        ),
    ];

    final potential = _potentialOf(context);
    return WaveScoreReport(
      score: context.flowScore,
      potentialLabel: _potentialLabelOf(potential),
      pointsLeft: potential - context.flowScore,
      factors: factors,
    );
  }

  WaveMealSlot currentMealSlot() => slotOf(MealType.forTime(DateTime.now()));

  MuscleGroup? painAreaOf(String text) {
    final normalized = text.toLowerCase();
    for (final entry in _painPatterns.entries) {
      if (entry.value.hasMatch(normalized)) return entry.key;
    }
    return null;
  }

  bool asksForDietPlan(String text) {
    final normalized = text.toLowerCase();
    return _dietPlanKeywords.any(normalized.contains);
  }

  WaveQuickAction? actionOf(String text) {
    final normalized = text.toLowerCase();
    for (final action in WaveQuickAction.values) {
      if (action.keywords.any(normalized.contains)) return action;
    }
    return null;
  }

  WorkoutEntryEntity? loadedBy(WaveContext context, MuscleGroup area) {
    final plan = context.plan;
    if (plan == null) return null;
    return ExerciseSwapFinder(
      planned: plan.exercises,
      catalog: const [],
      joints: ExerciseSwapFinder.jointsOf(area),
    ).hardestOn(area);
  }

  Future<WaveInjurySwap?> swapFor(
    WaveContext context, {
    required MuscleGroup area,
  }) async {
    final target = loadedBy(context, area);
    if (target == null || context.plan?.sessionId != null) return null;

    final alternative = ExerciseSwapFinder(
      planned: context.plan!.exercises,
      catalog: await _catalogService.loadExercises(),
      joints: ExerciseSwapFinder.jointsOf(area),
    ).optionsFor(target).firstOrNull;
    if (alternative == null) return null;

    return WaveInjurySwap(
      title: 'Detected: ${area.label} discomfort',
      removing: target.name,
      adding: alternative.name,
      rationale:
          '${alternative.name} keeps you training with less load on the sore '
          'spot. Stop if it still hurts, and get it checked if the pain stays.',
      removingEntryId: target.id,
      addingExerciseId: alternative.id,
    );
  }

  String painReplyOf(WaveContext context, MuscleGroup area) {
    final spot = area.label.toLowerCase();
    if (!context.hasActiveWorkout &&
        context.snapshot.completedWorkout != null) {
      return 'Today\'s session is already done, so there is nothing left to '
          'swap. Rest your $spot and tell me if the pain continues.';
    }
    if (context.plan == null) {
      return 'There is no session planned today, so nothing here will load '
          'your $spot. Rest it and tell me if the pain continues.';
    }
    final target = loadedBy(context, area);
    if (target == null) {
      return 'Nothing in today\'s plan loads your $spot directly, so there is '
          'nothing to swap. Rest it and tell me if the pain continues.';
    }
    return '${target.name} loads your $spot. Skip it today or swap it from '
        'the workout screen, and stop if anything hurts.';
  }

  Future<Map<String, Map<String, dynamic>?>?> applySwap(
    WaveContext context,
    WaveInjurySwap swap,
  ) async {
    final plan = context.plan;
    final entryId = swap.removingEntryId;
    final exerciseId = swap.addingExerciseId;
    if (plan == null || entryId == null || exerciseId == null) return null;
    if (plan.sessionId != null) return null;

    final replacement = await _catalogService.exerciseById(exerciseId);
    if (replacement == null) return null;

    final index = plan.exercises.indexWhere((entry) => entry.id == entryId);
    if (index < 0) return null;

    final original = plan.exercises[index];
    final updated = [...plan.exercises];
    updated[index] = _planService.entryFrom(
      replacement,
      section: original.section,
      sets: original.targetSets,
      reps: replacement.trackingMode == original.trackingMode
          ? original.targetReps
          : null,
      restSeconds: original.restSeconds,
    );

    final days = await _planService.planDaysOf([plan.date]);
    await _planService.savePlan(plan.copyWithExercises(updated));
    return days;
  }

  Future<String> logWater(double amountMl) =>
      _logService.addWaterLog(amountMl, DateTime.now());

  Future<void> deleteWaterLogs(List<String> ids) async {
    for (final id in ids) {
      await _logService.deleteWaterLog(id);
    }
  }

  Future<List<String>> completeHabits({String? title}) => _updateHabits(
    (habit) => _matchesHabit(habit, title?.trim().toLowerCase()),
    completed: true,
  );

  Future<List<String>> uncompleteHabits({required String title}) =>
      _updateHabits(
        (habit) => _matchesHabit(habit, title.trim().toLowerCase()),
        completed: false,
      );

  Future<List<String>> setHabitsCompleted(
    List<String> ids, {
    required bool completed,
  }) => _updateHabits((habit) => ids.contains(habit.id), completed: completed);

  Future<List<String>> _updateHabits(
    bool Function(Habit habit) matches, {
    required bool completed,
  }) async {
    final records = await _habitService.watchRecords().first;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final habits = HabitSnapshot.of(records).habitsFor(today);
    if (habits.isEmpty) return const [];

    final changedIds = <String>[];
    final updated = [
      for (final habit in habits)
        if (matches(habit) && habit.isCompleted != completed)
          () {
            changedIds.add(habit.id);
            return completed ? habit.completed() : habit.reopened();
          }()
        else
          habit,
    ];

    if (changedIds.isEmpty) return const [];
    await _habitService.saveDay(today, updated, changedIds: changedIds.toSet());
    return changedIds;
  }

  Future<String> addHabit(HabitDraft draft) => _habitService.createHabit(draft);

  Future<({HabitDefinition previous, HabitDraft saved})?> editHabit(
    String title,
    HabitDraft draft,
  ) async {
    final definition = await habitDefinition(title);
    if (definition == null) return null;
    final hasTarget = draft.target > 0;
    final metric = hasTarget ? draft.metric : definition.metric;
    final saved = HabitDraft(
      title: draft.title,
      target: hasTarget ? draft.target : definition.target,
      metric: metric,
      icon: definition.icon,
      color: definition.color,
      emoji: definition.emoji,
      schedule: definition.schedule,
      goalType: definition.goalType,
      source: definition.source.supports(metric)
          ? definition.source
          : HabitSource.manual,
      reminder: definition.reminder,
      description: definition.description,
      quitDays: definition.quitDays,
      startDate: definition.startDate,
      endDate: definition.endDate,
    );
    await _habitService.updateHabit(definition.id, saved);
    return (previous: definition, saved: saved);
  }

  Future<HabitDefinition?> deleteHabit(String title) async {
    final definition = await habitDefinition(title);
    if (definition == null) return null;
    await _habitService.deleteHabit(definition.id);
    return definition;
  }

  Future<void> deleteHabitById(String id) => _habitService.deleteHabit(id);

  Future<void> restoreHabit(HabitDefinition definition) =>
      _habitService.restoreHabit(definition);

  Future<HabitDefinition?> habitDefinition(String title) async {
    final records = await _habitService.watchRecords().first;
    final wanted = title.trim().toLowerCase();
    return records.habits
        .where(
          (definition) =>
              definition.title.toLowerCase().contains(wanted) ||
              wanted.contains(definition.title.toLowerCase()),
        )
        .firstOrNull;
  }

  Future<Habit?> logHabitAmount(String title, double amount) async {
    final wanted = title.trim().toLowerCase();
    if (wanted.isEmpty) return null;
    final habit = (await _habitsToday())
        .where((habit) => _matchesHabit(habit, wanted))
        .firstOrNull;
    if (habit == null) return null;
    await setHabitValue(habit.id, habit.value + amount);
    return habit;
  }

  Future<void> setHabitValue(String id, double value) async {
    final updated = [
      for (final habit in await _habitsToday())
        habit.id == id ? habit.copyWith(value: value) : habit,
    ];
    await _habitService.saveDay(
      AppDateUtils.dateOnly(DateTime.now()),
      updated,
      changedIds: {id},
    );
  }

  Future<List<Habit>> _habitsToday() async {
    final records = await _habitService.watchRecords().first;
    return HabitSnapshot.of(
      records,
    ).habitsFor(AppDateUtils.dateOnly(DateTime.now()));
  }

  Future<List<WaterLog>> unlogWater(
    WaveContext context,
    double amountMl,
  ) async {
    final logs = [...context.todayWaters]
      ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    final removed = <WaterLog>[];
    var total = 0.0;
    for (final log in logs) {
      if (removed.isNotEmpty && total >= amountMl) break;
      await _logService.deleteWaterLog(log.id);
      removed.add(log);
      total += log.amountMl;
    }
    return removed;
  }

  Future<void> restoreWaterLogs(List<WaterLog> logs) async {
    for (final log in logs) {
      await _logService.addWaterLog(log.amountMl, log.loggedAt);
    }
  }

  Future<void> restoreFoodLogs(List<FoodLog> logs) async {
    for (final log in logs) {
      await _logService.addFoodLog(log);
    }
  }

  Future<CustomFood> createFood(CustomFoodDraft draft) =>
      _customFoodService.create(draft);

  Future<void> deleteCustomFood(String id) => _customFoodService.delete(id);

  Future<WaveQuickFood?> findFood(WaveContext context, String name) async {
    final wanted = name.trim().toLowerCase();
    if (wanted.isEmpty) return null;

    final known = _knownFoods(context, context.customFoods);
    final exact = _exactFood(known, wanted);
    if (exact != null) return exact;

    final saved = await _customFoodService.loadFoods();
    final refreshed = saved.isEmpty ? known : _knownFoods(context, saved);
    return _exactFood(refreshed, wanted) ??
        refreshed.where((food) => _matchesName(food.name, wanted)).firstOrNull;
  }

  static List<WaveQuickFood> _knownFoods(
    WaveContext context,
    List<CustomFood> customFoods,
  ) => [
    for (final food in customFoods) WaveQuickFood.fromCatalog(food.catalog),
    for (final food in FoodCatalog.items) WaveQuickFood.fromCatalog(food),
    for (final log in context.recentLogs.reversed)
      WaveQuickFood.fromLoggedFood(log.food),
  ];

  static WaveQuickFood? _exactFood(List<WaveQuickFood> foods, String wanted) =>
      foods
          .where((food) => food.name.trim().toLowerCase() == wanted)
          .firstOrNull;

  Future<List<String>> logFood(
    WaveQuickFood food,
    WaveMealSlot slot, {
    int servings = 1,
  }) => logFoods([for (var index = 0; index < servings; index++) food], slot);

  Future<void> deleteFoodLogs(List<String> ids) async {
    for (final id in ids) {
      await _logService.deleteFoodLog(id);
    }
  }

  Future<FoodLog?> unlogFood(WaveContext context, String name) async {
    final wanted = name.trim().toLowerCase();
    final logs = [...context.todayFoods]
      ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));

    for (final log in logs) {
      if (_matchesName(log.food.name, wanted)) {
        await _logService.deleteFoodLog(log.id);
        return log;
      }
    }
    return null;
  }

  Future<({WorkoutSessionEntity session, bool isNew})?> startWorkout(
    WaveContext context,
  ) async {
    final plan = context.plan ?? context.todayCatchUp;
    if (plan == null) return null;

    final today = AppDateUtils.dateOnly(DateTime.now());
    final existing = await _sessionService.loadInProgressSession(today);
    if (existing != null) return (session: existing, isNew: false);

    final session = await _sessionService.startSession(plan, on: today);
    await _planService.linkSession(plan.date, session.id);
    return (session: session, isNew: true);
  }

  Future<WorkoutSessionEntity?> completeWorkout() async {
    final today = AppDateUtils.dateOnly(DateTime.now());
    final session = await _sessionService.loadInProgressSession(today);
    if (session == null) return null;

    final logged = session.withPlannedSetsLogged(DateTime.now());
    await _sessionService.completeSession(
      logged.copyWith(durationSeconds: logged.activeSeconds),
    );
    return session;
  }

  Future<WorkoutSessionEntity?> cancelWorkout() async {
    final today = AppDateUtils.dateOnly(DateTime.now());
    final session = await _sessionService.loadInProgressSession(today);
    if (session == null) return null;
    await _discard(session);
    return session;
  }

  Future<bool> unstartWorkout(String id) async {
    final session = await _sessionService.loadSession(id);
    if (session == null || !session.isInProgress) return false;
    await _discard(session);
    return true;
  }

  Future<void> _discard(WorkoutSessionEntity session) async {
    await _sessionService.cancelSession(session.id);
    if (session.isManual) return;
    await _planService.unlinkSession(session.scheduledDate);
  }

  Future<void> restoreSession(WorkoutSessionEntity session) async {
    await _sessionService.restoreSession(session);
    if (session.isManual) return;
    await _planService.linkSession(session.scheduledDate, session.id);
  }

  static bool _matchesName(String value, String wanted) {
    final name = value.toLowerCase();
    return name.contains(wanted) || wanted.contains(name);
  }

  static bool _matchesHabit(Habit habit, String? wanted) {
    if (wanted == null || wanted.isEmpty) return true;
    return habit.title.toLowerCase().contains(wanted) ||
        wanted.contains(habit.title.toLowerCase());
  }

  Future<List<String>> logFoods(
    List<WaveQuickFood> foods,
    WaveMealSlot slot,
  ) async {
    final userId = _logService.userId;
    if (userId == null || foods.isEmpty) return const [];

    final now = DateTime.now();
    final meal = _mealTypeOf(slot);
    final ids = <String>[];

    for (final food in foods) {
      final id = _logService.newFoodLogId();
      final catalog = food.catalog;
      final template = food.template;
      final model = catalog != null
          ? catalog.toFoodModel(id: id, userId: userId, createdAt: now)
          : template?.copyWith(id: id, createdAt: now);
      if (model == null) continue;

      await _logService.addFoodLog(
        FoodLog(food: model, mealType: meal, loggedAt: now),
      );
      ids.add(id);
    }

    return ids;
  }

  Future<WaveDietPlan?> ensureDietPlan(WaveContext context) async {
    final progress = await _dietPlanService.loadProgress(
      targetCalories: context.goal.calories,
      startIfMissing: true,
      restartIfFinished: true,
    );
    if (progress == null) return null;

    final day = progress.plan.days.firstWhere(
      (day) => day.dayNumber == progress.currentDayNumber,
      orElse: () => progress.plan.days.first,
    );

    return WaveDietPlan(
      title: '${DietPlan.lengthDays}-Day Diet Plan Ready',
      description:
          'Your plan targets '
          '${progress.plan.targetCalories} kcal a day and is on your Nutrition '
          'screen. Here is day ${day.dayNumber}.',
      meals: [
        for (final meal in day.meals)
          WaveDietMeal(
            icon: slotOf(meal.mealType).icon,
            name: meal.name,
            calories: meal.calories,
          ),
      ],
    );
  }

  static String _liters(double ml) => (ml / 1000).toStringAsFixed(1);

  static String _potentialLabelOf(int potential) => potential >= _maxFlowScore
      ? 'Could be $_maxFlowScore'
      : 'Could be $potential+';

  static int _potentialOf(WaveContext context) {
    final breakdown = context.snapshot.flowScoreBreakdown;
    final reachable = context.flowScore + breakdown.pointsLeftPercent;
    return reachable.clamp(context.flowScore, _maxFlowScore);
  }

  static List<String> _focusItemsOf(WaveContext context) {
    final items = <String>[];
    final workout = context.workout;
    if (workout != null) items.add('Complete ${workout.title}');

    final proteinLeft = context.proteinRemainingG;
    if (proteinLeft > 0) items.add('Hit ${proteinLeft}g more protein');

    final waterLeft = context.waterRemainingMl;
    if (waterLeft > 0) items.add('Drink ${_liters(waterLeft)}L more water');

    final habitsLeft = context.snapshot.habits
        .where((habit) => !habit.completed)
        .length;
    if (habitsLeft > 0) items.add('Finish $habitsLeft habits');

    if (items.isEmpty) items.add('Everything is done. Enjoy the recovery');
    return items;
  }

  static IconData _componentIcon(String title) => switch (title) {
    'Workout' => AppIcons.workouts,
    'Habit Completion' => AppIcons.habits,
    'Nutrition' => AppIcons.nutrition,
    _ => AppIcons.insight,
  };

  static IconData _recoveryIcon(RecoveryMetricAccent accent) =>
      switch (accent) {
        RecoveryMetricAccent.sleep => AppIcons.sleep,
        RecoveryMetricAccent.hrv => AppIcons.hrv,
        RecoveryMetricAccent.energy => AppIcons.bolt,
      };

  static WaveMealSlot slotOf(MealType meal) => switch (meal) {
    MealType.breakfast => WaveMealSlot.breakfast,
    MealType.lunch => WaveMealSlot.lunch,
    MealType.dinner => WaveMealSlot.dinner,
    MealType.morningSnack || MealType.snacks => WaveMealSlot.snack,
  };

  static MealType _mealTypeOf(WaveMealSlot slot) => switch (slot) {
    WaveMealSlot.breakfast => MealType.breakfast,
    WaveMealSlot.lunch => MealType.lunch,
    WaveMealSlot.dinner => MealType.dinner,
    WaveMealSlot.snack => MealType.snacks,
  };
}
