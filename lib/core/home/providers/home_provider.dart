import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;

import 'package:floww/config/constants/app_constants.dart';
import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/dates/day_rollover_timer.dart';
import 'package:floww/core/achievements/models/streak_summary.dart';
import 'package:floww/core/achievements/services/achievements_service.dart';
import 'package:floww/core/flow_score/models/flow_check_in.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/flow_score/view_models/floww_labels.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/core/home/services/daily_quote_service.dart';
import 'package:floww/core/home/services/home_service.dart';
import 'package:floww/core/home/services/home_snapshot_builder.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_recovery_data.dart';
import 'package:floww/core/recovery/services/muscle_map_service.dart';
import 'package:floww/core/workout/models/active_workout_args.dart';
import 'package:floww/core/workout/models/todays_workout_args.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';
import 'package:floww/core/workout/services/workout_plan_build_service.dart';

enum FlowCaptionAction { none, checkIn, logMeals }

class HomeProvider extends ChangeNotifier {
  HomeProvider(
    this._service,
    this._builder,
    this._achievementsService,
    this._flowModeController, {
    MuscleMapService? muscleMapService,
    DailyQuoteService? quoteService,
    WorkoutPlanBuildService? planBuildService,
  }) : _muscleMapService = muscleMapService ?? MuscleMapService(),
       _quoteService = quoteService ?? DailyQuoteService(),
       _planBuildService = planBuildService ?? WorkoutPlanBuildService() {
    _flowModeController.resetSession();
    _greeting = _greetingForHour(DateTime.now().hour);
    _watchToday();
    _loadMuscleMap();
    MuscleMapService.changes.addListener(_onMuscleMapChanged);
    _loadDailyQuote();
    unawaited(_renewPlanIfEnded());
    _dayRollover = DayRolloverTimer(_onNewDay);
  }

  static String _greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  final HomeService _service;
  final HomeSnapshotBuilder _builder;
  final AchievementsService _achievementsService;
  final FlowModeController _flowModeController;
  final MuscleMapService _muscleMapService;
  final DailyQuoteService _quoteService;
  final WorkoutPlanBuildService _planBuildService;
  DailyQuote? _dailyQuote;

  late final DayRolloverTimer _dayRollover;
  StreamSubscription<HomeRecords>? _subscription;
  HomeRecords _records = HomeRecords.empty;
  HomeSnapshot _snapshot = HomeSnapshot.empty;
  final Map<String, Habit> _pendingHabits = {};
  final Map<String, Object> _pendingRequests = {};
  DateTime _date = AppDateUtils.dateOnly(DateTime.now());
  bool _isReady = false;
  bool _isMapSettled = false;
  bool _disposed = false;

  late String _greeting;

  String get greeting => _greeting;

  DailyQuote? get dailyQuote => _dailyQuote;

  Future<void> _loadDailyQuote() async {
    final quote = await _quoteService.today();
    if (_disposed || quote == null) return;
    _dailyQuote = quote;
    notifyListeners();
  }

  bool get isReady => _isReady && _isMapSettled;

  String get userName {
    final firstName = _snapshot.userName.trim().split(RegExp(r'\s+')).first;
    final characters = firstName.characters;
    if (characters.length <= AppLimits.headerNameMaxLength) return firstName;
    return '${characters.take(AppLimits.headerNameMaxLength)}'
        '${AppLimits.headerNameOverflowSuffix}';
  }

  int get streakCount => _snapshot.streakCount;

  int get flowScorePercent => _snapshot.flowScorePercent;

  int get displayFlowScorePercent => _snapshot.displayFlowScorePercent;

  bool get hasActivityToday => _snapshot.todayFlowEntry?.hasActivity ?? false;

  FlowwDay get floww => _snapshot.floww;

  bool get hasFlowScore => _snapshot.floww.hasScore;

  bool get showsStartingPoint => _snapshot.startingPoint != null;

  bool get needsCheckIn => !_snapshot.floww.body.hasData;

  String? get flowNote => showsStartingPoint
      ? FlowwLabels.startingPoint
      : FlowwLabels.noteOf(_snapshot.floww);

  bool get flowNoteIsFoodUnlock =>
      !showsStartingPoint && _snapshot.floww.foodUnlock;

  String? get flowCaption =>
      flowNote ?? (hasCheckedInToday ? null : FlowwLabels.checkInNudge);

  FlowCaptionAction get flowCaptionAction {
    if (flowNoteIsFoodUnlock) return FlowCaptionAction.logMeals;
    if (flowNote == null && !hasCheckedInToday) {
      return FlowCaptionAction.checkIn;
    }
    return FlowCaptionAction.none;
  }

  FlowCheckIn? get todayCheckIn => _todayLog?.checkIn;

  bool get hasCheckedInToday => todayCheckIn?.hasAnswers ?? false;

  bool get hasWearableToday => _todayLog?.hasRecoverySignal ?? false;

  HealthDayLog? get _todayLog {
    for (final log in _records.healthDays) {
      if (AppDateUtils.isSameDay(log.date, _date)) return log;
    }
    return null;
  }

  Future<void> saveCheckIn(FlowCheckIn checkIn) =>
      _service.saveCheckIn(_date, checkIn);

  String get recoveryLevel => _snapshot.recovery.levelLabel;

  bool get hasRecoveryData => _snapshot.recovery.hasData;

  AppThemeMode get todayMode => _snapshot.flowMode.mode;

  FlowScoreBreakdown get flowScoreBreakdown => _snapshot.flowScoreBreakdown;

