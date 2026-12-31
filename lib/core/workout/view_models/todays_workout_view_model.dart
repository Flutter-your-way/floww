import 'package:floww/core/gym/services/gym_pathways.dart';
import 'package:floww/core/gym/services/gym_weeks.dart';
import 'package:floww/core/gym/services/gym_profile_builder.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/gym/services/gym_state_service.dart';
import 'package:floww/core/calisthenics/services/calisthenics_course_service.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/workout/services/secondary_session_builder.dart';
import 'package:floww/core/workout/services/session_dose.dart';
import 'dart:async';
import 'package:floww/core/gym/services/gym_plan_mapper.dart';

import 'package:flutter/material.dart';

import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/services/muscle_map_service.dart';
import 'package:floww/core/recovery/services/muscle_targeting.dart';
import 'package:floww/core/workout/models/muscle_targets_item.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/services/workout_metrics.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';
import 'package:floww/core/training_content/services/training_content.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';
import 'package:floww/core/workout/models/active_workout_args.dart';
import 'package:floww/core/workout/models/active_workout_view_data.dart';
import 'package:floww/core/workout/models/program_artwork.dart';
import 'package:floww/core/workout/models/todays_workout_args.dart';
import 'package:floww/core/workout/models/workout_shift_offer.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/workout/services/workout_program_service.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/settings/services/settings_service.dart';
import 'package:floww/core/workout/services/workout_readiness_service.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/core/workout/services/workout_shift_service.dart';
import 'package:floww/core/yoga/services/yoga_course_service.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/yoga/services/yoga_plan_mapper.dart';
import 'package:floww/config/constants/app_icons.dart';

enum TodaysWorkoutAction { start, resume, viewSummary }

class TodaysWorkoutViewModel extends ChangeNotifier {
  TodaysWorkoutViewModel(
    this._planService,
    this._programService,
    this._sessionService,
    this._readinessService,
    this._access,
    DateTime date, {
    DateTime? catchUpFrom,
    YogaCourseService? yogaService,
    OnboardingAnswersService? answersService,
    MuscleMapService? muscleMapService,
    CalisthenicsCourseService? calisthenicsService,
    GymStateService? gymStateService,
    SettingsService? settingsService,
  }) : _date = AppDateUtils.dateOnly(date),
       _settingsService = settingsService ?? SettingsService(),
       _gymStateService = gymStateService ?? GymStateService(),
       _calisthenicsService =
           calisthenicsService ?? CalisthenicsCourseService(),
       _yogaService = yogaService ?? YogaCourseService(),
       _answersService = answersService ?? OnboardingAnswersService(),
       _muscleMapService = muscleMapService ?? MuscleMapService(),
       _catchUpFrom = catchUpFrom == null
           ? null
           : AppDateUtils.dateOnly(catchUpFrom),
       _shiftService = WorkoutShiftService(_planService);

  static const int _secondsPerMinute = 60;
  static const String _loadFailure = 'Could not load your planned workout.';
  static const String _shiftFailure = 'Could not move your schedule.';

  static const Map<String, IconData> _iconByKeyword = {
    'leg': AppIcons.calisthenics,
    'lower': AppIcons.calisthenics,
    'squat': AppIcons.calisthenics,
    'glute': AppIcons.calisthenics,
    'calf': AppIcons.calisthenics,
    'quad': AppIcons.calisthenics,
    'hamstring': AppIcons.calisthenics,
    'push': AppIcons.workouts,
    'chest': AppIcons.workouts,
    'upper': AppIcons.workouts,
    'pull': AppIcons.workouts,
    'back': AppIcons.workouts,
    'core': AppIcons.stretch,
    'abs': AppIcons.stretch,
    'cardio': AppIcons.heartRate,
    'run': AppIcons.heartRate,
    'mobility': AppIcons.yoga,
    'yoga': AppIcons.yoga,
    'hatha': AppIcons.yoga,
    'recovery': AppIcons.yoga,
  };

