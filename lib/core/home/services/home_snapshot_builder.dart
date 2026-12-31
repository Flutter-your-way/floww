import 'package:flutter/widgets.dart';

import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/achievements/services/achievements_service.dart';
import 'package:floww/core/flow_mode/models/flow_mode_change.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/flow_score/services/floww_entry_mapper.dart';
import 'package:floww/core/flow_score/services/floww_inputs_builder.dart';
import 'package:floww/core/flow_score/services/floww_score_engine.dart';
import 'package:floww/core/flow_score/view_models/floww_labels.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/habits/view_models/habit_labels.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/core/home/services/home_service.dart';
import 'package:floww/core/home/services/recovery_calculator.dart';
import 'package:floww/core/nutrition/models/nutrition_day.dart';
import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/nutrition/services/nutrition_goal_calculator.dart';
import 'package:floww/core/nutrition/view_models/nutrition_labels.dart';
import 'package:floww/core/recovery/services/muscle_recovery_service.dart';
import 'package:floww/core/workout/models/program_artwork.dart';
import 'package:floww/config/constants/app_icons.dart';

class HomeSnapshotBuilder {
  HomeSnapshotBuilder({MuscleRecoveryService? muscleRecoveryService})
    : _muscleRecoveryService = muscleRecoveryService ?? MuscleRecoveryService();

  static const int weeklyWindowDays = 7;
  static const int mealsPerDay = 3;
  static const int startingPointDays = 3;

  static const int _secondsPerMinute = 60;
  static const String _restDayMessage =
      'Walk, stretch and sleep well so your next session counts.';

  static const int _highIntensitySets = 20;
  static const String _autoStatus = 'Active today · Set by WAVE AI';
  static const String _overrideStatus = 'Active today · Set by you with WAVE';
  static const String _overrideReason = 'You asked WAVE for this mode today';
  static const int _moderateIntensitySets = 12;

  static const Map<AppThemeMode, List<String>> _modeTips = {
    AppThemeMode.flow: [
      'Train as written, top sets allowed',
      'Carb-rich meal 2–3 h before',
      'Hit your protein target',
      'Chase progressive overload',
    ],
    AppThemeMode.steady: [
      'Every set 1 rep earlier',
      'No max attempts or PRs today',
      'Normal nutrition targets',
      'Steady pace between sets',
    ],
    AppThemeMode.restore: [
      '20–30 min Zone-2 or a walk',
      'Mobility and prehab, nothing heavy',
      'Water +500 ml today',
      'Sleep target +30 min tonight',
    ],
  };

  static const FlowwScoreEngine _engine = FlowwScoreEngine();
  static const RecoveryCalculator _recoveryCalculator = RecoveryCalculator();
  static const NutritionGoalCalculator _goalCalculator =
      NutritionGoalCalculator();

  final MuscleRecoveryService _muscleRecoveryService;

