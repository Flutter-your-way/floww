import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/habit_day_log_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/streams/combine_latest.dart';
import 'package:floww/core/achievements/models/achievement.dart';
import 'package:floww/core/achievements/models/streak_day.dart';
import 'package:floww/core/achievements/models/streak_day_status.dart';
import 'package:floww/core/achievements/models/streak_summary.dart';
import 'package:floww/core/achievements/services/achievements_data.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_state_service.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/habits/services/habit_log_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/progress/services/progress_service.dart';
import 'package:floww/core/recovery/services/muscle_recovery_service.dart';
import 'package:floww/core/workout/services/workout_extras_data.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/core/progress/services/flow_streak.dart';

class AchievementsRecords {
  const AchievementsRecords({
    required this.flowHistory,
    required this.habitDays,
    required this.sessions,
    required this.nutrition,
    this.skillStages = const {},
  });

  static const empty = AchievementsRecords(
    flowHistory: [],
    habitDays: [],
    sessions: [],
    nutrition: NutritionLogs.empty,
  );

  final List<DailyFlowEntry> flowHistory;
  final List<HabitDayLog> habitDays;
  final List<WorkoutSessionEntity> sessions;
  final NutritionLogs nutrition;
  final Map<String, int> skillStages;
}

class AchievementsService {
  AchievementsService({
    ProgressService? progressService,
    HabitLogService? habitLogService,
    WorkoutSessionService? sessionService,
    NutritionLogService? nutritionLogService,
    MuscleRecoveryService? recoveryService,
    AuthService? authService,
    CalisthenicsStateService? calisthenicsStateService,
  }) : _injectedAuthService = authService,
       _injectedCalisthenicsStateService = calisthenicsStateService,
       _injectedProgressService = progressService,
       _injectedHabitLogService = habitLogService,
       _injectedSessionService = sessionService,
       _injectedNutritionLogService = nutritionLogService,
       _injectedRecoveryService = recoveryService;

  static const int historyDays = 365;
  static const int challengeRegularCount = 5;
  static const int completedFloor = 70;
  static const int weeklyVolumeTargetKg = 10000;
  static const double waterGoalMl = 2500;
  static const int hydrationTargetDays = 7;
  static const int habitStackSize = 5;
  static const int routineMasterLogs = 100;
  static const int dailyDriverDays = 7;
  static const int peakFlowScore = 100;
  static const int disciplineRegularCount = 25;
  static const int yogaRegularCount = 10;
  static const int yogaDevoteeCount = 50;
  static const int prHunterCount = 10;
  static const String handstandSkillId = 'SK-HS3';
  static const String freestandingSkillId = 'SK-HS4';
  static const String muscleUpSkillId = 'SK-MU';
  static const String frontLeverSkillId = 'SK-FL';

  final ProgressService? _injectedProgressService;
  final HabitLogService? _injectedHabitLogService;
  final WorkoutSessionService? _injectedSessionService;
  final NutritionLogService? _injectedNutritionLogService;
  final MuscleRecoveryService? _injectedRecoveryService;
  final AuthService? _injectedAuthService;
  final CalisthenicsStateService? _injectedCalisthenicsStateService;
  CalisthenicsStateService? _calisthenicsStateServiceCache;

  CalisthenicsStateService get _calisthenicsStateService =>
      _injectedCalisthenicsStateService ??
      (_calisthenicsStateServiceCache ??= CalisthenicsStateService());

  ProgressService? _progressServiceCache;
  HabitLogService? _habitLogServiceCache;
  WorkoutSessionService? _sessionServiceCache;
  NutritionLogService? _nutritionLogServiceCache;
  MuscleRecoveryService? _recoveryServiceCache;
  AuthService? _authServiceCache;

  ProgressService get _progressService =>
      _injectedProgressService ?? (_progressServiceCache ??= ProgressService());

  HabitLogService get _habitLogService =>
      _injectedHabitLogService ?? (_habitLogServiceCache ??= HabitLogService());

  WorkoutSessionService get _sessionService =>
      _injectedSessionService ??
      (_sessionServiceCache ??= WorkoutSessionService());

  NutritionLogService get _nutritionLogService =>
      _injectedNutritionLogService ??
      (_nutritionLogServiceCache ??= NutritionLogService());

  MuscleRecoveryService get _recoveryService =>
      _injectedRecoveryService ??
      (_recoveryServiceCache ??= MuscleRecoveryService());

  AuthService get _authService =>
      _injectedAuthService ?? (_authServiceCache ??= AuthService());

  DateTime? get _joinedAt {
    final createdAt = _authService.accountCreatedAt;
    return createdAt == null ? null : AppDateUtils.dateOnly(createdAt);
  }