  final WorkoutPlanService _planService;
  final WorkoutProgramService _programService;
  final WorkoutSessionService _sessionService;
  final WorkoutReadinessService _readinessService;
  final SettingsService _settingsService;
  WorkoutReadiness? _readiness;
  WorkoutPlanEntity? _secondaryPlan;
  Map<String, dynamic> _answers = const {};
  String _checkInSplit = GymSplitPreference.recommended.answer;
  final Set<String> _checkInMuscles = {};
  bool _isSavingCheckIn = false;
  final PremiumAccessProvider _access;
  final WorkoutShiftService _shiftService;
  final YogaCourseService _yogaService;
  final OnboardingAnswersService _answersService;
  final MuscleMapService _muscleMapService;
  final DateTime _date;
  final Set<String> _expandedSectionIds = {};
  DateTime? _catchUpFrom;

  WorkoutPlanEntity? _plan;
  final CalisthenicsCourseService _calisthenicsService;
  final GymStateService _gymStateService;
  bool _needsPlacement = false;
  bool _isGymPlacement = false;

  bool get needsPlacement =>
      _needsPlacement && action != TodaysWorkoutAction.viewSummary;

  bool get isGymPlacement => _isGymPlacement;

  String get placementTitle => 'Placement & calibration';

  String get placementMessage => _isGymPlacement
      ? 'Before your program starts, run a short body check and test your '
            'level: strict form, stop at form break, never at failure. '
            'A joint that hurts means "not yet".'
      : 'Before your program starts, test the gates for your level in the '
            'Calisthenics hub: strict form, stop at form break, never at '
            'failure. A joint that hurts means "not yet".';

  String get placementActionLabel => 'Start placement tests';
  WorkoutPlanEntity? _pendingCatchUp;
  WorkoutDiscipline _answersDiscipline = WorkoutDiscipline.gym;
  WorkoutShiftOffer? _shiftOffer;
  WorkoutSessionEntity? _session;
  List<WorkoutSessionEntity> _history = const [];
  StreamSubscription<List<WorkoutSessionEntity>>? _sessionSubscription;
  bool _isShifting = false;
  WorkoutPlanEntity? _nextPlan;
  ActiveProgramEntry? _activeProgram;
  bool _isLoading = true;
  bool _disposed = false;
  String? _errorMessage;

  DateTime get date => _date;

  bool get isCatchUp => _catchUpFrom != null;

  DateTime get _planDate => _catchUpFrom ?? _date;

  DateTime get _today => AppDateUtils.dateOnly(DateTime.now());

  DateTime get _yesterday => AppDateUtils.addDays(_today, -1);

  bool get _isToday => AppDateUtils.isSameDay(_date, _today);

  bool get _isUpcoming => _date.isAfter(_today);

  bool get _isStartableDay {
    if (!_isToday) return false;
    final catchUpFrom = _catchUpFrom;
    return catchUpFrom == null ||
        AppDateUtils.isSameDay(catchUpFrom, _yesterday);
  }

  bool get isLocked =>
      hasWorkout && action == TodaysWorkoutAction.start && !_isStartableDay;

  String get lockedMessage {
    final noun = _discipline.sessionNoun;
    if (_isUpcoming) {
      return 'This $noun opens on ${AppDateUtils.weekdayName(_date)}, '
          '${AppDateUtils.dayMonth(_date)}. Sessions can only be started on '
          'the day they are planned.';
    }
    return 'Only yesterday\'s $noun can be made up, and only today. Older '
        'sessions stay in your history as missed.';
  }

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get hasWorkout => _plan != null;

  bool get isYogaClass {
    final plan = _plan;
    return plan != null && YogaPlanMapper.isClassPlan(plan);
  }

  String get courseLabel => 'About this yoga course';

  Future<bool> needsSafetyCheck() async =>
      isYogaClass &&
      !isCompleted &&
      !await _yogaService.hasAcknowledgedSafety();

  Future<void> acknowledgeSafety() => _yogaService.acknowledgeSafety();

  String get title {
    final noun = _discipline.titleNoun;
    if (isCatchUp) return 'Catch-up $noun';
    if (_isToday) return "Today's $noun";
    return "${AppDateUtils.weekdayName(_date)}'s $noun";
  }

  String get _dayReference =>
      _isToday ? 'today' : 'on ${AppDateUtils.weekdayName(_date)}';

  bool get _isRestDay => _plan == null && _activeProgram != null && !isCatchUp;

  IconData get emptyIcon => _isRestDay ? AppIcons.yoga : AppIcons.calendar;