  HomeSnapshot build(HomeRecords records, {required DateTime date}) {
    final today = AppDateUtils.dateOnly(date);
    final account = records.account;
    final goal = _goalOf(records);

    final habitSnapshot = HabitSnapshot.of(records.habits);
    final habits = habitSnapshot.habitsFor(today);
    final nutritionDay = _nutritionDayOf(records, today, goal);

    final completedToday = _completedSessionsOn(records.sessions, today);
    final plannedToday = [
      for (final session in completedToday)
        if (!session.isReplaced) session,
    ];
    final workoutSets = completedToday.fold<int>(
      0,
      (total, session) => total + session.totalSets,
    );

    final mealCount = records.nutrition.foods
        .where((log) => AppDateUtils.isSameDay(log.loggedAt, today))
        .length;
    final waterMl = records.nutrition.waters
        .where((log) => AppDateUtils.isSameDay(log.loggedAt, today))
        .fold<double>(0, (total, log) => total + log.amountMl);

    final floww = _engine.resolve(
      FlowwInputsBuilder.of(
        date: date,
        account: account,
        goal: goal,
        health: records.healthDays,
        foods: records.nutrition.foods,
        waters: records.nutrition.waters,
        sessions: records.sessions,
        flowHistory: records.flowHistory,
        plan: records.plan,
        isRestDay: records.isRestDay,
      ),
    );

    final todayEntry = FlowwEntryMapper.entryOf(
      floww,
      date: today,
      isActive:
          completedToday.isNotEmpty ||
          mealCount > 0 ||
          habitSnapshot.engagedOn(today),
      isRestDay: records.isRestDay,
      stored: _entryOn(records.flowHistory, today),
    );

    final recovery = _recoveryOf(records, today, floww);

    final muscleSnapshot = _muscleRecoveryService.snapshotOf(
      records.sessions,
      now: date,
    );

    final flowHistory = <DailyFlowEntry>[
      for (final entry in records.flowHistory)
        if (!AppDateUtils.isSameDay(entry.date, today)) entry,
      todayEntry,
    ];

    final startingPoint = _startingPointOf(records, today, floww);
    final displayScore = floww.score ?? startingPoint ?? 0;
    final todayLog = _logOn(records.healthDays, today);

    return HomeSnapshot(
      userName: (account.name ?? '').trim(),
      streakCount: AchievementsService.currentStreakOf(
        AchievementsService.flowByDay(flowHistory),
        today,
      ),
      flowScorePercent: floww.score ?? 0,
      displayFlowScorePercent: displayScore,
      modeReason: _modeReasonOf(floww),
      floww: floww,
      startingPoint: floww.hasScore ? null : startingPoint,
      flowScoreBreakdown: FlowScoreBreakdown(
        weeklyAveragePercent: _weeklyAverageOf(flowHistory, today),
        todayPercent: floww.score ?? 0,
        strainDebit: floww.strain.debit,
        components: _componentsOf(
          floww: floww,
          mealCount: mealCount,
          waterMl: waterMl,
          todayLog: todayLog,
        ),
      ),
      flowScoreBoosts: _boostsOf(floww),
      recovery: recovery,
      flowMode: _flowModeOf(
        floww: floww,
        records: records,
        today: today,
        todayLog: todayLog,
      ),
      habits: [for (final habit in habits) habitItemOf(habit)],
      workout: _workoutOf(records: records, recovery: recovery, today: today),
      completedWorkout: _completedWorkoutOf(plannedToday),
      restDay: _restDayOf(records, today),
      needsProgram:
          records.hasStoppedProgram &&
          records.todayPlan == null &&
          activeSessionOn(records.sessions, today) == null,
      hasTrainedBefore: _lastCompletedSession(records.sessions, today) != null,
      nutrition: NutritionSummary(
        totalCalories: nutritionDay.calories.round(),
        calorieGoal: goal.calories,
        proteinG: nutritionDay.proteinG.round(),
        carbsG: nutritionDay.carbsG.round(),
        fatsG: nutritionDay.fatG.round(),
        proteinGoalG: goal.proteinG,
        carbsGoalG: goal.carbsG,
        fatsGoalG: goal.fatsG,
      ),
      todayProgress: _progressOf(
        habits: habits,
        hasPlan: records.todayPlan != null,
        completedWorkouts: plannedToday.length,
        mealCount: mealCount,
        recovery: recovery,
      ),
      muscleRecovery: MuscleRecoveryService.dataOf(muscleSnapshot, today),
      waveInsight: _insightOf(
        floww: floww,
        records: records,
        workoutSets: workoutSets,
      ),
      todayFlowEntry: todayEntry,
    );
  }

  RecoveryDetail _recoveryOf(
    HomeRecords records,
    DateTime today,
    FlowwDay floww,
  ) {
    final detail = _recoveryCalculator.build(
      history: records.healthDays,
      date: today,
      sleepTargetHours: records.account.sleepTargetHours,
      stepsTarget: records.account.stepsTarget,
    );
    final body = floww.body.score;
    if (body == null) return detail;
    return RecoveryDetail(
      percent: body,
      levelLabel: FlowwLabels.recoveryOf(floww.recoveryBand),
      metrics: detail.metrics,
    );
  }

