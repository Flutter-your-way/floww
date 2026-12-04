import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/achievements/services/achievements_service.dart';
import 'package:floww/core/flow_mode/models/flow_mode_change.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/habits/view_models/habit_labels.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/core/progress/services/flow_score_handover.dart';
import 'package:floww/core/home/services/home_service.dart';
import 'package:floww/core/home/services/recovery_calculator.dart';
import 'package:floww/core/nutrition/models/nutrition_day.dart';
import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/nutrition/services/nutrition_goal_calculator.dart';
import 'package:floww/core/nutrition/view_models/nutrition_labels.dart';
import 'package:floww/core/progress/services/flow_score_calculator.dart';
import 'package:floww/core/progress/services/flow_readiness_calculator.dart';
import 'package:floww/core/recovery/models/muscle_recovery_status.dart';
import 'package:floww/core/recovery/services/muscle_recovery_service.dart';
import 'package:floww/core/workout/models/program_artwork.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';

class HomeSnapshotBuilder {
  HomeSnapshotBuilder({MuscleRecoveryService? muscleRecoveryService})
    : _muscleRecoveryService = muscleRecoveryService ?? MuscleRecoveryService();

  static const int weeklyWindowDays = 7;
  static const int mealsPerDay = FlowScoreCalculator.targetMealsPerDay;

  static const int _workoutPoints = FlowScoreCalculator.workoutPoints;
  static const int _habitPoints = FlowScoreCalculator.habitPoints;
  static const int _nutritionPoints = FlowScoreCalculator.nutritionPoints;
  static const int _recoveryPoints = FlowScoreCalculator.recoveryPoints;

  static const int _secondsPerMinute = 60;

  static const int _highIntensitySets = 20;
  static const String _autoStatus = 'Active today · Set by WAVE AI';
  static const String _overrideStatus = 'Active today · Set by you with WAVE';
  static const String _overrideReason = 'You asked WAVE for this mode today';
  static const String _morningModeReason =
      'Set from your recovery and recent days until you log today';
  static const int _moderateIntensitySets = 12;

  static const int _highRecoveryFloor = 75;
  static const double _defaultSleepHours = 8;
  static const double _shortSleepShare = 0.85;
  static const int _lowRecoveryFloor = 50;

  static const Map<AppThemeMode, List<String>> _modeTips = {
    AppThemeMode.flow: [
      'Heavy compound lifts',
      'High intensity sets',
      'Full pre-workout nutrition',
      'Chase progressive overload',
    ],
    AppThemeMode.steady: [
      'Moderate working weights',
      'Keep two reps in reserve',
      'Steady pace between sets',
      'Hit your protein target',
    ],
    AppThemeMode.restore: [
      'Light technique work',
      'Mobility and stretching',
      'Extra hydration today',
      'Protect tonight’s sleep',
    ],
  };

  static const FlowScoreCalculator _calculator = FlowScoreCalculator();
  static const FlowReadinessCalculator _readinessCalculator =
      FlowReadinessCalculator();
  static const RecoveryCalculator _recoveryCalculator = RecoveryCalculator();
  static const FlowScoreHandover _handover = FlowScoreHandover();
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
    final workout =
        WorkoutCredit.ofSessions(completedToday) +
        (records.isRestDay ? WorkoutCredit.restDay : WorkoutCredit.none);
    final workoutSets = workout.loggedSets;

    final mealCount = records.nutrition.foods
        .where((log) => AppDateUtils.isSameDay(log.loggedAt, today))
        .length;
    final waterMl = records.nutrition.waters
        .where((log) => AppDateUtils.isSameDay(log.loggedAt, today))
        .fold<double>(0, (total, log) => total + log.amountMl);

    final habitCompletion = habitSnapshot.completionFor(today);

    final todayEntry = _calculator.scoreOf(
      FlowScoreInputs(
        date: today,
        readinessScore: _readinessOf(records, today),
        workout: workout,
        habitCompletion: habitCompletion,
        habitEngaged: habitSnapshot.engagedOn(today),
        mealCount: mealCount,
        waterMl: waterMl,
      ),
    );

