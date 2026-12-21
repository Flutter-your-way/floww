import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/core/workout/services/per_side_rows.dart';
import 'package:floww/core/workout/services/session_dose.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/entities/exercise_video_entity.dart';
import 'package:floww/config/services/exercise_video_service.dart';
import 'package:floww/core/calisthenics/models/cal_entry_key.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library_presenter.dart';
import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/services/muscle_map_service.dart';
import 'package:floww/core/recovery/services/muscle_targeting.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/muscle_targets_item.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/workout/models/active_workout_args.dart';
import 'package:floww/core/workout/models/active_workout_view_data.dart';
import 'package:floww/core/workout/models/add_exercise_view_data.dart';
import 'package:floww/core/workout/models/exercise_info.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/services/exercise_insights.dart';
import 'package:floww/core/workout/services/workout_alert_service.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';
import 'package:floww/core/workout/services/workout_metrics.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/workout/services/workout_program_service.dart';
import 'package:floww/core/workout/services/workout_progression.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/workout/services/workout_readiness_service.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/core/workout/view_models/workout_completion_view_model.dart';
import 'package:floww/core/yoga/services/yoga_plan_mapper.dart';
import 'package:floww/config/constants/app_icons.dart';

class _SetDraft {
  const _SetDraft({
    required this.reps,
    required this.seconds,
    required this.reserve,
    required this.type,
    this.weightKg,
  });

  final int reps;
  final int seconds;
  final double? weightKg;
  final int reserve;
  final SetType type;

  _SetDraft copyWith({
    int? reps,
    int? seconds,
    double? weightKg,
    int? reserve,
    SetType? type,
  }) => _SetDraft(
    reps: reps ?? this.reps,
    seconds: seconds ?? this.seconds,
    weightKg: weightKg ?? this.weightKg,
    reserve: reserve ?? this.reserve,
    type: type ?? this.type,
  );
}