  int? _startingPointOf(HomeRecords records, DateTime today, FlowwDay floww) {
    final baseline = records.account.flowBaseline;
    final since = records.account.memberSince;
    if (baseline == null || baseline <= 0 || since == null) return null;
    final day = AppDateUtils.daysBetween(since.toLocal(), today);
    if (day < 0 || day >= startingPointDays) return null;
    return baseline.clamp(0, 100);
  }

  static DailyFlowEntry? _entryOn(List<DailyFlowEntry> history, DateTime day) {
    for (final entry in history) {
      if (AppDateUtils.isSameDay(entry.date, day)) return entry;
    }
    return null;
  }

  static HealthDayLog? _logOn(List<HealthDayLog> logs, DateTime day) {
    for (final log in logs) {
      if (AppDateUtils.isSameDay(log.date, day)) return log;
    }
    return null;
  }

  NutritionGoal _goalOf(HomeRecords records) =>
      _goalCalculator.build(records.account);

  NutritionDay _nutritionDayOf(
    HomeRecords records,
    DateTime today,
    NutritionGoal goal,
  ) => NutritionDay(
    date: today,
    goal: goal,
    foodLogs: records.nutrition.foods
        .where((log) => AppDateUtils.isSameDay(log.loggedAt, today))
        .toList(),
    waterLogs: records.nutrition.waters
        .where((log) => AppDateUtils.isSameDay(log.loggedAt, today))
        .toList(),
  );

  static List<WorkoutSessionEntity> _completedSessionsOn(
    List<WorkoutSessionEntity> sessions,
    DateTime day,
  ) => [
    for (final session in sessions)
      if (session.status == WorkoutSessionStatus.completed &&
          AppDateUtils.isSameDay(session.date, day))
        session,
  ];

  int _weeklyAverageOf(List<DailyFlowEntry> history, DateTime today) {
    final from = AppDateUtils.addDays(today, -(weeklyWindowDays - 1));
    var total = 0;
    var days = 0;
    for (final entry in history) {
      final day = AppDateUtils.dateOnly(entry.date);
      if (day.isBefore(from) || day.isAfter(today)) continue;
      final counted = entry.isPillarScore ? entry.hasScore : entry.hasActivity;
      if (!counted) continue;
      total += entry.score;
      days++;
    }
    return days == 0 ? 0 : (total / days).round();
  }

  List<FlowScoreComponent> _componentsOf({
    required FlowwDay floww,
    required int mealCount,
    required double waterMl,
    required HealthDayLog? todayLog,
  }) {
    final body = floww.body;
    final fuel = floww.fuel;
    final balance = floww.balance;
    final waterLiters = NutritionLabels.liters(waterMl);
    final ratio = balance.ratio;

    return [
      _componentOf(
        icon: AppIcons.sleep,
        title: 'Body',
        weight: FlowwRules.bodyWeight,
        value: body.score,
        detail: switch (body.source) {
          BodySource.wearable =>
            'HRV, sleep & resting HR · ${FlowwLabels.recoveryOf(floww.recoveryBand)}',
          BodySource.checkIn => 'From your morning check-in',
          BodySource.performance =>
            'From your last sessions · WAVE is guessing',
          null => 'No recovery data yet · do the check-in',
        },
        hint: body.score == null
            ? 'Do the 10-second check-in'
            : FlowwLabels.suggestionOf(FlowDriverKind.sleep),
      ),
      _componentOf(
        icon: AppIcons.nutrition,
        title: 'Fuel',
        weight: FlowwRules.fuelWeight,
        value: fuel.score,
        detail: fuel.logged
            ? '$mealCount meals · ${waterLiters}L water'
            : 'Log meals covering half your calories',
        hint: fuel.logged
            ? 'Hit protein and water targets'
            : FlowwLabels.foodUnlock,
      ),
      _componentOf(
        icon: AppIcons.workouts,
        title: 'Balance',
        weight: FlowwRules.balanceWeight,
        value: balance.score,
        detail: ratio == null
            ? 'Training load & steps over 7 days'
            : 'Load ratio ${NumberFormatter.trimmed(ratio)} · steps this week',
        hint: balance.spike
            ? 'Take an extra rest day'
            : 'Keep training load steady',
      ),
    ];
  }