  List<FlowScoreBoost> get flowScoreBoosts => _snapshot.flowScoreBoosts;

  FlowModeDetail get flowModeDetail => _snapshot.flowMode;

  RecoveryDetail get recoveryDetail => _snapshot.recovery;

  List<HabitItem> get habits => _snapshot.habits;

  WorkoutRecommendation? get workout => _snapshot.workout;

  CompletedWorkout? get completedWorkout => _snapshot.completedWorkout;

  RestDaySummary? get restDay => _snapshot.restDay;

  bool get needsProgram => _snapshot.needsProgram;

  bool get hasTrainedBefore => _snapshot.hasTrainedBefore;

  TodaysWorkoutArgs get startArgs =>
      TodaysWorkoutArgs(date: _date, catchUpFrom: workout?.catchUpFrom);

  ActiveWorkoutArgs? get resumeArgs {
    final session = HomeSnapshotBuilder.activeSessionOn(
      _records.sessions,
      _date,
    );
    if (session == null) return null;
    return ActiveWorkoutArgs(
      date: _date,
      plan: session.isCatchUp ? _records.catchUp : _records.plan,
      history: _records.sessions,
      session: session,
    );
  }

  NutritionSummary get nutrition => _snapshot.nutrition;

  TodayProgress get todayProgress => _snapshot.todayProgress;

  MuscleRecoveryData get muscleRecovery => _snapshot.muscleRecovery;

  AnatomyMesh? get muscleMap => _muscleMapService.mesh;

  String? get waveInsight => _snapshot.waveInsight;

  StreakSummary get streakSummary =>
      _achievementsService.streakSummaryOf(_records.flowHistory, date: _date);

  void _onMuscleMapChanged() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _loadMuscleMap() async {
    try {
      await _muscleMapService.load();
    } catch (e, stackTrace) {
      debugPrint('muscle map load failed: $e\n$stackTrace');
    } finally {
      _isMapSettled = true;
      notifyListeners();
    }
  }

  void _onNewDay() {
    _greeting = _greetingForHour(DateTime.now().hour);
    _watchToday();
    _loadDailyQuote();
    unawaited(_renewPlanIfEnded());
  }

  Future<void> _renewPlanIfEnded() async {
    try {
      await _planBuildService.renewIfEnded();
    } on WorkoutException catch (e) {
      debugPrint('plan renewal failed: ${e.message}');
    }
  }

  void _watchToday() {
    _subscription?.cancel();
    _date = AppDateUtils.dateOnly(DateTime.now());
    _subscription = _service
        .watchRecords(_date)
        .listen(
          _apply,
          onError: (Object error) => debugPrint('home watch failed: $error'),
        );
  }

  void _apply(HomeRecords records) {
    _records = records;
    _snapshot = _builder.build(records, date: DateTime.now());
    _settlePendingHabits();
    _refreshHabits();
    _isReady = true;
    notifyListeners();
    final locked =
        _flowModeController.score != null &&
        HomeSnapshotBuilder.activeSessionOn(records.sessions, _date) != null;
    if (locked) return;
    _flowModeController.reportScore(
      _snapshot.displayFlowScorePercent,
      state: _snapshot.floww.state,
      override: records.flowModeOverride,
      reason: _snapshot.modeReason,
    );
  }

  Future<void> toggleHabit(String id) async {
    final habits = HabitSnapshot.of(_records.habits).habitsFor(_date);
    final habit = habits.where((habit) => habit.id == id).firstOrNull;
    if (habit == null) return;

    final shown = _pendingHabits[id]?.isCompleted ?? habit.isCompleted;
    final next = shown ? _reopen(habit) : habit.completed();
    if (next.isCompleted == shown) return;
    final request = Object();
    _pendingHabits[id] = next;
    _pendingRequests[id] = request;
    _refreshHabits();
    notifyListeners();

    final updated = [
      for (final entry in habits)
        if (entry.id == id) next else entry,
    ];

    try {
      await _service.saveHabitDay(_date, updated, changedIds: {id});
    } on HabitException catch (e) {
      debugPrint('Home habit toggle failed: ${e.message}');
      if (_disposed || _pendingRequests[id] != request) return;
      _pendingHabits.remove(id);
      _pendingRequests.remove(id);
      _snapshot = _builder.build(_records, date: DateTime.now());
      _refreshHabits();
      notifyListeners();
    }
  }

  Habit _reopen(Habit habit) {
    if (!habit.isAuto || habit.isLimit) return habit.reopened();
    return habit.copyWith(
      value: HomeSnapshotBuilder.recordedValueOf(_records, habit, _date),
    );
  }

  void _refreshHabits() {
    if (_pendingHabits.isEmpty) return;
    _snapshot = _snapshot.withHabits([
      for (final item in _snapshot.habits)
        if (_pendingHabits[item.id] case final habit?)
          HomeSnapshotBuilder.habitItemOf(habit)
        else
          item,
    ]);
  }

  void _settlePendingHabits() {
    final stored = HabitSnapshot.of(_records.habits).habitsFor(_date);
    for (final habit in stored) {
      if (_pendingHabits[habit.id]?.isCompleted == habit.isCompleted) {
        _pendingHabits.remove(habit.id);
        _pendingRequests.remove(habit.id);
      }
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    MuscleMapService.changes.removeListener(_onMuscleMapChanged);
    _dayRollover.cancel();
    _subscription?.cancel();
    _flowModeController.resetSession();
    super.dispose();
  }
}