    final recovery = _recoveryCalculator.build(
      history: records.healthDays,
      date: today,
      sleepTargetHours: account.sleepTargetHours,
      stepsTarget: account.stepsTarget,
    );

    final muscleSnapshot = _muscleRecoveryService.snapshotOf(
      records.sessions,
      now: date,
    );

    final flowHistory = <DailyFlowEntry>[
      for (final entry in records.flowHistory)
        if (!AppDateUtils.isSameDay(entry.date, today)) entry,
      todayEntry,
    ];

    final displayScore = _handover.displayOf(
      entry: todayEntry,
      baseline: account.flowBaseline,
      memberSince: account.memberSince,
      today: today,
    );
    final modeScore = _modeScoreOf(
      entry: todayEntry,
      displayScore: displayScore,
      records: records,
      today: today,
    );

    return HomeSnapshot(
      userName: (account.name ?? '').trim(),
      streakCount: AchievementsService.currentStreakOf(
        AchievementsService.flowByDay(flowHistory),
        today,
      ),
      flowScorePercent: todayEntry.score,
      displayFlowScorePercent: displayScore,
      modeScore: modeScore,
      modeReason: _modeReasonOf(
        entry: todayEntry,
        records: records,
        today: today,
      ),
      flowScoreBreakdown: FlowScoreBreakdown(
        weeklyAveragePercent: _weeklyAverageOf(flowHistory, today),
        components: _componentsOf(
          entry: todayEntry,
          workout: workout,
          discipline: _disciplineOf(completedToday, records.plan),
          habits: habits,
          mealCount: mealCount,
          waterMl: waterMl,
          hasRecoveryData: _hasRecoveryInputs(records, today),
          sleepTargetHours: account.sleepTargetHours,
        ),
      ),
      flowScoreBoosts: _boostsOf(todayEntry),
      recovery: recovery,
      flowMode: _flowModeOf(
        score: displayScore,
        modeScore: modeScore,
        readiness: todayEntry.readinessScore,
        recovery: recovery,
        records: records,
        today: today,
      ),
      habits: [
        for (final habit in habits)
          HabitItem(
            id: habit.id,
            title: habit.title,
            valueLabel: HabitLabels.progress(habit),
            completed: habit.isCompleted,
          ),
      ],
      workout: _workoutOf(records: records, recovery: recovery, today: today),
      completedWorkout: _completedWorkoutOf(completedToday),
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
        hasPlan: records.plan != null,
        completedWorkouts: completedToday.length,
        mealCount: mealCount,
        recovery: recovery,
      ),
      muscleRecovery: _muscleDataOf(muscleSnapshot, today),
      waveInsight: _insightOf(
        recovery: recovery,
        records: records,
        today: today,
        workoutSets: workoutSets,
        habits: habits,
      ),
      todayFlowEntry: todayEntry,
    );
  }

  bool _hasRecoveryInputs(HomeRecords records, DateTime today) =>
      records.healthDays.any(
        (day) =>
            AppDateUtils.isSameDay(day.date, today) &&
            (day.sleepMinutes > 0 || (day.hrvMs ?? 0) > 0),
      );

  int _readinessOf(HomeRecords records, DateTime today) {
    HealthDayLog? log;
    for (final day in records.healthDays) {
      if (AppDateUtils.isSameDay(day.date, today)) log = day;
    }
    return _readinessCalculator.readinessOf(
      baseline: records.account.flowBaseline,
      sleepMinutes: log?.sleepMinutes ?? 0,
      hrvMs: log?.hrvMs,
      sleepTargetHours: records.account.sleepTargetHours,
    );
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
      if (!entry.hasActivity) continue;
      total += entry.score;
      days++;
    }
    return days == 0 ? 0 : (total / days).round();
  }

  static WorkoutDiscipline _disciplineOf(
    List<WorkoutSessionEntity> sessions,
    WorkoutPlanEntity? plan,
  ) {
    if (sessions.isNotEmpty) {
      return WorkoutDiscipline.ofEntries(sessions.last.exercises);
    }
    return plan == null
        ? WorkoutDiscipline.gym
        : WorkoutDiscipline.ofPlan(plan);
  }

  List<FlowScoreComponent> _componentsOf({
    required DailyFlowEntry entry,
    required WorkoutCredit workout,
    required WorkoutDiscipline discipline,
    required List<Habit> habits,
    required int mealCount,
    required double waterMl,
    required bool hasRecoveryData,
    double? sleepTargetHours,
  }) {
    final units = discipline.unitsNoun;
    final habitsDone = habits.where((habit) => habit.isCompleted).length;
    final waterLiters = NutritionLabels.liters(waterMl);
    final sleepTarget = sleepTargetHours ?? 0;
    final sleepHours = NumberFormatter.trimmed(
      sleepTarget > 0
          ? sleepTarget
          : FlowReadinessCalculator.defaultSleepTargetHours,
    );

    return [
      _componentOf(
        emoji: '💪',
        title: discipline.titleNoun,
        detail: workout.isRestDay && workout.loggedSets == 0
            ? 'Rest day · full credit'
            : '${NumberFormatter.trimmed(workout.done)} / ${workout.target} $units done',
        score: entry.workoutScore,
        maxPoints: _workoutPoints,
        hint: workout.loggedSets == 0
            ? "Complete today's ${discipline.sessionNoun}"
            : 'Finish the remaining $units',
      ),
      _componentOf(
        emoji: '🥗',
        title: 'Nutrition',
        detail: '$mealCount / $mealsPerDay meals · ${waterLiters}L water',
        score: entry.nutritionScore,
        maxPoints: _nutritionPoints,
        hint: 'Log a meal and hit your water goal',
      ),
      _componentOf(
        emoji: '✅',
        title: 'Habit Completion',
        detail: '$habitsDone/${habits.length} habits done today',
        score: entry.habitScore,
        maxPoints: _habitPoints,
        hint: "Complete today's habits",
      ),
      _componentOf(
        emoji: '🌙',
        title: 'Recovery Readiness',
        detail: hasRecoveryData
            ? 'Based on sleep & HRV'
            : 'From your profile · connect a wearable',
        score: entry.readinessScore,
        maxPoints: _recoveryPoints,
        hint: 'Log $sleepHours hrs of sleep tonight',
      ),
    ];
  }

  FlowScoreComponent _componentOf({
    required String emoji,
    required String title,
    required String detail,
    required int score,
    required int maxPoints,
    required String hint,
  }) {
    final points = FlowScoreCalculator.pointsOf(maxPoints, score);
    return FlowScoreComponent(
      emoji: emoji,
      title: title,
      detail: detail,
      points: points,
      maxPoints: maxPoints,
      hintPoints: maxPoints - points,
      hint: hint,
    );
  }

  List<FlowScoreBoost> _boostsOf(DailyFlowEntry entry) => [
    FlowScoreBoost(
      kind: FlowScoreBoostKind.workout,
      label: 'Workout',
      points: _workoutPoints,
      completed: entry.workoutScore >= 100,
    ),
    FlowScoreBoost(
      kind: FlowScoreBoostKind.habits,
      label: 'Habits',
      points: _habitPoints,
      completed: entry.habitScore >= 100,
    ),
    FlowScoreBoost(
      kind: FlowScoreBoostKind.nutrition,
      label: 'Nutrition',
      points: _nutritionPoints,
      completed: entry.nutritionScore >= 100,
    ),
  ];

  FlowModeReason _modeReasonOf({
    required DailyFlowEntry entry,
    required HomeRecords records,
    required DateTime today,
  }) {
    if (entry.hasActivity || !_hasRecoveryInputs(records, today)) {
      return FlowModeReason.score;
    }
    final target = records.account.sleepTargetHours ?? _defaultSleepHours;
    var slept = 0;
    for (final day in records.healthDays) {
      if (AppDateUtils.isSameDay(day.date, today)) slept = day.sleepMinutes;
    }
    final short =
        slept > 0 &&
        slept < target * Duration.minutesPerHour * _shortSleepShare;
    return short ? FlowModeReason.shortSleep : FlowModeReason.score;
  }

  int _modeScoreOf({
    required DailyFlowEntry entry,
    required int displayScore,
    required HomeRecords records,
    required DateTime today,
  }) {
    if (entry.hasActivity) return displayScore;
    if (_hasRecoveryInputs(records, today)) return entry.readinessScore;
    final recent = _weeklyAverageOf(records.flowHistory, today);
    if (recent > 0) return recent;
    return displayScore > entry.readinessScore
        ? displayScore
        : entry.readinessScore;
  }

  FlowModeDetail _flowModeOf({
    required int score,
    required int modeScore,
    required int readiness,
    required RecoveryDetail recovery,
    required HomeRecords records,
    required DateTime today,
  }) {
    final override = records.flowModeOverride;
    final mode = override ?? AppThemeMode.fromFlowScore(modeScore);
    final reasons = <String>[
      if (override != null) _overrideReason,
      'FLOWW Score is $score%',
      if (override == null && modeScore != score) _morningModeReason,
      if (readiness > 0) 'Recovery readiness is $readiness%',
    ];

    if (recovery.hasData) {
      reasons.add('Recovery is ${recovery.levelLabel}');
    }

    for (final metric in recovery.metrics) {
      if (metric.label == 'Sleep') {
        reasons.add('Slept ${metric.valueLabel} last night');
      }
    }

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

  WorkoutRecommendation? _workoutOf({
    required HomeRecords records,
    required RecoveryDetail recovery,
    required DateTime today,
  }) {
    final plan = records.plan;
    if (plan == null) return null;

    final reasons = <String>[];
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
    );
  }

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

  MuscleRecoveryData _muscleDataOf(
    MuscleRecoverySnapshot snapshot,
    DateTime today,
  ) {
    final lastWorkoutAt = snapshot.lastWorkoutAt;
    return MuscleRecoveryData(
      daysSinceLastWorkout: lastWorkoutAt == null
          ? 0
          : AppDateUtils.daysBetween(
              AppDateUtils.dateOnly(lastWorkoutAt),
              today,
            ),
      inRecoveryCount: _countOf(snapshot, MuscleRecoveryStatus.recovering),
      readyMusclesCount: _countOf(snapshot, MuscleRecoveryStatus.ready),
      fatiguedMusclesCount: _countOf(snapshot, MuscleRecoveryStatus.fatigued),
      statuses: {for (final item in snapshot.items) item.group: item.status},
    );
  }

  static int _countOf(
    MuscleRecoverySnapshot snapshot,
    MuscleRecoveryStatus status,
  ) => snapshot.items.where((item) => item.status == status).length;

  String? _insightOf({
    required RecoveryDetail recovery,
    required HomeRecords records,
    required DateTime today,
    required int workoutSets,
    required List<Habit> habits,
  }) {
    final plan = records.plan;

    if (recovery.hasData && recovery.percent >= _highRecoveryFloor) {
      if (workoutSets == 0 && plan != null) {
        return 'Recovery is ${recovery.levelLabel.toLowerCase()} — a prime '
            'window to push on ${plan.name}.';
      }
      return 'Recovery is ${recovery.levelLabel.toLowerCase()}. Keep the '
          'momentum and stay on top of your habits today.';
    }

    if (recovery.hasData && recovery.percent < _lowRecoveryFloor) {
      return 'Recovery is ${recovery.levelLabel.toLowerCase()} — keep today '
          'light and protect tonight’s sleep.';
    }

    if (habits.isEmpty && plan == null) return null;

    if (workoutSets == 0 && plan != null) {
      return '${plan.name} is queued for today. Logging it is worth up to '
          '$_workoutPoints FLOWW points.';
    }

    final pending = habits.where((habit) => !habit.isCompleted).length;
    if (pending > 0) {
      return '$pending habit${pending == 1 ? '' : 's'} left today — worth up '
          'to $_habitPoints FLOWW points.';
    }

    return null;
  }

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