  FlowScoreComponent _componentOf({
    required IconData icon,
    required String title,
    required double weight,
    required int? value,
    required String detail,
    required String hint,
  }) {
    final maxPoints = (weight * 100).round();
    final points = value == null ? 0 : (value * weight).round();
    return FlowScoreComponent(
      icon: icon,
      title: title,
      detail: detail,
      score: value,
      points: points,
      maxPoints: maxPoints,
      hintPoints: maxPoints - points,
      hint: hint,
    );
  }

  List<FlowScoreBoost> _boostsOf(FlowwDay floww) {
    final kinds = <FlowScoreBoostKind>[];
    void add(FlowScoreBoostKind kind) {
      if (!kinds.contains(kind)) kinds.add(kind);
    }

    if (!floww.body.hasData) add(FlowScoreBoostKind.checkIn);
    for (final driver in floww.drivers) {
      final kind = switch (driver.kind) {
        FlowDriverKind.missingBody => FlowScoreBoostKind.checkIn,
        FlowDriverKind.missingFood ||
        FlowDriverKind.protein ||
        FlowDriverKind.calories ||
        FlowDriverKind.mealQuality => FlowScoreBoostKind.nutrition,
        FlowDriverKind.water => FlowScoreBoostKind.water,
        FlowDriverKind.sleep => FlowScoreBoostKind.sleep,
        FlowDriverKind.habits => FlowScoreBoostKind.habits,
        _ => null,
      };
      if (kind != null) add(kind);
      if (kinds.length >= FlowwRules.reasonsShown) break;
    }

    return [
      for (final kind in kinds)
        FlowScoreBoost(
          kind: kind,
          label: _boostLabelOf(kind),
          points: _boostPointsOf(kind, floww),
          completed: false,
        ),
    ];
  }

  static String _boostLabelOf(FlowScoreBoostKind kind) => switch (kind) {
    FlowScoreBoostKind.checkIn => 'Morning check-in',
    FlowScoreBoostKind.nutrition => "Log today's meals",
    FlowScoreBoostKind.water => 'Drink water',
    FlowScoreBoostKind.sleep => 'Bedtime 30 min earlier',
    FlowScoreBoostKind.habits => 'Hit your steps',
    FlowScoreBoostKind.workout => 'Train today',
  };

  static int _boostPointsOf(FlowScoreBoostKind kind, FlowwDay floww) {
    for (final driver in floww.drivers) {
      final matches = switch (kind) {
        FlowScoreBoostKind.checkIn => driver.kind == FlowDriverKind.missingBody,
        FlowScoreBoostKind.nutrition =>
          driver.kind == FlowDriverKind.protein ||
              driver.kind == FlowDriverKind.calories,
        FlowScoreBoostKind.water => driver.kind == FlowDriverKind.water,
        FlowScoreBoostKind.sleep => driver.kind == FlowDriverKind.sleep,
        FlowScoreBoostKind.habits => driver.kind == FlowDriverKind.habits,
        FlowScoreBoostKind.workout => false,
      };
      if (matches && driver.cost < FlowwRules.bandTop) {
        return driver.cost.round().clamp(1, 100);
      }
    }
    return switch (kind) {
      FlowScoreBoostKind.checkIn => (FlowwRules.bodyWeight * 100).round(),
      FlowScoreBoostKind.nutrition => (FlowwRules.fuelWeight * 100).round(),
      _ => FlowwRules.strainLightDebit,
    };
  }

  FlowModeReason _modeReasonOf(FlowwDay floww) {
    final top = floww.drivers.isEmpty ? null : floww.drivers.first.kind;
    return top == FlowDriverKind.sleep
        ? FlowModeReason.shortSleep
        : FlowModeReason.score;
  }