  Stream<AchievementsRecords> watchRecords() {
    final from = AppDateUtils.addDays(
      AppDateUtils.dateOnly(DateTime.now()),
      -historyDays,
    );

    return combineLatest([
      _progressService.watchDailyFlow(from),
      _habitLogService.watchDays(from),
      _sessionService.watchRecentSessions(),
      _nutritionLogService.watchLogs(
        from,
        AppDateUtils.addDays(AppDateUtils.dateOnly(DateTime.now()), 1),
      ),
    ]).asyncMap(
      (values) async => AchievementsRecords(
        flowHistory: values[0]! as List<DailyFlowEntry>,
        habitDays: values[1]! as List<HabitDayLog>,
        sessions: values[2]! as List<WorkoutSessionEntity>,
        nutrition: values[3]! as NutritionLogs,
        skillStages: await _skillStages(),
      ),
    );
  }

  Future<Map<String, int>> _skillStages() async {
    final state = await _calisthenicsStateService.load();
    return {
      for (final entry in state.stages.entries) entry.key: entry.value.stage,
    };
  }

  List<Achievement> achievementsOf(AchievementsRecords records) {
    final flow = flowByDay(records.flowHistory);
    final today = AppDateUtils.dateOnly(DateTime.now());
    final longestStreak = longestStreakOf(flow);
    final completed = records.sessions
        .where((session) => session.status == WorkoutSessionStatus.completed)
        .toList();

    final challenges = completed
        .where(
          (session) =>
              session.programId?.startsWith(
                WorkoutExtrasData.challengePrefix,
              ) ??
              false,
        )
        .length;

    int countOf(WorkoutDiscipline discipline) => completed
        .where(
          (session) =>
              WorkoutDiscipline.ofEntries(session.exercises) == discipline,
        )
        .length;
    final gym = countOf(WorkoutDiscipline.gym);
    final cali = countOf(WorkoutDiscipline.calisthenics);
    final yoga = countOf(WorkoutDiscipline.yoga);
    final personalRecords = completed.fold(
      0,
      (total, session) => total + session.personalRecords.length,
    );
    bool skillUnlocked(String skillId) {
      final stage = records.skillStages[skillId];
      final skill = CalisthenicsLibrary.skill(skillId);
      return stage != null && skill != null && stage >= skill.stageCount;
    }

    final unlocks = <String, bool>{
      'first_flame': longestStreak >= 3,
      'week_warrior': longestStreak >= 7,
      'fortnight_force': longestStreak >= 14,
      'monthly_master': longestStreak >= 30,
      'first_sweat': completed.isNotEmpty,
      'consistent': completed.length >= 10,
      'iron_will': completed.length >= 50,
      'century_lifter': completed.length >= 100,
      'challenger': challenges >= 1,
      'challenge_regular': challenges >= challengeRegularCount,
      'gym_first_lift': gym >= 1,
      'gym_grinder': gym >= disciplineRegularCount,
      'pr_hunter': personalRecords >= prHunterCount,
      'cali_first': cali >= 1,
      'cali_regular': cali >= disciplineRegularCount,
      'muscle_up_unlocked': skillUnlocked(muscleUpSkillId),
      'handstand_unlocked': skillUnlocked(handstandSkillId),
      'handstand_master': skillUnlocked(freestandingSkillId),
      'front_lever_unlocked': skillUnlocked(frontLeverSkillId),
      'yoga_first': yoga >= 1,
      'yoga_regular': yoga >= yogaRegularCount,
      'yoga_devotee': yoga >= yogaDevoteeCount,
      'habit_starter': records.habitDays.any((day) => day.entries.isNotEmpty),
      'daily_driver':
          _habitStreakOf(records.habitDays, today) >= dailyDriverDays,
      'habit_stack': records.habitDays.any(
        (day) => day.entries.length >= habitStackSize,
      ),
      'routine_master':
          _completedHabitLogsOf(records.habitDays) >= routineMasterLogs,
      'personal_best': completed.any(
        (session) => session.personalRecords.isNotEmpty,
      ),
      'volume_up': _bestWeeklyVolumeOf(completed) >= weeklyVolumeTargetKg,
      'peak_flow': flow.values.any(
        (entry) => entry.hasActivity && entry.score >= peakFlowScore,
      ),
      'recovery_pro': _isFullyRecovered(completed),
      'clean_plate': records.nutrition.foods.isNotEmpty,
      'hydrated': _hydratedDaysOf(records.nutrition) >= hydrationTargetDays,
    };

    return [
      for (final achievement in AchievementsData.achievements)
        achievement.unlocked(unlocks[achievement.id] ?? false),
    ];
  }