class ActiveWorkoutViewModel extends ChangeNotifier
    with WidgetsBindingObserver {
  ActiveWorkoutViewModel(
    this._sessionService,
    this._planService,
    this._programService,
    this._catalogService,
    this._readinessService,
    this._alertService,
    this._access,
    ActiveWorkoutArgs launch, {
    MuscleMapService? muscleMapService,
    ExerciseVideoService? videoService,
    FlowModeController? modeController,
  }) : _flowMode = modeController,
       _date = AppDateUtils.dateOnly(launch.date),
       _launch = launch,
       _muscleMapService = muscleMapService ?? MuscleMapService(),
       _videoService = videoService ?? ExerciseVideoService();

  static const Duration _tick = Duration(milliseconds: 250);
  static const Duration _persistDelay = Duration(milliseconds: 700);
  static const int _minReps = 0;
  static const int _maxReps = 100;
  static const int _minSeconds = 5;
  static const int _maxSeconds = 900;
  static const int _secondsStep = 5;
  static const double _minWeightKg = 0;
  static const double _maxWeightKg = 500;
  static const double _weightStepKg = 2.5;
  static const int _minReserve = 0;
  static const int _maxReserve = 5;
  static const int _restStepSeconds = 15;
  static const int restAdjustSeconds = 30;
  static const int sideSwitchSeconds = 10;
  static const int _maxRestSeconds = 600;
  static const int _minTargetSets = 1;
  static const int _maxTargetSets = 10;
  static const String _loadFailure = 'Could not start this workout.';
  static const String _catalogFailure = 'Could not load alternatives.';
  static const String _finishFailure = 'Could not save this workout.';

  final WorkoutSessionService _sessionService;
  final WorkoutPlanService _planService;
  final WorkoutProgramService _programService;
  final WorkoutCatalogService _catalogService;
  final WorkoutReadinessService _readinessService;
  final PremiumAccessProvider _access;
  final WorkoutAlertService _alertService;
  final MuscleMapService _muscleMapService;
  final ExerciseVideoService _videoService;
  final FlowModeController? _flowMode;
  final Map<String, ExerciseVideo?> _videos = {};
  final Set<String> _loadingVideos = {};
  final DateTime _date;
  final ActiveWorkoutArgs _launch;
  final StreamController<void> _restEnded = StreamController<void>.broadcast();

  Timer? _timer;
  Timer? _persistTimer;
  StreamSubscription<WorkoutSessionEntity?>? _sessionSubscription;
  WorkoutSessionEntity? _session;
  WorkoutCompletionResult? _completion;
  List<WorkoutSessionEntity> _history = const [];
  Map<String, ExerciseBest> _bests = const {};
  List<ExerciseCatalogEntry> _catalog = const [];
  List<ExerciseCatalogEntry> _alternatives = const [];

  bool _isLoading = true;
  bool _disposed = false;
  bool _isFinishing = false;
  bool _isFinished = false;
  bool _completionStarted = false;
  bool _completionReady = false;
  bool _isCancelled = false;
  bool _isLoadingAlternatives = false;
  String? _errorMessage;

  int _restRemaining = 0;
  bool _switchingSides = false;
  bool _secondSideDue = false;
  DateTime? _restStartedAt;
  bool _isSetActive = false;
  String? _expandedSectionId;
  String? _draftKey;
  _SetDraft? _draft;
  int? _editIndex;
  _SetDraft? _editDraft;
  ActiveExerciseItem? _exerciseItem;
  String? _workEntryId;
  DateTime? _workEndsAt;
  int _workRemaining = 0;
  int _workTarget = 0;
  int _setElapsedBase = 0;
  int _setElapsed = 0;
  DateTime? _setResumedAt;
  final Map<String, List<ExerciseInfoItem>> _recordItems = {};

  Stream<void> get restEnded => _restEnded.stream;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get hasSession => _session != null && _session!.exercises.isNotEmpty;

  bool get isFinished => _isFinished;

  bool get isFinishing => _isFinishing;

  bool get showsFinishOverlay => _isFinishing || _isFinished;

  bool get shouldStartCompletion =>
      _isFinished &&
      _completionReady &&
      !_completionStarted &&
      _completion != null;

  void markCompletionStarted() => _completionStarted = true;

  bool get isResting => _restRemaining > 0;

  static const int maxPain = 10;

  String? _ratedEntryId;

  WorkoutEntryEntity? get _ratedEntry {
    final id = _ratedEntryId;
    final session = _session;
    if (id == null || session == null) return null;
    for (final entry in session.exercises) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  bool get canRateLastSet {
    final entry = _ratedEntry;
    if (!isResting || entry == null || entry.sets.isEmpty) return false;
    return CalEntryKey.parse(entry.id)?.kind == CalItemKind.main;
  }

  SetForm? get lastSetForm => _ratedEntry?.sets.last.form;

  int get lastSetPain => _ratedEntry?.sets.last.painScore ?? 0;

  void rateLastSet({SetForm? form, int? pain}) {
    final entry = _ratedEntry;
    final session = _session;
    if (entry == null || session == null || entry.sets.isEmpty) return;
    final last = entry.sets.last.copyWith(
      form: form,
      painScore: pain?.clamp(0, maxPain),
    );
    final rated = entry.copyWith(
      sets: [...entry.sets.take(entry.sets.length - 1), last],
    );
    _session = session.copyWith(exercises: _replaced(session.exercises, rated));
    notifyListeners();
    _persist();
  }

  int get restRemaining => _restRemaining;

  bool get isPaused => _isPaused;

  int get activeSeconds => _activeSeconds;

  bool get isYogaClass => YogaPlanMapper.isClass(_exercises);

  List<WorkoutEntryEntity> get entries => _exercises;

  WorkoutEntryEntity? get currentEntry => _exercise;

  String? get sessionId => _session?.id;

  AnatomyMesh? get muscleMap => _muscleMapService.mesh;

  Future<void> _loadMuscleMap() async {
    try {
      await _muscleMapService.load();
      notifyListeners();
    } catch (_) {}
  }

  void primaryAction() {
    final exercise = _exercise;
    if (_isLocked || exercise == null) return;
    if (isResting) {
      _isSetActive = true;
      _startWork(exercise);
      _startSetClock();
      skipRest();
      return;
    }
    if (!_isSetActive) {
      _isSetActive = true;
      _startWork(exercise);
      _startSetClock();
      _scheduleRestAlert();
      notifyListeners();
      return;
    }
    if (isTiming) {
      finishWork();
      return;
    }
    completeSet();
  }

  bool get isTiming {
    final entryId = _workEntryId;
    return entryId != null &&
        _isSetActive &&
        !isResting &&
        entryId == _exercise?.id;
  }

  int get workRemaining => isTiming ? _workRemaining : 0;

  bool get _isCountingSet => _isSetActive && !isResting && !isTiming;

  void _startSetClock() {
    _setElapsedBase = 0;
    _setElapsed = 0;
    _setResumedAt = _isPaused ? null : DateTime.now();
  }

  int _setSecondsAt(DateTime now) {
    final resumedAt = _setResumedAt;
    if (resumedAt == null) return _setElapsedBase;
    return _setElapsedBase + now.difference(resumedAt).inSeconds;
  }

  void _startWork(WorkoutEntryEntity exercise) {
    if (!exercise.isTimed) {
      _clearWork();
      return;
    }
    final seconds = _currentDraft(exercise).seconds;
    _workEntryId = exercise.id;
    _workTarget = seconds;
    _workRemaining = seconds;
    _workEndsAt = _isPaused
        ? null
        : DateTime.now().add(Duration(seconds: seconds));
  }

  void _clearWork() {
    _workEntryId = null;
    _workEndsAt = null;
    _workRemaining = 0;
    _workTarget = 0;
  }

  int _workSecondsAt(DateTime now) {
    final endsAt = _workEndsAt;
    if (endsAt == null) return _workRemaining;
    final remaining = (endsAt.difference(now).inMilliseconds / 1000).ceil();
    return remaining < 0 ? 0 : remaining;
  }

  void finishWork() {
    if (!isTiming) return;
    final elapsed = (_workTarget - _workSecondsAt(DateTime.now())).clamp(
      _minSeconds,
      _maxSeconds,
    );
    _clearWork();
    completeTimedSet(elapsed);
  }

  void adjustWork(int steps) {
    if (!isTiming || _isLocked) return;
    final now = DateTime.now();
    final remaining = _workSecondsAt(now) + steps * _restStepSeconds;
    if (remaining <= 0) {
      finishWork();
      return;
    }
    _workTarget = (_workTarget + steps * _restStepSeconds).clamp(
      _minSeconds,
      _maxSeconds,
    );
    _workRemaining = remaining.clamp(0, _workTarget);
    if (_workEndsAt != null) {
      _workEndsAt = now.add(Duration(seconds: _workRemaining));
    }
    _scheduleRestAlert();
    notifyListeners();
  }

  void completeTimedSet(int seconds) {
    _updateDraft((draft) => draft.copyWith(seconds: seconds));
    completeSet();
  }

  Future<void> load() async {
    final seededPlan = _launch.plan;
    final seededHistory = _launch.history;
    final isSeeded = seededPlan != null && seededHistory != null;
    if (!isSeeded) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }
    try {
      final prepared = isSeeded ? seededPlan : await _preparePlan();
      if (isSeeded) _history = seededHistory;
      final resumed =
          _launch.session ??
          (prepared == null
              ? await _sessionService.loadInProgressSession(_date)
              : null);
      final plan = prepared ?? (resumed == null ? null : _planOf(resumed));
      if (plan == null) {
        _errorMessage =
            'There is no workout scheduled for this day. Start a program to '
            'plan your sessions.';
        _isLoading = false;
        notifyListeners();
        return;
      }
      final lockReason = resumed == null ? _lockReasonOf(plan) : null;
      if (lockReason != null) {
        _errorMessage = lockReason;
        _isLoading = false;
        notifyListeners();
        return;
      }
      final session =
          resumed ??
          await _sessionService.startSession(
            plan,
            on: _date,
            lookupExisting: !isSeeded,
            state: _flowMode?.mode.name,
          );
      if (prepared != null &&
          !SessionDose.isShortPlan(prepared) &&
          !session.isManual &&
          plan.sessionId != session.id &&
          AppDateUtils.isSameDay(plan.date, session.scheduledDate)) {
        unawaited(
          _planService
              .linkSession(plan.date, session.id)
              .catchError((Object _) {}),
        );
      }
      _session = session;
      _lockState(session);
      _bests = WorkoutMetrics.bestsOf([
        for (final entry in _history)
          if (entry.id != session.id && entry.isCompleted) entry,
      ]);
      _restRemaining = session.restSecondsAt(DateTime.now());
      _isLoading = false;
      notifyListeners();
      _watchSession(session.id);
      _startTicker();
      WidgetsBinding.instance.addObserver(this);
      unawaited(_alertService.keepAwake(true));
      unawaited(_loadMuscleMap());
      _scheduleRestAlert();
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
      _isLoading = false;
      notifyListeners();
    } catch (_) {
      _errorMessage = _loadFailure;
      _isLoading = false;
      notifyListeners();
    }
  }

  WorkoutPlanEntity _planOf(WorkoutSessionEntity session) => WorkoutPlanEntity(
    id: session.workoutId,
    date: session.scheduledDate,
    name: session.name,
    focus: session.focus,
    goal: session.goal,
    insight: session.insight,
    durationMinutes: 0,
    exercises: session.exercises,
    programId: session.programId,
    programLabel: session.programLabel,
  );

  String? _lockReasonOf(WorkoutPlanEntity plan) {
    final today = AppDateUtils.dateOnly(DateTime.now());
    if (_date.isAfter(today)) {
      return 'This session opens on ${AppDateUtils.weekdayName(_date)}. '
          'Sessions can only be started on the day they are planned.';
    }
    final planDate = AppDateUtils.dateOnly(plan.date);
    final isCurrent =
        AppDateUtils.isSameDay(planDate, today) ||
        AppDateUtils.isSameDay(planDate, AppDateUtils.addDays(today, -1));
    if (!AppDateUtils.isSameDay(_date, today) || !isCurrent) {
      return 'Only yesterday\'s session can be made up, and only today.';
    }
    return null;
  }

  Future<WorkoutPlanEntity?> _preparePlan() async {
    final results = await Future.wait<Object>([
      _programService.loadState(),
      _sessionService.loadRecentSessions(),
    ]);
    final state = results[0] as WorkoutStateEntity;
    _history = results[1] as List<WorkoutSessionEntity>;
    return _planService.preparePlanFor(
      _date,
      activeProgram: state.activeProgram,
      history: _history,
      readiness: () => _readinessService.assess(_history),
      adaptive: await _access.canUseResolved(PremiumCapability.adaptiveEngine),
    );
  }

  List<String?> get imageUrls => [
    for (final exercise in _exercises)
      WorkoutCatalogData.imageOf(exercise.exerciseId, exercise.imageUrl),
  ];

  WorkoutCompletionViewModel? completionViewModel() {
    final completion = _completion;
    if (completion == null) return null;
    return WorkoutCompletionViewModel(_sessionService, completion);
  }

  List<WorkoutEntryEntity> get _exercises => _session?.exercises ?? const [];

  int get _exerciseIndex {
    final exercises = _exercises;
    final currentId = _session?.currentEntryId;
    if (currentId != null) {
      final index = exercises.indexWhere((entry) => entry.id == currentId);
      if (index >= 0 && !exercises[index].isDone) return index;
    }
    for (var index = 0; index < exercises.length; index++) {
      if (!exercises[index].isDone) return index;
    }
    return exercises.isEmpty ? 0 : exercises.length - 1;
  }

  WorkoutEntryEntity? get _exercise {
    final exercises = _exercises;
    if (exercises.isEmpty) return null;
    return exercises[_exerciseIndex];
  }

  int get _setIndex {
    final exercise = _exercise;
    if (exercise == null) return 0;
    final logged = exercise.workingSetCount;
    return logged >= exercise.targetSets ? exercise.targetSets - 1 : logged;
  }

  int get _activeSeconds => _session?.activeSeconds ?? 0;

  bool get _isPaused => _session?.isTimerPaused ?? false;

  bool get _isLocked => _isFinished || _isFinishing || _isCancelled;

  void _watchSession(String id) {
    _sessionSubscription?.cancel();
    _sessionSubscription = _sessionService.watchRemoteSession(id).listen((
      remote,
    ) {
      final session = _session;
      if (remote == null || session == null || !remote.isInProgress) return;
      if (remote.isTimerPaused == session.isTimerPaused &&
          remote.restEndsAt == session.restEndsAt &&
          remote.restRemainingSeconds == session.restRemainingSeconds) {
        return;
      }
      _session = session.copyWith(
        isTimerPaused: remote.isTimerPaused,
        restEndsAt: remote.restEndsAt,
        restRemainingSeconds: remote.restRemainingSeconds,
        clearRestEnd: remote.restEndsAt == null,
      );
      _restRemaining = _session!.restSecondsAt(DateTime.now());
      _scheduleRestAlert();
      notifyListeners();
    }, onError: (_) {});
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(_tick, (_) => _onTick());
  }

  void _onTick() {
    final session = _session;
    if (session == null || _isFinished) return;
    final now = DateTime.now();
    if (isTiming && _workEndsAt != null) {
      final work = _workSecondsAt(now);
      if (work == 0) {
        _restEnded.add(null);
        finishWork();
        return;
      }
      if (work != _workRemaining && !_disposed) {
        _workRemaining = work;
        super.notifyListeners();
      }
      return;
    }
    if (_isCountingSet) {
      final elapsed = _setSecondsAt(now);
      if (elapsed != _setElapsed && !_disposed) {
        _setElapsed = elapsed;
        super.notifyListeners();
      }
      return;
    }
    final previous = _restRemaining;
    _restRemaining = session.restSecondsAt(now);
    if (previous > 0 && _restRemaining == 0 && !_isPaused) {
      _endRest(now);
      _restEnded.add(null);
    }
    if (previous == _restRemaining || _disposed) return;
    super.notifyListeners();
  }

  void _scheduleRestAlert() {
    final session = _session;
    final exercise = _exercise;
    final workEndsAt = isTiming ? _workEndsAt : null;
    if (session != null && workEndsAt != null && !isYogaClass) {
      unawaited(
        _alertService.scheduleRestEnd(
          workEndsAt,
          '${exercise?.name ?? 'Set'} · Set ${_setIndex + 1} done',
          title: WorkoutAlertService.workTitle,
        ),
      );
      return;
    }
    final endsAt = session?.restEndsAt;
    if (session == null ||
        endsAt == null ||
        session.isTimerPaused ||
        isYogaClass) {
      unawaited(_alertService.cancelRestEnd());
      return;
    }
    final label = exercise == null
        ? 'Time for your next set.'
        : 'Up next: ${exercise.name} · Set ${_setIndex + 1}';
    unawaited(_alertService.scheduleRestEnd(endsAt, label));
  }

  Future<void> togglePause() async {
    final session = _session;
    if (session == null || _isLocked) return;
    final now = DateTime.now();
    final updated = session.isTimerPaused
        ? session.resumedAt(now)
        : session.pausedAt(now);
    _session = updated;
    _restRemaining = updated.restSecondsAt(now);
    if (isTiming) {
      _workRemaining = _workSecondsAt(now);
      _workEndsAt = updated.isTimerPaused
          ? null
          : now.add(Duration(seconds: _workRemaining));
    }
    if (_isCountingSet) {
      _setElapsedBase = _setSecondsAt(now);
      _setElapsed = _setElapsedBase;
      _setResumedAt = updated.isTimerPaused ? null : now;
    }
    _scheduleRestAlert();
    notifyListeners();
    try {
      await _sessionService.saveTimer(updated);
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
    }
  }

  String _keyOf(WorkoutEntryEntity exercise) =>
      '${exercise.id}:${exercise.sets.length}';

  _SetDraft _currentDraft(WorkoutEntryEntity exercise) {
    final key = _keyOf(exercise);
    final draft = _draft;
    if (draft != null && _draftKey == key) return draft;
    final created = _defaultDraft(exercise);
    _draftKey = key;
    _draft = created;
    return created;
  }

  _SetDraft _defaultDraft(WorkoutEntryEntity exercise) {
    final previous = exercise.workingSets.isEmpty
        ? null
        : exercise.workingSets.last;
    return _SetDraft(
      reps: previous?.reps ?? exercise.targetReps,
      seconds: previous?.durationSeconds ?? exercise.targetReps,
      weightKg: previous?.weightKg ?? exercise.targetWeightKg,
      reserve: exercise.repsInReserve,
      type: SetType.working,
    );
  }

  void _updateDraft(_SetDraft Function(_SetDraft draft) change) {
    final exercise = _exercise;
    if (exercise == null || _isLocked) return;
    _draft = change(_currentDraft(exercise));
    notifyListeners();
  }

  void adjustPrimary(int delta) {
    if (_exercise?.isTimed ?? false) {
      adjustSeconds(delta);
    } else {
      adjustReps(delta);
    }
  }

  void adjustReps(int delta) => _updateDraft(
    (draft) =>
        draft.copyWith(reps: (draft.reps + delta).clamp(_minReps, _maxReps)),
  );

  void adjustSeconds(int steps) => _updateDraft(
    (draft) => draft.copyWith(
      seconds: (draft.seconds + steps * _secondsStep).clamp(
        _minSeconds,
        _maxSeconds,
      ),
    ),
  );

  void adjustWeight(int steps) => _updateDraft(
    (draft) => draft.copyWith(
      weightKg: ((draft.weightKg ?? 0) + steps * _weightStepKg).clamp(
        _minWeightKg,
        _maxWeightKg,
      ),
    ),
  );

  void adjustReserve(int delta) => _updateDraft(
    (draft) => draft.copyWith(
      reserve: (draft.reserve + delta).clamp(_minReserve, _maxReserve),
    ),
  );

  LoggedSetEntry _setOf(WorkoutEntryEntity exercise, _SetDraft draft) =>
      LoggedSetEntry(
        reps: exercise.isTimed ? 0 : draft.reps,
        loggedAt: DateTime.now(),
        weightKg: exercise.isBodyweight ? null : draft.weightKg,
        repsInReserve: draft.reserve,
        type: draft.type,
        durationSeconds: exercise.isTimed ? draft.seconds : null,
      );

  void completeSet() {
    if (_isLocked) return;
    if (isResting) {
      skipRest();
      return;
    }
    final exercise = _exercise;
    final session = _session;
    if (exercise == null || session == null) return;

    final draft = _currentDraft(exercise);
    if (draft.type != SetType.warmup &&
        !_secondSideDue &&
        PerSideRows.isPerSide(exercise)) {
      _secondSideDue = true;
      _switchingSides = true;
      final now = DateTime.now();
      _session = session.restingFor(sideSwitchSeconds, now);
      _restRemaining = _session!.restSecondsAt(now);
      _scheduleRestAlert();
      notifyListeners();
      _persist();
      return;
    }
    _secondSideDue = false;
    final logged = exercise.copyWith(
      sets: [...exercise.sets, _setOf(exercise, draft)],
    );
    _ratedEntryId = logged.id;
    final exercises = _replaced(session.exercises, logged);
    final next = _nextAfter(logged, exercises, draft.type);
    final now = DateTime.now();
    var updated = session.copyWith(
      exercises: exercises,
      currentEntryId: next.$1,
      clearCurrentEntry: next.$1 == null,
    );
    updated = updated.restingFor(_isDoneIn(exercises) ? 0 : next.$2, now);
    _session = updated;
    _restRemaining = updated.restSecondsAt(now);
    _restStartedAt = _restRemaining > 0 ? now : null;
    _isSetActive = false;
    _clearWork();
    _expandedSectionId = null;
    _scheduleRestAlert();
    notifyListeners();
    _persist();
    _finishIfDone();
  }

  (String?, int) _nextAfter(
    WorkoutEntryEntity exercise,
    List<WorkoutEntryEntity> exercises,
    SetType type,
  ) {
    if (type == SetType.warmup) return (exercise.id, exercise.restSeconds ~/ 2);
    final groupId = exercise.groupId;
    if (groupId == null) {
      return (exercise.isDone ? null : exercise.id, exercise.restSeconds);
    }
    final members = [
      for (final entry in exercises)
        if (entry.groupId == groupId && !entry.isDone) entry,
    ];
    if (members.isEmpty) return (null, exercise.restSeconds);
    final round = exercise.workingSetCount;
    final start = exercises.indexWhere((entry) => entry.id == exercise.id);
    for (var offset = 1; offset <= exercises.length; offset++) {
      final candidate = exercises[(start + offset) % exercises.length];
      if (candidate.groupId != groupId || candidate.isDone) continue;
      if (candidate.workingSetCount < round) return (candidate.id, 0);
    }
    return (members.first.id, exercise.restSeconds);
  }

  void skipRest() {
    final session = _session;
    if (!isResting || session == null) return;
    _endRest(DateTime.now());
    _session = (_session ?? session).copyWith(clearRest: true);
    _restRemaining = 0;
    _expandedSectionId = null;
    _scheduleRestAlert();
    notifyListeners();
    _persist();
  }

  void _endRest(DateTime now) {
    if (_switchingSides) {
      _switchingSides = false;
      return;
    }
    final started = _restStartedAt;
    _restStartedAt = null;
    final entry = _ratedEntry;
    final session = _session;
    if (started == null ||
        entry == null ||
        session == null ||
        entry.sets.isEmpty) {
      return;
    }
    final used = now.difference(started).inSeconds;
    final last = entry.sets.last.copyWith(restUsedSeconds: used);
    final updated = entry.copyWith(
      sets: [...entry.sets.take(entry.sets.length - 1), last],
    );
    _session = session.copyWith(
      exercises: _replaced(session.exercises, updated),
    );
  }

  bool get isSwitchingSides => _switchingSides && isResting;

  String get restTitle => isSwitchingSides ? 'SWITCH SIDES' : 'REST';

  String? get restNudge {
    final exercise = _exercise;
    if (exercise == null || exercise.isTimed) return null;
    final working = exercise.workingSets.toList();
    if (working.length < 2) return null;
    final before = working[working.length - 2];
    final last = working.last;
    final used = before.restUsedSeconds;
    if (used == null || used * 2 >= exercise.restSeconds) return null;
    if (last.reps >= exercise.targetReps) return null;
    return 'Short rest before that set (${used}s of ${exercise.restSeconds}s) '
        'and the reps dropped under target. Take the full rest this time.';
  }

  void adjustRest(int steps) {
    final session = _session;
    if (!isResting || session == null || _isLocked) return;
    final seconds = (_restRemaining + steps * restAdjustSeconds).clamp(
      0,
      _maxRestSeconds,
    );
    if (seconds == 0) {
      skipRest();
      return;
    }
    final now = DateTime.now();
    _session = session.restingFor(seconds, now);
    _restRemaining = _session!.restSecondsAt(now);
    _scheduleRestAlert();
    notifyListeners();
    _persist();
  }

  void skipExercise() {
    if (_isLocked) return;
    final exercise = _exercise;
    final session = _session;
    if (exercise == null || session == null) return;
    _expandedSectionId = null;
    _isSetActive = false;
    _session = session.copyWith(
      exercises: _replaced(
        session.exercises,
        exercise.copyWith(isSkipped: true),
      ),
      clearCurrentEntry: true,
      clearRest: true,
    );
    _restRemaining = 0;
    _scheduleRestAlert();
    notifyListeners();
    _persist();
    _finishIfDone();
  }

  bool get canUndo => (_exercise?.sets.isNotEmpty ?? false) && !_isLocked;

  void undoLastSet() {
    final session = _session;
    if (session == null || _isLocked) return;
    WorkoutEntryEntity? target;
    DateTime? latest;
    for (final entry in session.exercises) {
      if (entry.sets.isEmpty) continue;
      final loggedAt = entry.sets.last.loggedAt;
      if (latest == null || loggedAt.isAfter(latest)) {
        latest = loggedAt;
        target = entry;
      }
    }
    if (target == null) return;
    final reverted = target.copyWith(
      sets: target.sets.sublist(0, target.sets.length - 1),
      isSkipped: false,
    );
    _session = session.copyWith(
      exercises: _replaced(session.exercises, reverted),
      currentEntryId: reverted.id,
      clearRest: true,
    );
    _restRemaining = 0;
    _isSetActive = false;
    _draft = null;
    _scheduleRestAlert();
    notifyListeners();
    _persist();
  }

  bool get canAddSet =>
      (_exercise?.targetSets ?? _maxTargetSets) < _maxTargetSets && !_isLocked;

  bool get canRemoveSet {
    final exercise = _exercise;
    if (exercise == null || _isLocked) return false;
    return exercise.targetSets > _minTargetSets &&
        exercise.targetSets > exercise.workingSetCount;
  }

  void addSet() => _changeTargetSets(1);

  void removeSet() => _changeTargetSets(-1);

  void _changeTargetSets(int delta) {
    final exercise = _exercise;
    final session = _session;
    if (exercise == null || session == null) return;
    if (delta > 0 && !canAddSet) return;
    if (delta < 0 && !canRemoveSet) return;
    _session = session.copyWith(
      exercises: _replaced(
        session.exercises,
        exercise.copyWith(targetSets: exercise.targetSets + delta),
      ),
      currentEntryId: exercise.id,
    );
    notifyListeners();
    _persist();
    _finishIfDone();
  }

  bool get canFinishEarly {
    if (_isLocked) return false;
    return _exercises.any((entry) => entry.workingSetCount > 0);
  }

  Future<void> finishEarly() async {
    if (!canFinishEarly) return;
    await finish();
  }

  void jumpTo(String id) {
    final session = _session;
    if (session == null || _isLocked) return;
    final index = session.exercises.indexWhere((entry) => entry.id == id);
    if (index < 0) return;
    final entry = session.exercises[index];
    if (entry.isComplete) return;
    _session = session.copyWith(
      exercises: entry.isSkipped
          ? _replaced(session.exercises, entry.copyWith(isSkipped: false))
          : session.exercises,
      currentEntryId: id,
    );
    _expandedSectionId = null;
    _isSetActive = false;
    _scheduleRestAlert();
    notifyListeners();
    _persist();
  }

  void reorder(int oldIndex, int newIndex) {
    final session = _session;
    if (session == null || _isLocked) return;
    final exercises = [...session.exercises];
    if (oldIndex < 0 || oldIndex >= exercises.length) return;
    final moved = exercises.removeAt(oldIndex);
    exercises.insert(newIndex.clamp(0, exercises.length), moved);
    _session = session.copyWith(exercises: exercises);
    notifyListeners();
    _persist();
  }

  WorkoutEntryEntity? get _nextPending {
    final exercises = _exercises;
    final index = _exerciseIndex;
    for (var i = index + 1; i < exercises.length; i++) {
      if (!exercises[i].isDone) return exercises[i];
    }
    return null;
  }

  bool get isSuperset => _exercise?.isSuperset ?? false;

  bool get canToggleSuperset {
    if (_isLocked) return false;
    return isSuperset || _nextPending != null;
  }

  void toggleSuperset() {
    final exercise = _exercise;
    final session = _session;
    if (exercise == null || session == null || !canToggleSuperset) return;
    if (exercise.isSuperset) {
      final groupId = exercise.groupId;
      final members = session.exercises
          .where((entry) => entry.groupId == groupId)
          .length;
      _session = session.copyWith(
        exercises: [
          for (final entry in session.exercises)
            if (entry.id == exercise.id ||
                (members <= 2 && entry.groupId == groupId))
              entry.copyWith(clearGroup: true)
            else
              entry,
        ],
      );
    } else {
      final partner = _nextPending!;
      final groupId = partner.groupId ?? 'superset-${exercise.id}';
      final exercises = [...session.exercises]
        ..removeWhere((entry) => entry.id == partner.id);
      final at = exercises.indexWhere((entry) => entry.id == exercise.id);
      exercises.insert(at + 1, partner);
      _session = session.copyWith(
        exercises: [
          for (final entry in exercises)
            if (entry.id == exercise.id || entry.id == partner.id)
              entry.copyWith(groupId: groupId)
            else
              entry,
        ],
        currentEntryId: exercise.id,
      );
    }
    notifyListeners();
    _persist();
  }

  bool get canSwap => (_exercise?.sets.isEmpty ?? false) && !_isLocked;

  bool get isLoadingAlternatives => _isLoadingAlternatives;

  Future<void> loadAlternatives() async {
    final exercise = _exercise;
    if (exercise == null) return;
    _isLoadingAlternatives = true;
    _alternatives = const [];
    notifyListeners();
    try {
      if (_catalog.isEmpty) _catalog = await _catalogService.loadExercises();
      final discipline = WorkoutDiscipline.ofEntries(
        _session?.exercises ?? const [],
      );
      _alternatives = WorkoutPlanService.alternativesOf(exercise, [
        for (final entry in _catalog)
          if (discipline.offers(entry)) entry,
      ]);
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = _catalogFailure;
    }
    _isLoadingAlternatives = false;
    notifyListeners();
  }

  String get swapTitle => 'Swap Exercise';

  String get swapSubtitle =>
      'Alternatives that train the same muscles as ${_exercise?.name ?? ''}';

  String get swapEmptyMessage => 'No close alternatives in your library.';

  List<AddExercisePickerItem> get alternatives => [
    for (final exercise in _alternatives)
      AddExercisePickerItem(
        id: exercise.id,
        name: exercise.name,
        detailLabel: '${exercise.group.label} · ${exercise.equipment.label}',
        isCustom: exercise.isCustom,
        isSelected: false,
        isSaved: exercise.isAdded,
      ),
  ];

  void swapTo(String exerciseId) {
    final exercise = _exercise;
    final session = _session;
    if (exercise == null || session == null || !canSwap) return;
    ExerciseCatalogEntry? replacement;
    for (final entry in _alternatives) {
      if (entry.id == exerciseId) replacement = entry;
    }
    if (replacement == null) return;
    final swapped = _planService.swapEntry(
      exercise,
      replacement,
      history: _history,
    );
    _session = session.copyWith(
      exercises: [
        for (final entry in session.exercises)
          if (entry.id == exercise.id) swapped else entry,
      ],
      currentEntryId: swapped.id,
    );
    _draft = null;
    _isSetActive = false;
    _expandedSectionId = null;
    _scheduleRestAlert();
    notifyListeners();
    _persist();
  }

  List<ActiveOptionItem> get options => [
    const ActiveOptionItem(
      action: ActiveOptionAction.technique,
      icon: AppIcons.read,
      label: 'Technique & records',
    ),
    ActiveOptionItem(
      action: ActiveOptionAction.undoLastSet,
      icon: AppIcons.sync,
      label: 'Undo last set',
      isEnabled: _exercises.any((entry) => entry.sets.isNotEmpty) && !_isLocked,
    ),
    ActiveOptionItem(
      action: ActiveOptionAction.addSet,
      icon: AppIcons.addHabit,
      label: 'Add a set',
      isEnabled: canAddSet,
    ),
    ActiveOptionItem(
      action: ActiveOptionAction.removeSet,
      icon: AppIcons.minus,
      label: 'Remove a set',
      isEnabled: canRemoveSet,
    ),
    ActiveOptionItem(
      action: ActiveOptionAction.swapExercise,
      icon: AppIcons.sync,
      label: 'Swap exercise',
      isEnabled: canSwap,
    ),
    ActiveOptionItem(
      action: ActiveOptionAction.superset,
      icon: AppIcons.healthSync,
      label: isSuperset
          ? 'Remove from superset'
          : 'Superset with ${_nextPending?.name ?? 'next exercise'}',
      isEnabled: canToggleSuperset,
    ),
    ActiveOptionItem(
      action: ActiveOptionAction.reorder,
      icon: AppIcons.program,
      label: 'Reorder or jump',
      isEnabled: !_isLocked,
    ),
    ActiveOptionItem(
      action: ActiveOptionAction.finishEarly,
      icon: AppIcons.goal,
      label: 'Finish workout now',
      isEnabled: canFinishEarly,
      isDestructive: true,
    ),
  ].where((option) => option.isEnabled).toList();

  String get optionsTitle => _exercise?.name ?? 'Exercise';

  String get techniqueSubtitle => 'Personal bests, form cues and equipment';

  String get queueTitle => 'Workout Order';

  String get queueSubtitle => 'Drag to reorder, tap to jump to an exercise';

  List<ActiveQueueItem> get queue {
    final currentIndex = _exerciseIndex;
    final exercises = _exercises;
    return [
      for (var i = 0; i < exercises.length; i++)
        ActiveQueueItem(
          id: exercises[i].id,
          name: exercises[i].name,
          detailLabel: _queueDetailOf(exercises[i]),
          status: exercises[i].isComplete
              ? ActiveQueueStatus.done
              : exercises[i].isSkipped
              ? ActiveQueueStatus.skipped
              : i == currentIndex
              ? ActiveQueueStatus.current
              : ActiveQueueStatus.pending,
          groupLabel: exercises[i].isSuperset ? 'Superset' : null,
        ),
    ];
  }

  String _queueDetailOf(WorkoutEntryEntity exercise) {
    final status = exercise.isSkipped
        ? 'Skipped'
        : '${exercise.workingSetCount}/${exercise.targetSets} sets';
    return '${exercise.section.title} · $status';
  }

  void beginEditSet(int loggedIndex) {
    final exercise = _exercise;
    if (exercise == null || _isLocked) return;
    if (loggedIndex < 0 || loggedIndex >= exercise.sets.length) return;
    final set = exercise.sets[loggedIndex];
    _editIndex = loggedIndex;
    _editDraft = _SetDraft(
      reps: set.reps,
      seconds: set.durationSeconds ?? exercise.targetReps,
      weightKg: set.weightKg,
      reserve: set.repsInReserve ?? exercise.repsInReserve,
      type: set.type,
    );
    notifyListeners();
  }

  void _updateEdit(_SetDraft Function(_SetDraft draft) change) {
    final draft = _editDraft;
    if (draft == null) return;
    _editDraft = change(draft);
    notifyListeners();
  }

  void adjustEditPrimary(int delta) {
    if (_exercise?.isTimed ?? false) {
      adjustEditSeconds(delta);
    } else {
      adjustEditReps(delta);
    }
  }

  void adjustEditReps(int delta) => _updateEdit(
    (draft) =>
        draft.copyWith(reps: (draft.reps + delta).clamp(_minReps, _maxReps)),
  );

  void adjustEditSeconds(int steps) => _updateEdit(
    (draft) => draft.copyWith(
      seconds: (draft.seconds + steps * _secondsStep).clamp(
        _minSeconds,
        _maxSeconds,
      ),
    ),
  );

  void adjustEditWeight(int steps) => _updateEdit(
    (draft) => draft.copyWith(
      weightKg: ((draft.weightKg ?? 0) + steps * _weightStepKg).clamp(
        _minWeightKg,
        _maxWeightKg,
      ),
    ),
  );

  void adjustEditReserve(int delta) => _updateEdit(
    (draft) => draft.copyWith(
      reserve: (draft.reserve + delta).clamp(_minReserve, _maxReserve),
    ),
  );

  void selectEditType(SetType type) =>
      _updateEdit((draft) => draft.copyWith(type: type));

  EditSetItem? get editSet {
    final exercise = _exercise;
    final draft = _editDraft;
    final index = _editIndex;
    if (exercise == null || draft == null || index == null) return null;
    return EditSetItem(
      title: 'Edit Set ${index + 1}',
      primary: _primaryTarget(exercise, draft),
      weight: exercise.isBodyweight ? null : _weightTarget(draft),
      reserve: _reserveTarget(draft),
      typeOptions: _typeOptions(draft.type),
    );
  }

  String get editSaveLabel => 'Save Set';

  String get editDeleteLabel => 'Delete Set';

  void saveEditedSet() {
    final exercise = _exercise;
    final session = _session;
    final draft = _editDraft;
    final index = _editIndex;
    if (exercise == null || session == null || draft == null || index == null) {
      return;
    }
    final original = exercise.sets[index];
    final edited = LoggedSetEntry(
      reps: exercise.isTimed ? 0 : draft.reps,
      loggedAt: original.loggedAt,
      weightKg: exercise.isBodyweight ? null : draft.weightKg,
      repsInReserve: draft.reserve,
      type: draft.type,
      durationSeconds: exercise.isTimed ? draft.seconds : null,
    );
    final sets = [...exercise.sets]..[index] = edited;
    _applyEdit(session, exercise.copyWith(sets: sets));
  }

  void deleteEditedSet() {
    final exercise = _exercise;
    final session = _session;
    final index = _editIndex;
    if (exercise == null || session == null || index == null) return;
    final sets = [...exercise.sets]..removeAt(index);
    _applyEdit(session, exercise.copyWith(sets: sets));
  }

  void cancelEdit() {
    _editIndex = null;
    _editDraft = null;
  }

  void _applyEdit(WorkoutSessionEntity session, WorkoutEntryEntity exercise) {
    _session = session.copyWith(
      exercises: _replaced(session.exercises, exercise),
      currentEntryId: exercise.id,
    );
    _editIndex = null;
    _editDraft = null;
    _draft = null;
    notifyListeners();
    _persist();
    _finishIfDone();
  }

  void toggleSection(String id) {
    _expandedSectionId = _expandedSectionId == id ? null : id;
    notifyListeners();
  }

  List<WorkoutEntryEntity> _replaced(
    List<WorkoutEntryEntity> exercises,
    WorkoutEntryEntity exercise,
  ) => [
    for (final entry in exercises)
      if (entry.id == exercise.id) exercise else entry,
  ];

  void _persist() {
    _persistTimer?.cancel();
    _persistTimer = Timer(_persistDelay, () => unawaited(_flush()));
  }

  Future<void> _flush() async {
    _persistTimer?.cancel();
    _persistTimer = null;
    final session = _session;
    if (session == null || _isFinished || _isFinishing || _isCancelled) {
      return;
    }
    try {
      await _sessionService.saveProgress(session);
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
    }
  }

  bool _isDoneIn(List<WorkoutEntryEntity> exercises) {
    if (exercises.isEmpty) return false;
    for (final exercise in exercises) {
      if (!exercise.isDone) return false;
    }
    return true;
  }

  void _finishIfDone() {
    if (!_isDoneIn(_exercises) || _isFinishing || _isFinished) return;
    unawaited(finish());
  }

  Future<bool> cancel() async {
    final session = _session;
    if (session == null || _isLocked) return false;
    _isCancelled = true;
    _timer?.cancel();
    _persistTimer?.cancel();
    await _sessionSubscription?.cancel();
    try {
      await _sessionService.cancelSession(session.id);
      if (!session.isManual) {
        await _planService.unlinkSession(session.scheduledDate);
      }
      unawaited(_alertService.cancelRestEnd());
      unawaited(_alertService.keepAwake(false));
      return true;
    } on WorkoutException catch (error) {
      _isCancelled = false;
      _errorMessage = error.message;
      _watchSession(session.id);
      _startTicker();
      notifyListeners();
      return false;
    }
  }

  void _lockState(WorkoutSessionEntity session) {
    final flowMode = _flowMode;
    if (flowMode == null || !session.isInProgress) return;
    final locked = AppThemeMode.values.asNameMap()[session.state];
    flowMode.lockState(locked ?? flowMode.mode);
  }

  Future<void> finish() async {
    final session = _session;
    if (session == null || _isFinishing || _isFinished) return;
    _isFinishing = true;
    _timer?.cancel();
    _persistTimer?.cancel();
    notifyListeners();
    final minimumDisplay = Future<void>.delayed(AppMotion.workoutFinishMin);
    try {
      _completion = await _sessionService.completeSession(
        session.copyWith(durationSeconds: _activeSeconds, clearRest: true),
      );
      _flowMode?.unlockState();
      await minimumDisplay;
      _isFinished = true;
      _isFinishing = false;
      _restRemaining = 0;
      unawaited(_alertService.cancelRestEnd());
      unawaited(_alertService.keepAwake(false));
      notifyListeners();
      await Future<void>.delayed(AppMotion.workoutFinishHold);
      _completionReady = true;
      notifyListeners();
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
      _isFinishing = false;
      _startTicker();
      notifyListeners();
    } catch (_) {
      _errorMessage = _finishFailure;
      _isFinishing = false;
      _startTicker();
      notifyListeners();
    }
  }

  WorkoutFinishSummary get finishSummary {
    final totals = WorkoutMetrics.totalsOf(_exercises);
    final volume = totals.volumeKg.round();
    final finished = _isFinished ? _completion : null;
    final completion = finished != null && finished.hasFlowScore
        ? finished
        : null;
    final delta = completion == null
        ? 0
        : completion.flowScoreAfter - completion.flowScoreBefore;
    return WorkoutFinishSummary(
      statusLabel: _isFinished ? 'Saved' : 'Saving',
      title: _session?.name ?? 'Workout',
      stats: [
        WorkoutFinishStat(
          label: 'Duration',
          value: _activeSeconds,
          isClock: true,
        ),
        WorkoutFinishStat(label: 'Sets', value: totals.totalSets),
        if (volume > 0)
          WorkoutFinishStat(label: 'Volume', value: volume, unit: 'kg'),
      ],
      flowLabel: 'FLOWW Score',
      flowValue: completion == null
          ? null
          : '${completion.flowScoreBefore} → ${completion.flowScoreAfter}',
      flowDelta: delta == 0 ? null : '${delta > 0 ? '+' : ''}$delta',
    );
  }

  ActiveWorkoutItem? get session {
    final exercise = _exercise;
    if (exercise == null) return null;
    return ActiveWorkoutItem(
      progress: _progress,
      exerciseLabel: 'Exercise ${_exerciseIndex + 1}/${_exercises.length}',
      setLabel: 'Set ${_setIndex + 1}/${exercise.targetSets}',
      exercise: _exerciseItem ??= _itemOf(exercise),
      isResting: isResting,
      isSetActive: _isSetActive && !isResting,
      isPaused: _isPaused,
      restSecondsLabel: '$_restRemaining',
      primaryActionLabel: _isSetActive && !isResting
          ? 'Complete Set ${_setIndex + 1}'
          : 'Start Set ${_setIndex + 1}',
      canShortenRest: _restRemaining > restAdjustSeconds,
      nextUpLabel:
          'Up next: ${exercise.name} · Set ${_setIndex + 1}/'
          '${exercise.targetSets}',
      isTiming: isTiming,
      workSecondsLabel: '$workRemaining',
      workClockLabel: NumberFormatter.clock(workRemaining),
      workProgress: _workTarget <= 0
          ? 0
          : (_workTarget - workRemaining) / _workTarget,
      workAdjustLabel: 'Adjust ±${_restStepSeconds}s',
      canShortenWork: workRemaining > _restStepSeconds,
      setClockLabel: NumberFormatter.clock(_isCountingSet ? _setElapsed : 0),
    );
  }

  ActiveExerciseItem _itemOf(WorkoutEntryEntity exercise) {
    final draft = _currentDraft(exercise);
    final weightLabel = exercise.isBodyweight
        ? 'Bodyweight'
        : '${WorkoutMetrics.weightLabel(exercise.targetWeightKg!)}kg';

    return ActiveExerciseItem(
      name: exercise.name,
      imageUrl: WorkoutCatalogData.imageOf(
        exercise.exerciseId,
        exercise.imageUrl,
      ),
      video: _videoOf(exercise),
      isVideoLoading: _loadingVideos.contains(exercise.name),
      targetValue: exercise.isTimed
          ? NumberFormatter.duration(draft.seconds)
          : '${draft.reps} reps',
      targetLabel: weightLabel,
      setDots: _dotsOf(exercise),
      input: ActiveSetInputItem(
        primary: _primaryTarget(exercise, draft),
        weight: exercise.isBodyweight ? null : _weightTarget(draft),
        reserve: _reserveTarget(draft),
      ),
      muscles: MuscleTargetsItem.of(
        MuscleTargeting.ofShares(exercise.muscleShares),
        title: 'Muscles Targeted',
      ),
      supersetLabel: _supersetLabelOf(exercise),
    );
  }

  ExerciseVideo? _videoOf(WorkoutEntryEntity exercise) {
    final name = exercise.name;
    if (_videos.containsKey(name)) return _videos[name];
    _videos[name] = null;
    _loadingVideos.add(name);
    unawaited(_loadVideo(exercise));
    return null;
  }

  Future<void> _loadVideo(WorkoutEntryEntity exercise) async {
    final name = exercise.name;
    final video = await _videoService.find(
      kind: ExerciseVideoKind.gym,
      queries: _videoQueriesOf(exercise),
    );
    _loadingVideos.remove(name);
    if (_disposed) return;
    _videos[name] = video;
    notifyListeners();
  }

  static const int _maxVideoQueries = 3;
  static const int _minVideoQueryLength = 2;

  List<String> _videoQueriesOf(WorkoutEntryEntity exercise) {
    final name = exercise.name.trim();
    final parts = name
        .split(RegExp(r'[/,()&+]'))
        .map((part) => part.trim())
        .where((part) => part.length >= _minVideoQueryLength);
    return {
      ...CalisthenicsLibraryPresenter.searchQueriesOf(
        exercise.exerciseId,
        name: name,
      ),
      ...parts,
    }.take(_maxVideoQueries).toList();
  }

  List<ExerciseInfoSectionItem> get techniqueSections {
    final exercise = _exercise;
    if (exercise == null) return const [];
    return [for (final section in _sectionsOf(exercise)) _sectionOf(section)];
  }

  AddExerciseTargetItem _primaryTarget(
    WorkoutEntryEntity exercise,
    _SetDraft draft,
  ) => exercise.isTimed
      ? AddExerciseTargetItem(
          label: 'Time',
          value: '${draft.seconds}',
          unit: 'sec',
          canDecrease: draft.seconds > _minSeconds,
          canIncrease: draft.seconds < _maxSeconds,
        )
      : AddExerciseTargetItem(
          label: 'Reps',
          value: '${draft.reps}',
          unit: draft.reps == 1 ? 'rep' : 'reps',
          canDecrease: draft.reps > _minReps,
          canIncrease: draft.reps < _maxReps,
        );

  AddExerciseTargetItem _weightTarget(_SetDraft draft) {
    final weight = draft.weightKg ?? 0;
    return AddExerciseTargetItem(
      label: 'Weight',
      value: WorkoutMetrics.weightLabel(weight),
      unit: 'kg',
      canDecrease: weight > _minWeightKg,
      canIncrease: weight < _maxWeightKg,
    );
  }

  AddExerciseTargetItem _reserveTarget(_SetDraft draft) =>
      AddExerciseTargetItem(
        label: 'RIR',
        value: '${draft.reserve}',
        unit: 'in reserve',
        canDecrease: draft.reserve > _minReserve,
        canIncrease: draft.reserve < _maxReserve,
      );

  List<SetTypeOption> _typeOptions(SetType selected) => [
    for (final type in SetType.values)
      SetTypeOption(
        type: type,
        label: type.label,
        isSelected: type == selected,
      ),
  ];

  List<ActiveSetDotItem> _dotsOf(WorkoutEntryEntity exercise) {
    final logged = exercise.sets.length;
    final remaining = exercise.targetSets - exercise.workingSetCount;
    return [
      for (var i = 0; i < logged; i++)
        ActiveSetDotItem(
          status: ActiveSetStatus.completed,
          label: '${i + 1}',
          badge: exercise.sets[i].type.badge,
          loggedIndex: i,
        ),
      for (var i = 0; i < remaining; i++)
        ActiveSetDotItem(
          status: i == 0 ? ActiveSetStatus.current : ActiveSetStatus.pending,
          label: '${logged + i + 1}',
        ),
    ];
  }

  List<WorkoutEntryEntity> _historyOf(WorkoutEntryEntity exercise) =>
      WorkoutProgression.historyOf(
        _history,
        exercise.exerciseId,
        excludeSessionId: _session?.id,
      );

  String? _supersetLabelOf(WorkoutEntryEntity exercise) {
    final groupId = exercise.groupId;
    if (groupId == null) return null;
    final members = [
      for (final entry in _exercises)
        if (entry.groupId == groupId) entry,
    ];
    final position = members.indexWhere((entry) => entry.id == exercise.id);
    final partners = [
      for (final entry in members)
        if (entry.id != exercise.id) entry.name,
    ];
    return '${position + 1}/${members.length} · with ${partners.join(', ')}';
  }

  List<ExerciseInfoSection> _sectionsOf(WorkoutEntryEntity exercise) => [
    ExerciseInsights.personalBestSectionOf(_personalBestItemsOf(exercise)),
    ...ExerciseInsights.techniqueSectionsOf(
      mistakes: exercise.mistakes,
      guidelines: exercise.guidelines,
      equipmentItems: exercise.equipmentItems,
    ),
  ];

  List<ExerciseInfoItem> _recordItemsOf(WorkoutEntryEntity exercise) =>
      _recordItems.putIfAbsent(
        '${exercise.exerciseId}:${exercise.isTimed}',
        () => ExerciseInsights.recordItemsOf(
          history: _historyOf(exercise),
          best: _bests[exercise.exerciseId],
          trend: WorkoutMetrics.oneRepMaxTrendOf([
            for (final entry in _history)
              if (entry.id != _session?.id) entry,
          ], exercise.exerciseId),
          isTimed: exercise.isTimed,
        ),
      );

  List<ExerciseInfoItem> _personalBestItemsOf(WorkoutEntryEntity exercise) {
    return [
      ..._recordItemsOf(exercise),
      if (exercise.sets.isNotEmpty)
        ExerciseInfoItem(
          label: 'This session',
          text: ExerciseInsights.setsSummaryOf(exercise),
        ),
    ];
  }

  ExerciseInfoSectionItem _sectionOf(ExerciseInfoSection section) {
    return ExerciseInfoSectionItem(
      id: section.id,
      icon: section.icon,
      title: section.title,
      tone: section.tone,
      items: section.items,
      emptyMessage: section.emptyMessage,
      isExpanded: section.id == _expandedSectionId,
    );
  }

  double get _progress {
    var planned = 0;
    var logged = 0;
    for (final exercise in _exercises) {
      planned += exercise.targetSets;
      logged += exercise.isSkipped
          ? exercise.targetSets
          : exercise.workingSetCount.clamp(0, exercise.targetSets);
    }
    if (planned == 0) return 0;
    return (logged / planned).clamp(0.0, 1.0);
  }

  @override
  void notifyListeners() {
    _exerciseItem = null;
    if (!_disposed) super.notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    if (_persistTimer?.isActive ?? false) unawaited(_flush());
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    if (_persistTimer?.isActive ?? false) unawaited(_flush());
    _sessionSubscription?.cancel();
    _restEnded.close();
    unawaited(_alertService.keepAwake(false));
    _flowMode?.unlockState();
    super.dispose();
  }
}