  FlowModeDetail _flowModeOf({
    required FlowwDay floww,
    required HomeRecords records,
    required DateTime today,
    required HealthDayLog? todayLog,
  }) {
    final override = records.flowModeOverride;
    final mode = override ?? floww.state;
    final score = floww.score;
    final reasons = <String>[
      if (override != null) _overrideReason,
      if (score != null) 'FLOWW Score is $score' else FlowwLabels.checkInPrompt,
      'Recovery is ${FlowwLabels.recoveryOf(floww.recoveryBand)}',
      for (final driver in floww.topDrivers)
        FlowwLabels.reasonOf(driver.kind, floww, todayLog),
    ];
    final note = FlowwLabels.noteOf(floww);
    if (note != null) reasons.add(note);

    final lastWorkout = _lastCompletedSession(records.sessions, today);
    if (lastWorkout != null) {
      reasons.add(
        'Last workout ${AppDateUtils.relativeDay(lastWorkout.completedAt, now: today).toLowerCase()}',
      );
    }

    return FlowModeDetail(
      mode: mode,
      statusLabel: override != null ? _overrideStatus : _autoStatus,
      reasons: reasons,
      tips: _modeTips[mode] ?? const [],
    );
  }

  static RestDaySummary? _restDayOf(HomeRecords records, DateTime today) {
    if (!records.isRestDay || records.todayPlan != null) return null;
    final isTraining = activeSessionOn(records.sessions, today) != null;
    return RestDaySummary(
      message: _restDayMessage,
      actionLabel: isTraining ? 'RESUME WORKOUT' : 'TRAIN ANYWAY',
    );
  }

  WorkoutRecommendation? _workoutOf({
    required HomeRecords records,
    required RecoveryDetail recovery,
    required DateTime today,
  }) {
    final plan = records.todayPlan;
    if (plan == null) return null;
    final isCatchUp = records.plan == null;

    final reasons = <String>[
      if (isCatchUp)
        'Missed on ${AppDateUtils.weekdayName(plan.date)}, '
            '${AppDateUtils.dayMonth(plan.date)}',
    ];
    if (recovery.hasData) {
      reasons.add('Recovery is ${recovery.levelLabel}');
    }

    final lastWorkout = _lastCompletedSession(records.sessions, today);
    if (lastWorkout != null) {
      final days = today
          .difference(AppDateUtils.dateOnly(lastWorkout.completedAt))
          .inDays;
      reasons.add(
        days == 0 ? 'Trained earlier today' : 'Last workout ${days}d ago',
      );
    } else {
      reasons.add('Your first logged session');
    }

    if (plan.programLabel.isNotEmpty) reasons.add(plan.programLabel);

    final active = activeSessionOn(records.sessions, today);
    return WorkoutRecommendation(
      title: plan.name,
      durationLabel: '${plan.durationMinutes}m',
      intensityLabel: _intensityOf(plan.totalSets),
      intensityLevel: _intensityLevelOf(plan.totalSets),
      reasons: reasons,
      imageUrl: ProgramArtwork.ofPlan(plan),
      active: active == null ? null : _activeSummaryOf(active),
      catchUpFrom: isCatchUp ? plan.date : null,
      eyebrowLabel: isCatchUp ? 'CATCH-UP FOR TODAY' : "TODAY'S WORKOUT",
      actionLabel: isCatchUp ? 'START CATCH-UP' : 'START WORKOUT',
    );
  }