  String get emptyTitle =>
      _isRestDay ? 'Rest day' : 'No ${_discipline.sessionNoun} scheduled';

  String get emptyMessage {
    final noun = _discipline.sessionNoun;
    if (!_isRestDay) {
      return 'Pick a program from the Programs tab and WAVE will schedule your '
          '${_discipline.sessionsNoun}.';
    }
    final next = _nextPlan;
    final program = _activeProgram!.name;
    if (next == null) {
      return '$program has no $noun planned $_dayReference. Recover well and '
          'check back on your next training day.';
    }
    return '$program has no $noun planned $_dayReference. Your next one is '
        '${next.name} on ${AppDateUtils.weekdayName(next.date)}, '
        '${AppDateUtils.dayMonth(next.date)}.';
  }

  bool get hasPendingCatchUp => _pendingCatchUp != null;

  String get catchUpTitle {
    final pending = _pendingCatchUp;
    return pending == null ? '' : 'Yesterday\'s ${pending.name} is on today';
  }

  String get catchUpMessage =>
      'You added it as a catch-up. Do it before or after today\'s '
      '${_discipline.sessionNoun}; both show up in your history.';

  String get catchUpActionLabel => 'Open catch-up';

  TodaysWorkoutArgs? get catchUpArgs {
    final pending = _pendingCatchUp;
    if (pending == null) return null;
    return TodaysWorkoutArgs(date: _date, catchUpFrom: pending.date);
  }

  TodaysWorkoutAction get action {
    final session = _session;
    if (session == null) return TodaysWorkoutAction.start;
    if (session.isCompleted) return TodaysWorkoutAction.viewSummary;
    return TodaysWorkoutAction.resume;
  }

  WorkoutDiscipline get _discipline {
    final plan = _plan;
    return plan == null ? _answersDiscipline : WorkoutDiscipline.ofPlan(plan);
  }

  String get startLabel => switch (action) {
    TodaysWorkoutAction.start when isLocked =>
      _isUpcoming
          ? 'Opens ${AppDateUtils.weekdayName(_date)}'
          : 'No longer available',
    TodaysWorkoutAction.start => _discipline.startLabel,
    TodaysWorkoutAction.resume =>
      'Resume ${_discipline.sessionNoun[0].toUpperCase()}'
          '${_discipline.sessionNoun.substring(1)}',
    TodaysWorkoutAction.viewSummary => 'View Summary',
  };

  String? get sessionId => _session?.id;

  bool get isCompleted => _session?.isCompleted ?? false;

  bool get offersShortSession {
    final plan = _plan;
    return plan != null &&
        action == TodaysWorkoutAction.start &&
        !isLocked &&
        !SessionDose.isShortPlan(plan) &&
        !plan.exercises.any(
          (entry) => entry.id.startsWith(SessionDose.restorePrefix),
        ) &&
        plan.exercises.any((entry) => entry.section == WorkoutSectionKind.main);
  }

  String get shortTitle => 'Short on time?';

  String get shortMessage =>
      'Do the 15-min version: joint prep, your first skill and main lift, '
      'then a short walk. Your streak stays and the full session is still owed.';

  String get shortActionLabel => 'Start 15-min version';

  ActiveWorkoutArgs? get shortWorkoutArgs {
    final plan = _plan;
    if (plan == null) return null;
    final rows = CalisthenicsPlanMapper.isPlan(plan)
        ? CalisthenicsPlanMapper.doseRowsOf(plan)
        : GymPlanMapper.isPlan(plan)
        ? GymPlanMapper.doseRowsOf(plan)
        : WorkoutPlanService.gymDoseRowsOf(plan);
    return ActiveWorkoutArgs(
      date: _date,
      plan: SessionDose.shortSession(plan, rows: rows),
      history: _history,
    );
  }

  ActiveWorkoutArgs get activeWorkoutArgs {
    final session = _session;
    return ActiveWorkoutArgs(
      date: _date,
      plan: _plan,
      history: _history,
      session: session != null && session.isInProgress ? session : null,
    );
  }

  List<String?> get imageUrls => [
    for (final exercise in _plan?.exercises ?? const <WorkoutEntryEntity>[])
      WorkoutCatalogData.imageOf(exercise.exerciseId, exercise.imageUrl),
  ];

  StreamSubscription<void>? _contentSubscription;