  StreakSummary streakSummaryOf(
    List<DailyFlowEntry> flowHistory, {
    DateTime? date,
    DateTime? joinedAt,
  }) {
    final today = AppDateUtils.dateOnly(date ?? DateTime.now());
    final flow = flowByDay(flowHistory);
    final weekStart = AppDateUtils.startOfWeek(today);
    final joined = joinedAt == null
        ? _joinedAt ?? _firstTrackedDayOf(flowHistory) ?? today
        : AppDateUtils.dateOnly(joinedAt);
    final monthStart = DateTime(today.year, today.month);
    final trackedStart = joined.isAfter(monthStart) ? joined : monthStart;

    var monthCompleted = 0;
    for (var day = trackedStart.day; day <= today.day; day++) {
      final entry =
          flow[AppDateUtils.dateKey(DateTime(today.year, today.month, day))];
      if (entry?.hasActivity ?? false) monthCompleted++;
    }

    final bestDays = longestStreakOf(flow);

    return StreakSummary(
      currentDays: currentStreakOf(flow, today),
      bestDays: bestDays,
      monthCompletedDays: monthCompleted,
      monthTotalDays: today.day - trackedStart.day + 1,
      days: [
        for (var index = 0; index < DateTime.daysPerWeek; index++)
          _streakDayOf(
            flow,
            AppDateUtils.addDays(weekStart, index),
            today,
            joined,
          ),
      ],
      milestones: [
        for (final milestone in AchievementsData.milestones)
          milestone.reached(bestDays),
      ],
    );
  }

  static DateTime? _firstTrackedDayOf(List<DailyFlowEntry> flowHistory) {
    DateTime? earliest;
    for (final entry in flowHistory) {
      final day = AppDateUtils.dateOnly(entry.date);
      if (earliest == null || day.isBefore(earliest)) earliest = day;
    }
    return earliest;
  }

  static Map<String, DailyFlowEntry> flowByDay(List<DailyFlowEntry> history) =>
      {for (final entry in history) AppDateUtils.dateKey(entry.date): entry};

  static int currentStreakOf(
    Map<String, DailyFlowEntry> flow,
    DateTime today,
  ) => FlowStreak.currentOf(flow, today);

  static int longestStreakOf(Map<String, DailyFlowEntry> flow) =>
      FlowStreak.longestOf(flow);

  StreakDay _streakDayOf(
    Map<String, DailyFlowEntry> flow,
    DateTime date,
    DateTime today,
    DateTime joinedAt,
  ) {
    final label = AppDateUtils.shortWeekday(date).substring(0, 1);
    if (date.isAfter(today) || date.isBefore(joinedAt)) {
      return StreakDay(label: label, status: StreakDayStatus.upcoming);
    }
    final score = flow[AppDateUtils.dateKey(date)]?.score ?? 0;
    if (score >= completedFloor) {
      return StreakDay(label: label, status: StreakDayStatus.completed);
    }
    if (score > 0) {
      return StreakDay(label: label, status: StreakDayStatus.partial);
    }
    return StreakDay(label: label, status: StreakDayStatus.missed);
  }

  int _habitStreakOf(List<HabitDayLog> habitDays, DateTime today) {
    final byDay = {
      for (final day in habitDays) AppDateUtils.dateKey(day.date): day,
    };
    var cursor = today;
    if ((byDay[AppDateUtils.dateKey(cursor)]?.entries.isEmpty ?? true)) {
      cursor = AppDateUtils.addDays(cursor, -1);
    }
    var streak = 0;
    while (byDay[AppDateUtils.dateKey(cursor)]?.entries.isNotEmpty ?? false) {
      streak++;
      cursor = AppDateUtils.addDays(cursor, -1);
    }
    return streak;
  }

  int _completedHabitLogsOf(List<HabitDayLog> habitDays) {
    var total = 0;
    for (final day in habitDays) {
      total += day.entries.where((entry) => entry.isCompleted).length;
    }
    return total;
  }

  double _bestWeeklyVolumeOf(List<WorkoutSessionEntity> sessions) {
    if (sessions.isEmpty) return 0;
    final byWeek = <String, double>{};
    for (final session in sessions) {
      final key = AppDateUtils.dateKey(
        AppDateUtils.startOfWeek(session.completedAt),
      );
      byWeek[key] = (byWeek[key] ?? 0) + session.volumeKg;
    }
    return byWeek.values.reduce((a, b) => a > b ? a : b);
  }

  bool _isFullyRecovered(List<WorkoutSessionEntity> sessions) {
    if (sessions.isEmpty) return false;
    final snapshot = _recoveryService.snapshotOf(sessions);
    return snapshot.items.every(
      (item) => item.percent >= MuscleRecoveryService.fullRecoveryPercent,
    );
  }

  int _hydratedDaysOf(NutritionLogs nutrition) {
    final byDay = <String, double>{};
    for (final log in nutrition.waters) {
      final key = AppDateUtils.dateKey(log.loggedAt);
      byDay[key] = (byDay[key] ?? 0) + log.amountMl;
    }
    return byDay.values.where((amount) => amount >= waterGoalMl).length;
  }
}