  static ActiveWorkoutSummary _activeSummaryOf(WorkoutSessionEntity session) {
    final exercises = session.exercises;
    var logged = 0;
    var done = 0;
    for (final exercise in exercises) {
      logged += exercise.workingSetCount;
      if (exercise.isDone) done++;
    }
    final planned = session.plannedSets;
    final progress = planned == 0 ? 0.0 : (logged / planned).clamp(0.0, 1.0);
    final current =
        exercises.where((e) => e.id == session.currentEntryId).firstOrNull ??
        exercises.where((e) => !e.isDone).firstOrNull;
    final position = current == null ? done : exercises.indexOf(current) + 1;

    return ActiveWorkoutSummary(
      statusLabel: session.isTimerPaused ? 'PAUSED' : 'IN PROGRESS',
      isPaused: session.isTimerPaused,
      positionLabel: 'Exercise $position of ${exercises.length}',
      progress: progress,
      progressLabel:
          '$logged/$planned sets · ${_minutesOf(session.activeSeconds)} min',
      percentLabel: '${(progress * 100).round()}%',
      nextTitle: current?.name,
      nextDetail: current == null
          ? null
          : '${current.targetReps} ${current.isTimed ? 'sec' : 'reps'}',
    );
  }

  CompletedWorkout? _completedWorkoutOf(List<WorkoutSessionEntity> sessions) {
    if (sessions.isEmpty) return null;

    final latest = sessions.reduce(
      (current, session) =>
          session.completedAt.isAfter(current.completedAt) ? session : current,
    );

    var seconds = 0;
    var sets = 0;
    var calories = 0;
    var volumeKg = 0.0;
    var flowPoints = 0;
    var records = 0;
    for (final session in sessions) {
      seconds += session.durationSeconds;
      sets += session.totalSets;
      calories += session.caloriesKcal;
      volumeKg += session.volumeKg;
      flowPoints += session.flowPoints;
      records += session.personalRecords.length;
    }

    final completedTime = AppDateUtils.time(latest.completedAt);

    return CompletedWorkout(
      sessionId: latest.id,
      title: latest.name,
      imageUrl: ProgramArtwork.ofSession(latest),
      completedLabel: sessions.length == 1
          ? 'Completed at $completedTime'
          : '${sessions.length} sessions · last at $completedTime',
      stats: [
        CompletedWorkoutStat(
          label: 'Duration',
          value: '${_minutesOf(seconds)}',
          unit: 'min',
        ),
        CompletedWorkoutStat(label: 'Sets', value: '$sets', unit: 'total'),
        if (calories > 0)
          CompletedWorkoutStat(
            label: 'Calories',
            value: NumberFormatter.grouped(calories),
            unit: 'kcal',
          )
        else if (volumeKg > 0)
          CompletedWorkoutStat(
            label: 'Volume',
            value: NumberFormatter.grouped(volumeKg.round()),
            unit: 'kg',
          ),
      ],
      highlights: [
        if (flowPoints > 0) '+$flowPoints FLOWW points earned',
        if (records > 0) '$records personal record${records == 1 ? '' : 's'}',
        if (latest.programLabel.isNotEmpty) latest.programLabel,
      ],
      exercises: [
        for (final session in sessions)
          for (final exercise in session.exercises)
            if (exercise.workingSetCount > 0)
              CompletedWorkoutExercise(
                name: exercise.name,
                setsLabel: _setsLabelOf(exercise.workingSetCount),
              ),
      ],
    );
  }

  static String _setsLabelOf(int sets) => '$sets ${sets == 1 ? 'set' : 'sets'}';

  static int _minutesOf(int seconds) {
    if (seconds <= 0) return 0;
    final minutes = (seconds / _secondsPerMinute).round();
    return minutes == 0 ? 1 : minutes;
  }

  static int _intensityLevelOf(int totalSets) {
    if (totalSets >= _highIntensitySets) return 3;
    if (totalSets >= _moderateIntensitySets) return 2;
    return 1;
  }

  static String _intensityOf(int totalSets) {
    if (totalSets >= _highIntensitySets) return 'High Intensity';
    if (totalSets >= _moderateIntensitySets) return 'Moderate Intensity';
    return 'Light Intensity';
  }