  void _watchContent() {
    _contentSubscription?.cancel();
    _contentSubscription = TrainingContent.planChanges.listen((_) {
      if (_disposed || _isLoading || _session?.isInProgress == true) return;
      unawaited(load());
    });
  }

  void _watchSessions() {
    _watchContent();
    _sessionSubscription?.cancel();
    _sessionSubscription = _sessionService.watchSessionsFor(_date).listen((
      sessions,
    ) {
      _session = _primarySessionOf(sessions);
      notifyListeners();
    }, onError: (_) {});
  }

  WorkoutSessionEntity? _primarySessionOf(List<WorkoutSessionEntity> sessions) {
    WorkoutSessionEntity? inProgress;
    for (final session in sessions) {
      if (!session.fulfillsPlanOn(_planDate)) continue;
      if (session.isCompleted) return session;
      if (session.isInProgress) inProgress ??= session;
    }
    return inProgress;
  }

  AnatomyMesh? get muscleMap => _muscleMapService.mesh;

  Future<void> _loadMuscleMap() async {
    try {
      await _muscleMapService.load();
      notifyListeners();
    } catch (_) {}
  }

  void toggleSection(String id) {
    if (!_expandedSectionIds.remove(id)) _expandedSectionIds.add(id);
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    unawaited(_loadMuscleMap());
    try {
      final loaded = await Future.wait<Object>([
        _programService.loadState(),
        _loadAnswersDiscipline(),
        _sessionService.loadRecentSessions(),
      ]);
      final state = loaded[0] as WorkoutStateEntity;
      _activeProgram = state.activeProgram;
      _answersDiscipline = loaded[1] as WorkoutDiscipline;
      final history = loaded[2] as List<WorkoutSessionEntity>;
      _history = history;
      final catchUpFrom = _catchUpFrom;
      _plan = catchUpFrom != null
          ? await _planService.loadPlan(catchUpFrom)
          : await _planService.preparePlanFor(
              _date,
              activeProgram: state.activeProgram,
              history: history,
              readiness: () => _assessReadiness(history),
              adaptive: await _access.canUseResolved(
                PremiumCapability.adaptiveEngine,
              ),
            );
      if (_readiness == null &&
          catchUpFrom == null &&
          AppDateUtils.isSameDay(_date, DateTime.now())) {
        _readiness = await _readinessService
            .assess(history)
            .then<WorkoutReadiness?>((value) => value)
            .catchError((Object _) => null);
      }
      final shiftFuture = catchUpFrom != null
          ? Future<WorkoutShiftOffer?>.value()
          : _shiftService.offerFor(
              date: _date,
              activeProgram: state.activeProgram,
              sessions: history,
              todayPlan: _plan,
            );
      final catchUpFuture = catchUpFrom != null
          ? Future<WorkoutPlanEntity?>.value()
          : _pendingCatchUpOf(state.activeProgram, history);
      final offers = await Future.wait<Object?>([shiftFuture, catchUpFuture]);
      _shiftOffer = offers[0] as WorkoutShiftOffer?;
      _pendingCatchUp = offers[1] as WorkoutPlanEntity?;
      final pending = _pendingCatchUp;
      if (pending != null && _plan == null) {
        _catchUpFrom = pending.date;
        _plan = pending;
        _pendingCatchUp = null;
      }
      _session = _primarySessionOf([
        for (final session in history)
          if (AppDateUtils.isSameDay(session.date, _date)) session,
      ]);
      _nextPlan = _isRestDay ? await _planService.nextPlanAfter(_date) : null;
      _answers = await _answersService.loadAnswers().catchError(
        (Object _) => <String, dynamic>{},
      );
      _checkInSplit = GymSplitPreference.of(
        _answers[GymProfileBuilder.splitKey],
      ).answer;
      _checkInMuscles
        ..clear()
        ..addAll([
          for (final item
              in _answers[GymProfileBuilder.musclesKey] as List? ?? const [])
            if (item is String) item,
        ]);
      _secondaryPlan = await _secondaryPlanOf(state.activeProgram, history);
      final plan = _plan;
      _isGymPlacement = plan != null && GymPlanMapper.isPlan(plan);
      _needsPlacement = plan == null
          ? false
          : _isGymPlacement
          ? !(await _gymStateService.load()).isTested
          : CalisthenicsPlanMapper.isPlan(plan) &&
                CalisthenicsPlacement.needsPlacement(
                  await _calisthenicsService.loadProfile(),
                );
      _errorMessage = null;
      _watchSessions();
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = _loadFailure;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<WorkoutPlanEntity?> _secondaryPlanOf(
    ActiveProgramEntry? activeProgram,
    List<WorkoutSessionEntity> history,
  ) async {
    if (!_isToday || activeProgram == null || _catchUpFrom != null) {
      return null;
    }
    try {
      final answers = _answers;
      final weekday = SecondarySessionBuilder.weekdayOf(
        training: activeProgram.weekdays,
        keyWeekdays: const {},
      );
      if (weekday != _date.weekday) return null;
      final weekStart = AppDateUtils.startOfWeek(_date);
      final doneThisWeek = history.any(
        (session) =>
            !session.date.isBefore(weekStart) &&
            session.exercises.any(
              (entry) => entry.id.startsWith(SecondarySessionBuilder.idPrefix),
            ),
      );
      if (doneThisWeek) return null;
      return await _planService.secondaryPlanFor(_date, answers: answers);
    } catch (_) {
      return null;
    }
  }

  bool get offersSecondary => _secondaryPlan != null;

  static const List<String> checkInMuscles = [
    'Chest',
    'Back',
    'Shoulders',
    'Arms',
    'Legs',
    'Glutes',
    'Core',
  ];

  List<String> get checkInSplits => [
    for (final split in GymSplitPreference.values) split.answer,
  ];

  bool get offersSplitCheckIn {
    final plan = _plan;
    return plan != null &&
        GymPlanMapper.isPlan(plan) &&
        GymWeeks.weekOfPlan(plan) == GymPathways.checkInWeek &&
        _answers[OnboardingAnswersService.splitCheckedInKey] != true;
  }

  String get checkInSplit => _checkInSplit;

  Set<String> get selectedCheckInMuscles => Set.unmodifiable(_checkInMuscles);

  bool get isSavingCheckIn => _isSavingCheckIn;

  String get checkInTitle => 'Week-2 check-in';

  String get checkInMessage =>
      GymPathways.splitNote(GymSplitPreference.of(_checkInSplit)) ??
      'Pick the split you enjoy and any muscles to prioritise. WAVE keeps '
          'every muscle at twice a week and adds 1 set on 1–2 accessory rows '
          'for your focus muscles, inside the safe weekly range.';

  String get checkInSplitTitle => 'Split';

  String get checkInMusclesTitle => 'Focus muscles (optional)';

  String get checkInActionLabel => 'Save check-in';

  void selectCheckInSplit(String split) {
    _checkInSplit = split;
    notifyListeners();
  }

  void toggleCheckInMuscle(String muscle) {
    if (!_checkInMuscles.remove(muscle)) _checkInMuscles.add(muscle);
    notifyListeners();
  }

  Future<void> saveSplitCheckIn() async {
    final active = _activeProgram;
    if (_isSavingCheckIn) return;
    _isSavingCheckIn = true;
    notifyListeners();
    try {
      await _answersService.saveGymCheckIn(
        split: _checkInSplit,
        muscles: _checkInMuscles.toList(),
      );
      if (active != null) {
        await _planService.rebuildPlanFor(_date, activeProgram: active);
      }
      _isSavingCheckIn = false;
      await load();
      return;
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = _shiftFailure;
    }
    _isSavingCheckIn = false;
    notifyListeners();
  }

  String get secondaryTitle => _secondaryPlan?.name ?? '';

  String get secondaryMessage => _compact(_secondaryPlan?.insight ?? '');

  static String _compact(String text) =>
      text.replaceAll(RegExp(r'\n\s*\n'), '\n');

  String get secondaryActionLabel =>
      'Start ${SecondarySessionBuilder.minutes}-min session';

  ActiveWorkoutArgs? get secondaryWorkoutArgs {
    final plan = _secondaryPlan;
    if (plan == null) return null;
    return ActiveWorkoutArgs(date: _date, plan: plan, history: _history);
  }

  Future<WorkoutDiscipline> _loadAnswersDiscipline() async {
    try {
      return WorkoutDiscipline.fromAnswers(await _answersService.loadAnswers());
    } catch (_) {
      return _answersDiscipline;
    }
  }

  Future<WorkoutPlanEntity?> _pendingCatchUpOf(
    ActiveProgramEntry? activeProgram,
    List<WorkoutSessionEntity> history,
  ) async {
    if (!_isToday || activeProgram == null) return null;
    final yesterday = _yesterday;
    final isDone = history.any(
      (session) => session.fulfillsPlanOn(yesterday) && session.isCompleted,
    );
    if (isDone) return null;
    final plans = await _planService.watchCatchUps(_date).first;
    for (final plan in plans) {
      if (AppDateUtils.isSameDay(plan.date, yesterday) &&
          plan.programId == activeProgram.id) {
        return plan;
      }
    }
    return null;
  }

  bool get isShifting => _isShifting;

  bool get canShift => _shiftOffer != null;

  String get shiftTitle => _shiftOffer?.title ?? '';

  String get shiftMessage => _shiftOffer?.message ?? '';

  String get shiftLockedMessage => _shiftOffer?.lockedMessage ?? '';

  String get shiftLabel => _shiftOffer?.actionLabel ?? '';

  Future<WorkoutReadiness> _assessReadiness(
    List<WorkoutSessionEntity> history,
  ) async => _readiness = await _readinessService.assess(history);

  bool get offersStillTrain {
    final plan = _plan;
    final readiness = _readiness;
    return plan != null &&
        readiness != null &&
        readiness.trainingDone &&
        _activeProgram != null &&
        action == TodaysWorkoutAction.start &&
        AppDateUtils.isSameDay(_date, DateTime.now());
  }

  String get stillTrainTitle => 'Still want to train?';

  String get stillTrainMessage =>
      'Your activity already did the work today. WAVE can build a STEADY '
      'session that leaves out the areas it used, with no top sets or tests.';

  String get stillTrainActionLabel => 'I still want to train';

  Future<void> chooseStillTrain() async {
    final active = _activeProgram;
    if (active == null || _isShifting) return;
    _isShifting = true;
    notifyListeners();
    try {
      await _settingsService.setStillTrain(_date);
      await _planService.rebuildPlanFor(_date, activeProgram: active);
      _readiness = null;
      _isShifting = false;
      await load();
      return;
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = _shiftFailure;
    }
    _isShifting = false;
    notifyListeners();
  }

  Future<void> shiftSchedule() async {
    final active = _activeProgram;
    final offer = _shiftOffer;
    if (active == null || offer == null || _isShifting) return;
    _isShifting = true;
    notifyListeners();
    try {
      await _shiftService.apply(offer, active);
      _isShifting = false;
      await load();
      return;
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = _shiftFailure;
    }
    _isShifting = false;
    notifyListeners();
  }

  IconData get _workoutIcon {
    final plan = _plan;
    if (plan == null) return AppIcons.workouts;
    final source = '${plan.name} ${plan.focus}'.toLowerCase();
    for (final entry in _iconByKeyword.entries) {
      if (source.contains(entry.key)) return entry.value;
    }
    return AppIcons.workouts;
  }

  TodayWorkoutItem? get workout {
    final plan = _plan;
    if (plan == null) return null;
    return TodayWorkoutItem(
      statusLabel: switch (action) {
        TodaysWorkoutAction.start => null,
        TodaysWorkoutAction.resume => 'In Progress',
        TodaysWorkoutAction.viewSummary => 'Completed',
      },
      statusIcon: switch (action) {
        TodaysWorkoutAction.start => null,
        TodaysWorkoutAction.resume => AppIcons.timer,
        TodaysWorkoutAction.viewSummary => AppIcons.check,
      },
      name: plan.name,
      icon: _workoutIcon,
      imageUrl: ProgramArtwork.ofPlan(plan),
      programLabel: isCatchUp
          ? 'Missed ${AppDateUtils.weekdayName(plan.date)}, '
                '${AppDateUtils.dayMonth(plan.date)} · Catch-up'
          : plan.programLabel,
      stats: [
        WorkoutStatItem(
          icon: AppIcons.timer,
          title: 'Duration',
          value: '${plan.durationMinutes}',
          unit: 'min',
        ),
        WorkoutStatItem(
          icon: AppIcons.target,
          title: 'Focus',
          value: plan.focus,
          unit: '',
        ),
        if (_discipline == WorkoutDiscipline.yoga)
          WorkoutStatItem(
            icon: AppIcons.yoga,
            title: 'Poses',
            value: '${plan.exercises.length}',
            unit: 'total',
          )
        else
          WorkoutStatItem(
            icon: AppIcons.progress,
            title: 'Sets',
            value: '${plan.totalSets}',
            unit: 'total',
          ),
      ],
      goalTitle: isCatchUp
          ? 'Catch-up Goal'
          : _isToday
          ? "Today's Goal"
          : "${AppDateUtils.weekdayName(_date)}'s Goal",
      goal: plan.goal,
      insight: _compact(plan.insight),
      exerciseCountLabel: _discipline.countLabel(plan.exercises.length),
      sections: _sectionsOf(plan),
      muscles: MuscleTargetsItem.of(
        MuscleTargeting.ofEntries(plan.exercises),
        title: 'Muscles Targeted',
      ),
    );
  }

  List<WorkoutSectionItem> _sectionsOf(WorkoutPlanEntity plan) {
    final progress = {
      for (final entry in _session?.exercises ?? const <WorkoutEntryEntity>[])
        entry.id: entry,
    };
    final grouped = {
      for (final kind in WorkoutSectionKind.values)
        kind: [
          for (final entry in plan.exercises)
            if (entry.section == kind) progress[entry.id] ?? entry,
        ],
    }..removeWhere((kind, entries) => entries.isEmpty);
    final estimates = {
      for (final group in grouped.entries)
        group.key: group.value.fold<int>(
          0,
          (total, entry) => total + WorkoutMetrics.estimatedSecondsOf(entry),
        ),
    };
    final estimatedTotal = estimates.values.fold<int>(0, (a, b) => a + b);
    return [
      for (final group in grouped.entries)
        WorkoutSectionItem(
          id: group.key.id,
          icon: group.key.icon,
          title: group.key.title,
          countLabel:
              '${_discipline.countLabel(group.value.length)} · '
              '${_sectionMinutesOf(estimates[group.key]!, estimatedTotal, plan)}'
              ' min',
          status: _sectionStatusOf(group.value),
          isExpanded: _expandedSectionIds.contains(group.key.id),
          exercises: [for (final entry in group.value) _exerciseOf(entry)],
        ),
    ];
  }

  int _sectionMinutesOf(int seconds, int totalSeconds, WorkoutPlanEntity plan) {
    if (totalSeconds == 0) return 1;
    final minutes = (plan.durationMinutes * seconds / totalSeconds).round();
    return minutes < 1 ? 1 : minutes;
  }

  WorkoutSectionStatus _sectionStatusOf(List<WorkoutEntryEntity> entries) {
    if (entries.every((entry) => entry.isDone)) {
      return WorkoutSectionStatus.completed;
    }
    if (entries.any((entry) => entry.sets.isNotEmpty || entry.isDone)) {
      return WorkoutSectionStatus.active;
    }
    return WorkoutSectionStatus.pending;
  }

  WorkoutExerciseItem _exerciseOf(WorkoutEntryEntity exercise) {
    final unit = exercise.isTimed ? 'sec' : 'reps';
    return WorkoutExerciseItem(
      id: exercise.id,
      name: exercise.name,
      imageUrl: WorkoutCatalogData.imageOf(
        exercise.exerciseId,
        exercise.imageUrl,
      ),
      setsLabel: '${exercise.targetSets} sets x ${exercise.targetReps} $unit',
      weightLabel: exercise.isBodyweight
          ? 'BW'
          : '${NumberFormatter.grouped(exercise.targetWeightKg!.round())} kg',
      restLabel: _restLabel(exercise.restSeconds),
      volumeLabel: exercise.isBodyweight
          ? '—'
          : NumberFormatter.grouped(exercise.targetVolumeKg.round()),
    );
  }

  String _restLabel(int seconds) {
    final minutes = seconds ~/ _secondsPerMinute;
    final remainder = seconds % _secondsPerMinute;
    return '$minutes:${remainder.toString().padLeft(2, '0')}';
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sessionSubscription?.cancel();
    _contentSubscription?.cancel();
    super.dispose();
  }
}