  TodayProgress _progressOf({
    required List<Habit> habits,
    required bool hasPlan,
    required int completedWorkouts,
    required int mealCount,
    required RecoveryDetail recovery,
  }) {
    final items = <ProgressItem>[];
    var completed = 0;
    var total = 0;

    if (habits.isNotEmpty) {
      final done = habits.where((habit) => habit.isCompleted).length;
      completed += done;
      total += habits.length;
      items.add(
        ProgressItem(
          label: 'Habits',
          fraction: '$done/${habits.length}',
          isComplete: done == habits.length,
        ),
      );
    }

    if (hasPlan || completedWorkouts > 0) {
      final planned = hasPlan ? 1 : completedWorkouts;
      final done = completedWorkouts.clamp(0, planned);
      completed += done;
      total += planned;
      items.add(
        ProgressItem(
          label: 'Workout',
          fraction: '$done/$planned',
          isComplete: done >= planned,
        ),
      );
    }

    final meals = mealCount.clamp(0, mealsPerDay);
    completed += meals;
    total += mealsPerDay;
    items.add(
      ProgressItem(
        label: 'Nutrition',
        fraction: '$meals/$mealsPerDay',
        isComplete: meals >= mealsPerDay,
      ),
    );

    for (final metric in recovery.metrics) {
      if (metric.label != 'Sleep') continue;
      final done = metric.percent >= 100 ? 1 : 0;
      completed += done;
      total += 1;
      items.add(
        ProgressItem(
          label: 'Sleep Goal',
          fraction: '$done/1',
          isComplete: done == 1,
        ),
      );
    }

    return TodayProgress(
      completedCount: completed,
      totalCount: total,
      items: items,
    );
  }

  String? _insightOf({
    required FlowwDay floww,
    required HomeRecords records,
    required int workoutSets,
  }) {
    final plan = records.plan;
    if (floww.drivers.isNotEmpty) {
      return FlowwLabels.suggestionOf(floww.drivers.first.kind);
    }
    if (workoutSets == 0 && plan != null) {
      return '${plan.name} is queued for today. ${FlowwLabels.tone(floww.state)}';
    }
    return null;
  }

  static const double _mlPerLiter = 1000;

  static double recordedValueOf(
    HomeRecords records,
    Habit habit,
    DateTime day,
  ) {
    if (habit.isLimit) return 0;
    final health = _logOn(records.healthDays, day);
    final sessions = _completedSessionsOn(records.sessions, day);
    final workoutSeconds = sessions.fold<int>(
      0,
      (total, session) => total + session.durationSeconds,
    );
    return switch (habit.source) {
      HabitSource.manual => 0,
      HabitSource.steps => (health?.steps ?? 0).toDouble(),
      HabitSource.sleep =>
        (health?.sleepMinutes ?? 0) /
            (habit.metric == HabitMetric.minutes ? 1 : Duration.minutesPerHour),
      HabitSource.water =>
        records.nutrition.waters
                .where((log) => AppDateUtils.isSameDay(log.loggedAt, day))
                .fold<double>(0, (total, log) => total + log.amountMl) /
            _mlPerLiter,
      HabitSource.workout => switch (habit.metric) {
        HabitMetric.sessions => sessions.length.toDouble(),
        HabitMetric.hours => workoutSeconds / Duration.secondsPerHour,
        _ => workoutSeconds / Duration.secondsPerMinute,
      },
    };
  }

  static HabitItem habitItemOf(Habit habit) => HabitItem(
    id: habit.id,
    title: habit.title,
    valueLabel: HabitLabels.progress(habit),
    completed: habit.isCompleted,
  );

  static WorkoutSessionEntity? activeSessionOn(
    List<WorkoutSessionEntity> sessions,
    DateTime day,
  ) {
    for (final session in sessions) {
      if (session.isInProgress && AppDateUtils.isSameDay(session.date, day)) {
        return session;
      }
    }
    return null;
  }

  static WorkoutSessionEntity? _lastCompletedSession(
    List<WorkoutSessionEntity> sessions,
    DateTime today,
  ) {
    WorkoutSessionEntity? latest;
    for (final session in sessions) {
      if (session.status != WorkoutSessionStatus.completed) continue;
      if (AppDateUtils.dateOnly(session.completedAt).isAfter(today)) continue;
      if (latest == null || session.completedAt.isAfter(latest.completedAt)) {
        latest = session;
      }
    }
    return latest;
  }
}
