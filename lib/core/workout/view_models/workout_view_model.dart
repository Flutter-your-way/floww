import 'dart:async';
import 'dart:math' as math;
import 'package:floww/core/workout/services/custom_plan_builder.dart';
import 'package:floww/core/gym/services/gym_catalog.dart';
import 'package:floww/core/gym/services/gym_library.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/dates/date_change_direction.dart';
import 'package:floww/config/utils/dates/day_rollover_timer.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/training_content/services/training_content.dart';
import 'package:floww/core/calisthenics/models/cal_user_state.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_profile_builder.dart';
import 'package:floww/core/calisthenics/services/calisthenics_catalog.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library_presenter.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/calisthenics/services/calisthenics_principles_service.dart';
import 'package:floww/core/calisthenics/services/calisthenics_state_service.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/services/muscle_map_service.dart';
import 'package:floww/core/recovery/services/muscle_targeting.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';
import 'package:floww/core/wave/models/wave_pending_plan.dart';
import 'package:floww/core/wave/services/wave_plan_approval_service.dart';
import 'package:floww/core/workout/models/active_workout_args.dart';
import 'package:floww/core/workout/models/workout_plan_build_step.dart';
import 'package:floww/core/workout/models/program_artwork.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/program_start_config.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/models/todays_workout_args.dart';
import 'package:floww/core/workout/models/workout_course_view_data.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/services/workout_hero_presenter.dart';
import 'package:floww/core/workout/models/workout_history.dart';
import 'package:floww/core/workout/models/workout_shift_offer.dart';
import 'package:floww/core/workout/models/workout_tab.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';
import 'package:floww/core/workout/services/workout_course_presenter.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';
import 'package:floww/core/workout/services/workout_history_analyzer.dart';
import 'package:floww/core/workout/services/workout_metrics.dart';
import 'package:floww/core/workout/services/workout_level_rule.dart';
import 'package:floww/core/workout/services/workout_plan_build_service.dart';
import 'package:floww/core/workout/services/workout_plan_generator_service.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/workout/services/workout_program_progress.dart';
import 'package:floww/core/workout/services/workout_program_service.dart';
import 'package:floww/core/workout/services/workout_plan_banner_service.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/core/workout/services/workout_shift_service.dart';
import 'package:floww/core/yoga/data/yoga_module_data.dart';
import 'package:floww/core/yoga/models/yoga_course_view_data.dart';
import 'package:floww/core/yoga/models/yoga_library_guide.dart';
import 'package:floww/core/workout/models/move_library_view_data.dart';
import 'package:floww/core/yoga/models/yoga_profile.dart';
import 'package:floww/core/yoga/services/yoga_course_service.dart';
import 'package:floww/core/yoga/services/yoga_library_presenter.dart';
import 'package:floww/core/yoga/services/yoga_plan_mapper.dart';
import 'package:floww/core/calisthenics/data/cal_principles_copy.dart';
import 'package:floww/config/constants/app_icons.dart';

enum WorkoutDayStatus { past, today, future }

enum WorkoutPrimaryAction { start, resume }

enum _WorkoutFeed {
  answers,
  sessions,
  state,
  programs,
  plan,
  catchUps,
  ensured,
}

class WorkoutViewModel extends ChangeNotifier {
  WorkoutViewModel(
    this._sessionService,
    this._planService,
    this._programService,
    this._catalogService,
    WorkoutPlanGeneratorService generatorService, {
    OnboardingAnswersService? answersService,
    CalisthenicsPrinciplesService? principlesService,
    MuscleMapService? muscleMapService,
    WavePlanApprovalService? approvalService,
    CalisthenicsStateService? calStateService,
  }) : _selectedDate = AppDateUtils.dateOnly(DateTime.now()),
       _approvalService = approvalService ?? WavePlanApprovalService(),
       _muscleMapService = muscleMapService ?? MuscleMapService(),
       _answersService = answersService ?? OnboardingAnswersService(),
       _calStateService = calStateService ?? CalisthenicsStateService(),
       _principlesService =
           principlesService ?? CalisthenicsPrinciplesService(),
       _shiftService = WorkoutShiftService(_planService),
       _buildService = WorkoutPlanBuildService(
         generatorService: generatorService,
         programService: _programService,
         catalogService: _catalogService,
         planService: _planService,
         answersService: answersService,
       ) {
    _dayRollover = DayRolloverTimer(_onNewDay);
    unawaited(_loadCalPrinciplesRead());
    unawaited(refreshCalisthenicsState());
    unawaited(_loadPlanBannerDismissed());
    unawaited(_loadMuscleMap());
    _watchPendingPlan();
    _start();
  }

  static const String _pendingPlanTitle = 'New plan waiting for approval';
  static const String _pendingPlanMessage =
      'WAVE has a plan change ready for you. Nothing in Workouts changes '
      'until you approve it in the chat.';
  static const String _pendingPlanAction = 'Review in WAVE';

  final WavePlanApprovalService _approvalService;
  StreamSubscription<WavePendingPlan?>? _pendingPlanSubscription;
  WavePendingPlan? _pendingPlan;

  DateTime? get pendingPlanDay => _pendingPlan?.day;

  WorkoutPlanBuilderItem? get pendingPlanBanner => _pendingPlan == null
      ? null
      : const WorkoutPlanBuilderItem(
          title: _pendingPlanTitle,
          message: _pendingPlanMessage,
          actionLabel: _pendingPlanAction,
        );

  void _watchPendingPlan() {
    _pendingPlanSubscription = _approvalService.watch().listen((pending) {
      _pendingPlan = pending;
      notifyListeners();
    }, onError: (Object error) => debugPrint('pending plan failed: $error'));
  }

  static const int _selectableRangeDays = 5 * 365;
  static const int _weekdayReferenceDays = 6;
  static const int _heartRateAxisSteps = 4;
  static const int _secondsPerMinute = 60;
  static const String _loadFailure = 'Could not load your workouts.';
  static const int _historyMinWeeks = 8;
  static const int _historyMaxDays = 182;
  static const int _recentHistoryWeeks = 2;
  static const int _percent = 100;
  static const double _strongAdherence = 0.8;
  static const int _strongAdherenceMinPlanned = 3;
  static const int _agendaMinEntries = 2;
  static const int _fallbackSets = 3;
  static const int _fallbackReps = 10;
  static const int _reportWeeks = 4;
  static const double _readyAdherence = WorkoutLevelRule.readyAdherence;
  static const double _steadyAdherence = WorkoutLevelRule.steadyAdherence;
  static const String _gymExperienceKey = 'gym_experience';
  static const String _yogaExperienceKey = 'yoga_experience';
  static const String _allFilter = 'all';
  static const String _mineFilter = 'mine';

  final WorkoutSessionService _sessionService;
  final WorkoutPlanService _planService;
  final WorkoutProgramService _programService;
  final WorkoutCatalogService _catalogService;
  final WorkoutPlanBuildService _buildService;
  final WorkoutShiftService _shiftService;
  final OnboardingAnswersService _answersService;
  final CalisthenicsPrinciplesService _principlesService;
  final CalisthenicsStateService _calStateService;
  CalUserState _calState = CalUserState.empty;
  final WorkoutPlanBannerService _planBannerService =
      WorkoutPlanBannerService();
  final MuscleMapService _muscleMapService;
  bool? _calPrinciplesRead;

  StreamSubscription<Map<String, dynamic>>? _answersSubscription;
  StreamSubscription<List<WorkoutSessionEntity>>? _sessionSubscription;
  String? _sessionSignature;
  StreamSubscription<WorkoutStateEntity>? _stateSubscription;
  StreamSubscription<List<WorkoutProgramEntity>>? _programSubscription;
  StreamSubscription<List<ExerciseCatalogEntry>>? _exerciseSubscription;
  Map<String, ExerciseCatalogEntry> _exerciseCatalog = const {};
  StreamSubscription<WorkoutPlanEntity?>? _planSubscription;
  StreamSubscription<List<WorkoutPlanEntity>>? _catchUpSubscription;

  DateTime _selectedDate;
  DateChangeDirection _dateDirection = DateChangeDirection.forward;
  WorkoutTab _selectedTab = WorkoutTab.overview;
  bool _tabReverse = false;
  int _contentGeneration = 0;
  late final DayRolloverTimer _dayRollover;

  List<WorkoutSessionEntity> _sessions = const [];
  List<WorkoutProgramEntity> _allPrograms = const [];
  Map<String, dynamic> _answers = const {};
  WorkoutDiscipline _answersDiscipline = WorkoutDiscipline.gym;
  WorkoutStateEntity _state = WorkoutStateEntity.empty;
  WorkoutPlanEntity? _plan;
  List<WorkoutPlanEntity> _catchUps = const [];
  bool _isPlanStale = false;
  bool _isCatchUpStale = false;
  Timer? _staleTimer;
  String? _focusedSessionId;
  bool _isBuildingPlan = false;
  bool _isPlanBannerDismissed = false;
  bool _isRenamingPlan = false;
  bool _autoBuildTried = false;
  bool _realignTried = false;
  bool _renewTried = false;
  String? _planBuildError;
  WorkoutPlanBuildStep _buildStep = WorkoutPlanBuildStep.library;
  double _libraryFraction = 0;
  DateTime _stepStartedAt = DateTime.now();
  Timer? _buildTicker;
  WorkoutShiftOffer? _shiftOffer;
  bool _isShifting = false;
  int _shiftRequest = 0;
  String _goalFilter = _allFilter;
  String? _levelFilter;
  WorkoutDiscipline? _selectedDiscipline;
  bool _isStartingExtra = false;
  String? _startingProgramId;
  bool _isBrowsingPrograms = true;
  List<WorkoutPlanEntity> _historyPlans = const [];
  List<Object?>? _historyCacheInputs;
  WorkoutHistoryOverviewItem? _historyCache;
  DateTime? _historyFrom;
  bool _historyLoaded = false;
  bool _showsFullHistory = false;
  List<WorkoutSessionEntity> _olderSessions = const [];
  List<WorkoutSessionEntity> _olderProgramSessions = const [];
  DateTime? _olderProgramBefore;
  bool _isHealingPlan = false;
  bool _metricsRefreshed = false;
  String? _healedProgramKey;
  int _historyRequest = 0;
  bool _isLoading = true;
  final Set<_WorkoutFeed> _pendingFeeds = {..._WorkoutFeed.values};
  Timer? _firstLoadTimer;
  static const Duration _firstLoadTimeout = Duration(seconds: 8);
  Future<void> _seeded = Future.value();
  bool _disposed = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;

  bool get showSectionLoader =>
      (_isLoading && !_isBuildingPlan) ||
      isHistoryLoading ||
      (_isStartingProgram && isOverviewTab);

  bool get _isStartingProgram => _startingProgramId != null;

  WorkoutDiscipline get discipline => _discipline;

  WorkoutDiscipline get _discipline {
    final program = _activeProgramEntity;
    return program == null || program.isGenerated || _isChatPlanActive
        ? _answersDiscipline
        : WorkoutDiscipline.ofProgram(program);
  }

  WorkoutDiscipline get selectedDiscipline =>
      _selectedDiscipline ?? _discipline;

  List<WorkoutProgramEntity> get _programs => [
    for (final program in _allPrograms)
      if ((selectedDiscipline.lists(program) &&
              !TrainingContent.hidesProgram(program.id)) ||
          (program.id == _state.activeProgram?.id &&
              (selectedDiscipline.matches(program) ||
                  (_isChatPlanActive && selectedDiscipline == _discipline))))
        program,
  ];

  WorkoutProgramEntity? get _activeProgramEntity {
    final active = _state.activeProgram;
    return active == null ? null : _programById(active.id);
  }

  CalProgram? get _courseProgram =>
      CalisthenicsLibrary.programOfCourse(_activeProgramEntity?.course);

  CalisthenicsProfile get calProfile =>
      CalisthenicsProfileBuilder.profileOf(_answers).copyWith(state: _calState);

  Future<void> refreshCalisthenicsState() async {
    final state = await _calStateService.load();
    if (_disposed) return;
    _calState = state;
    notifyListeners();
  }

  bool get _isYogaCourseActive =>
      YogaPlanMapper.isCourse(_activeProgramEntity?.course);

  YogaProfile get yogaProfile => YogaCourseService.profileOf(_answers);

  WorkoutCourseItem? get course {
    if (!isOverviewTab || dayStatus == WorkoutDayStatus.past) return null;
    if (showSuggestion) return null;
    final active = _state.activeProgram;
    if (active == null) return null;
    final calProgram = _courseProgram;
    if (_discipline == WorkoutDiscipline.calisthenics && calProgram != null) {
      return WorkoutCoursePresenter.calisthenics(
        program: calProgram,
        active: active,
        date: _selectedDate,
        profile: calProfile,
      );
    }
    if (_discipline == WorkoutDiscipline.yoga && _isYogaCourseActive) {
      return WorkoutCoursePresenter.yoga(
        active: active,
        date: _selectedDate,
        answers: _answers,
      );
    }
    return null;
  }

  List<YogaTimelineItem> get yogaSuryaSteps =>
      YogaLibraryPresenter.suryaStepsOf(yogaProfile);

  String get yogaSuryaIntro => YogaModuleData.suryaIntro;

  List<String> get yogaSuryaPacing => YogaModuleData.suryaPacing;

  CalLevel get calLevel =>
      _courseProgram?.level ?? CalisthenicsPlacement.levelOfProfile(calProfile);

  CalProgram get calProgram =>
      _courseProgram ?? CalisthenicsPlacement.programFor(calLevel);

  String get calLevelLabel => CalisthenicsCopy.levelName(calLevel);

  CalLibraryOverview get calLibrary => CalisthenicsLibraryPresenter.overviewOf(
    calProgram,
    calProfile,
    date: _selectedDate,
    dayName: _plan?.name,
  );

  String get calPrinciplesTitle => CalPrinciplesCopy.title;

  String get calPrinciplesSummary =>
      '${CalisthenicsLibraryPresenter.principleCount} principles · '
      '${CalisthenicsLibraryPresenter.stopRuleCount} stop rules';

  bool get showCalPrinciplesBadge => _calPrinciplesRead == false;

  List<LibraryGuideItem<CalHubSection>> get calGuides =>
      CalisthenicsLibraryPresenter.guidesOf(
        calLibrary,
        principlesTitle: calPrinciplesTitle,
        principlesSummary: calPrinciplesSummary,
        showPrinciplesBadge: showCalPrinciplesBadge,
      );

  List<LibraryGuideItem<YogaLibraryGuide>> get yogaGuides =>
      YogaLibraryPresenter.guides;

  void markCalPrinciplesRead() {
    if (_calPrinciplesRead == true) return;
    _calPrinciplesRead = true;
    notifyListeners();
    unawaited(_principlesService.markRead());
  }

  Future<void> _loadCalPrinciplesRead() async {
    final read = await _principlesService.hasRead();
    if (_calPrinciplesRead == true) return;
    _calPrinciplesRead = read;
    notifyListeners();
  }

  String? get _activeProgramName {
    final active = _state.activeProgram;
    if (active == null) return null;
    final program = _courseProgram;
    return program == null
        ? active.name
        : CalisthenicsCopy.programName(program);
  }

  bool get _activeMatchesDiscipline {
    final program = _activeProgramEntity;
    if (program == null || program.id != _state.generatedProgramId) {
      return true;
    }
    return _discipline.matches(program);
  }

  String? get errorMessage => _errorMessage;

  List<WorkoutTab> get tabs => WorkoutTab.values;

  WorkoutTab get selectedTab => _selectedTab;

  bool get tabReverse => _tabReverse;

  int get contentGeneration => _contentGeneration;

  DateTime get selectedDate => _selectedDate;

  DateChangeDirection get dateDirection => _dateDirection;

  DateTime get _today => AppDateUtils.dateOnly(DateTime.now());

  int? _firstRecordYear;

  Future<int> firstRecordYear() async {
    final cached = _firstRecordYear;
    if (cached != null) return cached;
    final first = await _sessionService.fetchFirstSessionDate();
    return _firstRecordYear = (first ?? _today).year;
  }

  DateTime get firstSelectableDate =>
      AppDateUtils.addDays(_today, -_selectableRangeDays);

  DateTime get lastSelectableDate =>
      AppDateUtils.addDays(_today, _selectableRangeDays);

  bool get canGoPrevious => _selectedDate.isAfter(firstSelectableDate);

  bool get canGoNext => _selectedDate.isBefore(lastSelectableDate);

  WorkoutDayStatus get dayStatus {
    final today = _today;
    if (AppDateUtils.isSameDay(_selectedDate, today)) {
      return WorkoutDayStatus.today;
    }
    return _selectedDate.isAfter(today)
        ? WorkoutDayStatus.future
        : WorkoutDayStatus.past;
  }

  bool get isOverviewTab => _selectedTab == WorkoutTab.overview;

  bool get showDateSelector => isOverviewTab;

  String get titlePrefix => !showDateSelector
      ? 'Your'
      : dayStatus == WorkoutDayStatus.today
      ? 'Today\'s'
      : '${AppDateUtils.weekdayName(_selectedDate)}\'s';

  String get typeTitle => selectedDiscipline.label;

  bool get isTypeTitleReady => !_pendingFeeds.contains(_WorkoutFeed.answers);

  String get typeSemanticLabel =>
      'Workout type: ${selectedDiscipline.label}. Change';

  String get dateLabel => AppDateUtils.dayMonth(
    _selectedDate,
    withYear: _selectedDate.year != _today.year,
  );

  void _arrived(_WorkoutFeed feed) {
    if (!_pendingFeeds.remove(feed) || _pendingFeeds.isNotEmpty) return;
    _firstLoadTimer?.cancel();
    _isLoading = false;
  }

  void _finishFirstLoad() {
    if (!_isLoading) return;
    _pendingFeeds.clear();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _start() async {
    _firstLoadTimer?.cancel();
    _firstLoadTimer = Timer(_firstLoadTimeout, _finishFirstLoad);
    _seeded = _catalogService.ensureSeeded();
    unawaited(_seeded.then((_) {}, onError: _onError));

    _answersSubscription = _answersService.watchAnswers().listen(
      (answers) {
        _answers = answers;
        final discipline = WorkoutDiscipline.fromAnswers(answers);
        if (discipline != _answersDiscipline) {
          _answersDiscipline = discipline;
          _contentGeneration++;
          _realignTried = false;
          unawaited(_realignPlan());
          _selectedDiscipline = null;
          _goalFilter = _allFilter;
          _levelFilter = null;
          _isBrowsingPrograms = true;
          _shiftOffer = null;
          unawaited(_refreshShiftOffer());
        }
        _arrived(_WorkoutFeed.answers);
        notifyListeners();
      },
      onError: (_) {
        _arrived(_WorkoutFeed.answers);
        notifyListeners();
      },
    );

    _sessionSubscription = _sessionService.watchRecentSessions().listen((
      sessions,
    ) {
      _sessions = sessions;
      _arrived(_WorkoutFeed.sessions);
      _errorMessage = null;
      notifyListeners();
      final signature = [
        for (final session in sessions) '${session.id}:${session.status.name}',
      ].join(',');
      if (signature != _sessionSignature) {
        _sessionSignature = signature;
        unawaited(_refreshShiftOffer());
      }
      unawaited(_refreshStaleMetrics());
      unawaited(_loadOlderProgramSessions());
      final loadedFrom = _historyFrom;
      if (loadedFrom == null || _historyStart.isBefore(loadedFrom)) {
        _reloadHistoryIfVisible();
      }
    }, onError: _onError);

    _stateSubscription = _programService.watchState().listen((state) {
      _state = state;
      if (state.activeProgram?.id == _startingProgramId) {
        _startingProgramId = null;
      }
      _arrived(_WorkoutFeed.state);
      notifyListeners();
      unawaited(_loadOlderProgramSessions());
      if (!_autoBuildTried &&
          !state.hasGeneratedPlan &&
          !state.hasStoppedProgram &&
          state.activeProgram == null) {
        _autoBuildTried = true;
        unawaited(buildPlan(showResult: false));
      }
      if (!_renewTried &&
          WorkoutPlanBuildService.isGeneratedActive(state) &&
          WorkoutPlanBuildService.hasEnded(state, _today)) {
        _renewTried = true;
        unawaited(_renewPlan());
      }
      if (state.hasGeneratedPlan) unawaited(_realignPlan());
      unawaited(
        _ensurePlan().whenComplete(() {
          if (_disposed) return;
          _arrived(_WorkoutFeed.ensured);
          notifyListeners();
        }),
      );
      unawaited(_refreshShiftOffer());
      _reloadHistoryIfVisible();
    }, onError: _onError);

    _programSubscription = _catalogService.watchPrograms().listen((programs) {
      _allPrograms = [
        for (final program in programs)
          if (program.isGenerated)
            program
          else if (CalisthenicsLibrary.programOfCourse(program.course)
              case final cal?)
            CalisthenicsCatalog.programOf(cal)
          else if (GymLibrary.programOfCourse(program.course) case final gym?)
            GymCatalog.programOf(gym)
          else
            program,
      ];
      _arrived(_WorkoutFeed.programs);
      notifyListeners();
      unawaited(_healStalePlan());
      unawaited(_renameGeneratedPlan());
    }, onError: _onError);

    _exerciseSubscription = _catalogService.watchExercises().listen((
      exercises,
    ) {
      _exerciseCatalog = {
        for (final exercise in exercises) exercise.id: exercise,
      };
    }, onError: (_) {});

    _watchPlan();
  }

  void _watchPlan() {
    _planSubscription?.cancel();
    _planSubscription = _planService.watchPlan(_selectedDate).listen((plan) {
      _plan = plan;
      _isPlanStale = false;
      _arrived(_WorkoutFeed.plan);
      notifyListeners();
      unawaited(_refreshShiftOffer());
      unawaited(_healStalePlan());
    }, onError: _onError);
    _catchUpSubscription?.cancel();
    _catchUpSubscription = _planService.watchCatchUps(_selectedDate).listen((
      plans,
    ) {
      _catchUps = plans;
      _isCatchUpStale = false;
      _arrived(_WorkoutFeed.catchUps);
      notifyListeners();
    }, onError: _onError);
  }

  Future<void> _refreshStaleMetrics() async {
    if (_metricsRefreshed) return;
    _metricsRefreshed = true;
    try {
      await _sessionService.refreshMetrics(_sessions);
    } on WorkoutException catch (_) {
      _metricsRefreshed = false;
    }
  }

  Future<void> _healStalePlan() async {
    final plan = _plan;
    final active = _state.activeProgram;
    final program = _activeProgramEntity;
    if (plan == null ||
        active == null ||
        program == null ||
        program.isCustom ||
        _isHealingPlan ||
        _isBuildingPlan ||
        WorkoutPlanBuildService.isBuilding) {
      return;
    }
    if (plan.sessionId != null || plan.programId != program.id) return;
    if (WorkoutDiscipline.ofPlan(plan) ==
        WorkoutDiscipline.ofProgram(program)) {
      return;
    }
    final key = '${program.id}:${program.course}';
    if (_healedProgramKey == key) return;
    _healedProgramKey = key;
    _isHealingPlan = true;
    try {
      final fresh = await _catalogService.programById(program.id);
      final freshActive = (await _programService.loadState()).activeProgram;
      if (fresh == null ||
          freshActive == null ||
          freshActive.id != fresh.id ||
          WorkoutPlanBuildService.isBuilding ||
          WorkoutDiscipline.ofPlan(plan) ==
              WorkoutDiscipline.ofProgram(fresh)) {
        _healedProgramKey = null;
        return;
      }
      await _planService.scheduleProgram(fresh, freshActive, from: _today);
    } on WorkoutException catch (_) {
      _healedProgramKey = null;
    } finally {
      _isHealingPlan = false;
    }
  }

  Future<void> _ensurePlan() async {
    final active = _state.activeProgram;
    if (active == null || dayStatus == WorkoutDayStatus.past) return;
    try {
      await _planService.ensurePlanFor(_selectedDate, activeProgram: active);
    } on WorkoutException catch (error) {
      _onError(error);
    }
  }

  void _onError(Object error) {
    _firstLoadTimer?.cancel();
    _pendingFeeds.clear();
    _isLoading = false;
    _errorMessage = error is WorkoutException ? error.message : _loadFailure;
    notifyListeners();
  }

  Future<void> retry() async {
    _isLoading = true;
    _pendingFeeds
      ..clear()
      ..addAll(_WorkoutFeed.values);
    _errorMessage = null;
    notifyListeners();
    await _sessionSubscription?.cancel();
    await _stateSubscription?.cancel();
    await _programSubscription?.cancel();
    await _exerciseSubscription?.cancel();
    await _planSubscription?.cancel();
    await _catchUpSubscription?.cancel();
    await _start();
    _reloadHistoryIfVisible();
  }

  DateTime get _historyStart {
    final today = _today;
    var start = AppDateUtils.addDays(
      AppDateUtils.startOfWeek(today),
      -DateTime.daysPerWeek * (_historyMinWeeks - 1),
    );
    for (final session in _historySessions) {
      if (session.date.isBefore(start)) {
        start = AppDateUtils.startOfWeek(session.date);
      }
    }
    if (_showsFullHistory) return start;
    final floor = AppDateUtils.startOfWeek(
      AppDateUtils.addDays(today, -_historyMaxDays),
    );
    return start.isBefore(floor) ? floor : start;
  }

  void _reloadHistoryIfVisible() {
    if (_selectedTab == WorkoutTab.history) unawaited(_loadHistory());
  }

  Future<void> _loadHistory() async {
    final request = ++_historyRequest;
    final from = _historyStart;
    final end = AppDateUtils.addDays(AppDateUtils.endOfWeek(_today), 1);
    try {
      final plans = await _planService.loadScheduleBetween(
        from,
        end,
        activeProgram: _state.activeProgram,
      );
      if (request != _historyRequest) return;
      _historyPlans = plans;
    } on WorkoutException catch (error) {
      if (request != _historyRequest) return;
      _historyPlans = const [];
      _onError(error);
    }
    _historyFrom = from;
    _historyLoaded = true;
    notifyListeners();
  }

  List<WorkoutSessionEntity> get _daySessions => [
    for (final session in _sessions)
      if (AppDateUtils.isSameDay(session.date, _selectedDate) &&
          !_isLeftBehind(session))
        session,
  ];

  bool _isLeftBehind(WorkoutSessionEntity session) =>
      session.isReplaced &&
      dayStatus == WorkoutDayStatus.today &&
      session.id != _focusedSessionId;

  WorkoutSessionEntity? get _selectedSession {
    final sessions = _daySessions;
    if (sessions.isEmpty) return null;
    for (final session in sessions) {
      if (session.id == _focusedSessionId) return session;
    }
    for (final session in sessions) {
      if (session.isInProgress) return session;
    }
    return sessions.first;
  }

  WorkoutSessionEntity? _sessionFor(DateTime planDate) {
    WorkoutSessionEntity? completed;
    for (final session in _daySessions) {
      if (!session.fulfillsPlanOn(planDate)) continue;
      if (session.isInProgress) return session;
      if (session.isCompleted) completed ??= session;
    }
    return completed;
  }

  WorkoutPlanEntity? _planFor(DateTime planDate) {
    if (AppDateUtils.isSameDay(planDate, _selectedDate)) return _plan;
    for (final plan in _catchUps) {
      if (AppDateUtils.isSameDay(plan.date, planDate)) return plan;
    }
    return null;
  }

  List<_DayWorkout> get _dayWorkouts {
    final workouts = <_DayWorkout>[];
    final matched = <String>{};
    final plan = _plan;
    if (plan != null) {
      final session = _sessionFor(_selectedDate);
      if (session != null) matched.add(session.id);
      workouts.add(
        _DayWorkout(planDate: _selectedDate, plan: plan, session: session),
      );
    }
    final activeId = _state.activeProgram?.id;
    final catchUpDay = AppDateUtils.addDays(_selectedDate, -1);
    for (final catchUp in _catchUps) {
      final session = _sessionFor(catchUp.date);
      if (session == null &&
          (catchUp.programId != activeId ||
              !AppDateUtils.isSameDay(catchUp.date, catchUpDay))) {
        continue;
      }
      if (session != null) matched.add(session.id);
      workouts.add(
        _DayWorkout(
          planDate: catchUp.date,
          plan: catchUp,
          session: session,
          isCatchUp: true,
        ),
      );
    }
    for (final session in _daySessions.reversed) {
      if (matched.contains(session.id)) continue;
      if (!session.isCompleted && !session.isInProgress) continue;
      workouts.add(
        _DayWorkout(
          planDate: session.scheduledDate,
          session: session,
          isCatchUp: session.isCatchUp,
        ),
      );
    }
    return workouts;
  }

  _DayWorkout? get _nextPending {
    for (final workout in _dayWorkouts) {
      if (workout.session == null && workout.plan != null) return workout;
    }
    return null;
  }

  _DayWorkout? _workoutById(String id) {
    for (final workout in _dayWorkouts) {
      if (workout.id == id) return workout;
    }
    return null;
  }

  String? get overviewWorkoutId => _selectedSession?.id;

  bool get isOverviewActive {
    final active = _activeSession;
    return active != null && _selectedSession?.id == active.id;
  }

  WorkoutPrimaryAction? get primaryAction {
    if (dayStatus != WorkoutDayStatus.today) return null;
    if (_activeSession != null) return WorkoutPrimaryAction.resume;
    if (_nextPending != null) return WorkoutPrimaryAction.start;
    if (needsProgram) return null;
    return _daySessions.isEmpty ? WorkoutPrimaryAction.start : null;
  }

  bool get canLogWorkout =>
      dayStatus == WorkoutDayStatus.today &&
      _activeSession == null &&
      (_state.activeProgram != null || isLoggingMode);

  bool get isLogWorkoutPrimary =>
      canLogWorkout && primaryAction != WorkoutPrimaryAction.start;

  String get logWorkoutLabel => 'Log Workout';

  bool get showStartActions =>
      !_isLoading &&
      !_isStartingProgram &&
      isOverviewTab &&
      isPlanDiscipline &&
      (canLogWorkout || primaryAction == WorkoutPrimaryAction.start);

  void focusSession(String id) {
    _focusedSessionId = id;
    if (_selectedTab != WorkoutTab.overview) {
      selectTab(WorkoutTab.overview);
      return;
    }
    notifyListeners();
  }

  String get primaryActionLabel => _nextPending?.isCatchUp ?? false
      ? 'Start Catch-up'
      : _discipline.startLabel;

  TodaysWorkoutArgs get startArgs {
    final next = _nextPending;
    return TodaysWorkoutArgs(
      date: _selectedDate,
      catchUpFrom: next != null && next.isCatchUp ? next.planDate : null,
    );
  }

  WorkoutSessionEntity? get _activeSession {
    if (dayStatus != WorkoutDayStatus.today) return null;
    for (final session in _daySessions) {
      if (session.isInProgress) return session;
    }
    return null;
  }

  bool get isTimerPaused => _activeSession?.isTimerPaused ?? false;

  String get activeStatusLabel => isTimerPaused ? 'Paused' : 'In Progress';

  String get activeProgressLabel {
    final session = _activeSession;
    if (session == null) return '';
    var logged = 0;
    for (final exercise in session.exercises) {
      logged += exercise.workingSetCount;
    }
    return '$logged/${session.plannedSets} sets';
  }

  Future<void> toggleTimer() async {
    final session = _activeSession;
    if (session == null) return;
    final now = DateTime.now();
    final updated = session.isTimerPaused
        ? session.resumedAt(now)
        : session.pausedAt(now);
    _sessions = [
      for (final entry in _sessions)
        if (entry.id == updated.id) updated else entry,
    ];
    notifyListeners();
    try {
      await _sessionService.saveTimer(updated);
    } on WorkoutException catch (error) {
      _onError(error);
    }
  }

  bool get hasPlan => _plan != null;

  ActiveWorkoutArgs get activeWorkoutArgs {
    final session = _activeSession;
    final plan = session == null
        ? _plan
        : session.isManual
        ? null
        : _planFor(session.scheduledDate);
    return ActiveWorkoutArgs(
      date: _selectedDate,
      plan: plan,
      history: plan == null ? null : _sessions,
      session: session,
    );
  }

  List<String?> get planImageUrls => [
    for (final plan in [?_plan, ..._catchUps])
      for (final exercise in plan.exercises)
        WorkoutCatalogData.imageOf(exercise.exerciseId, exercise.imageUrl),
  ];

  WorkoutAgendaItem? get agenda {
    if (!isOverviewTab) return null;
    final workouts = _dayWorkouts;
    if (workouts.length < _agendaMinEntries) return null;
    final focusedId = _selectedSession?.id;
    final hasActive = _activeSession != null;
    var done = 0;
    for (final workout in workouts) {
      if (workout.session?.isCompleted ?? false) done++;
    }
    final active = _state.activeProgram;
    return WorkoutAgendaItem(
      title: '$titlePrefix Plan',
      progressLabel: '$done of ${workouts.length} done',
      planLabel: active == null
          ? null
          : _programProgressLabel(active, _selectedDate),
      planProgress: active == null
          ? null
          : _programProgressOf(active, _selectedDate),
      entries: [
        for (final workout in workouts)
          _agendaEntryOf(workout, focusedId: focusedId, hasActive: hasActive),
      ],
    );
  }

  WorkoutAgendaEntryItem _agendaEntryOf(
    _DayWorkout workout, {
    required String? focusedId,
    required bool hasActive,
  }) {
    final session = workout.session;
    final plan = workout.plan;
    final isToday = dayStatus == WorkoutDayStatus.today;
    final status = session == null
        ? WorkoutAgendaStatus.pending
        : session.isCompleted
        ? WorkoutAgendaStatus.completed
        : WorkoutAgendaStatus.inProgress;
    final isFocused = session != null && session.id == focusedId;
    final action = switch (status) {
      WorkoutAgendaStatus.pending =>
        isToday && !hasActive ? WorkoutAgendaAction.start : null,
      WorkoutAgendaStatus.inProgress =>
        isToday ? WorkoutAgendaAction.resume : WorkoutAgendaAction.focus,
      WorkoutAgendaStatus.completed => WorkoutAgendaAction.focus,
    };
    return WorkoutAgendaEntryItem(
      id: workout.id,
      name: session?.name ?? plan?.name ?? '',
      tagLabel: workout.isCatchUp
          ? 'Catch-up · ${AppDateUtils.relativeDay(workout.planDate)}'
          : plan == null
          ? 'Logged'
          : 'Scheduled',
      metaLabel: _agendaMetaOf(workout),
      status: status,
      statusLabel: switch (status) {
        WorkoutAgendaStatus.pending =>
          isToday
              ? hasActive
                    ? 'Up next'
                    : 'Ready'
              : dayStatus == WorkoutDayStatus.future
              ? 'Planned'
              : 'Missed',
        WorkoutAgendaStatus.inProgress =>
          isToday ? activeStatusLabel : 'Missed',
        WorkoutAgendaStatus.completed => 'Completed',
      },
      action: action,
      actionLabel: switch (action) {
        WorkoutAgendaAction.start => 'Start',
        WorkoutAgendaAction.resume => 'Resume',
        WorkoutAgendaAction.focus => 'View',
        null => null,
      },
      isCatchUp: workout.isCatchUp,
      isFocused: isFocused,
      canRemove: workout.isCatchUp && session == null && isToday,
      imageUrl: plan == null
          ? ProgramArtwork.ofSession(session!)
          : ProgramArtwork.ofPlan(plan),
    );
  }

  String _agendaMetaOf(_DayWorkout workout) {
    final session = workout.session;
    final plan = workout.plan;
    if (session != null && session.isCompleted) {
      return '${_durationLabel(session.trackedSeconds)} min · '
          '${_discipline.countLabel(session.exerciseCount)} · '
          '${NumberFormatter.grouped(session.caloriesKcal)} kcal';
    }
    if (session != null) {
      var logged = 0;
      for (final exercise in session.exercises) {
        logged += exercise.workingSetCount;
      }
      return '$logged/${session.plannedSets} sets logged';
    }
    if (plan == null) return '';
    return '${plan.durationMinutes} min · '
        '${_discipline.countLabel(plan.exercises.length)}'
        '${_discipline == WorkoutDiscipline.yoga ? '' : ' · ${plan.totalSets} sets'}';
  }

  TodaysWorkoutArgs? startArgsFor(String id) {
    final workout = _workoutById(id);
    if (workout == null || workout.plan == null) return null;
    return TodaysWorkoutArgs(
      date: _selectedDate,
      catchUpFrom: workout.isCatchUp ? workout.planDate : null,
    );
  }

  ActiveWorkoutArgs? resumeArgsFor(String id) {
    final workout = _workoutById(id);
    final session = workout?.session;
    if (workout == null || session == null || !session.isInProgress) {
      return null;
    }
    final plan = workout.plan;
    return ActiveWorkoutArgs(
      date: _selectedDate,
      plan: plan,
      history: plan == null ? null : _sessions,
      session: session,
    );
  }

  String? sessionIdOf(String entryId) => _workoutById(entryId)?.session?.id;

  bool isSessionActive(String id) => _activeSession?.id == id;

  void focusEntry(String id) {
    final session = _workoutById(id)?.session;
    if (session == null || session.id == _focusedSessionId) return;
    _focusedSessionId = session.id;
    notifyListeners();
  }

  String removeCatchUpTitle(WorkoutAgendaEntryItem entry) =>
      'Skip ${entry.name}?';

  String removeCatchUpMessage(WorkoutAgendaEntryItem entry) {
    final planDate = _workoutById(entry.id)?.planDate;
    final day = planDate == null
        ? 'its original day'
        : AppDateUtils.relativeDay(planDate).toLowerCase();
    return 'This takes it off today\'s plan. It stays marked as missed for '
        '$day, and you can add it back from the missed workout card.';
  }

  String get removeCatchUpConfirmLabel => 'Remove';

  String get removeCatchUpCancelLabel => 'Keep it';

  Future<void> removeCatchUp(String id) async {
    final workout = _workoutById(id);
    final plan = workout?.plan;
    if (workout == null ||
        plan == null ||
        !workout.isCatchUp ||
        workout.session != null) {
      return;
    }
    try {
      await _planService.unscheduleCatchUp(plan);
    } on WorkoutException catch (error) {
      _onError(error);
    }
  }

  String _programProgressLabel(ActiveProgramEntry active, DateTime date) =>
      active.hasFixedLength
      ? '${active.name} · day ${active.dayNumberAt(date)} of '
            '${active.totalDays}'
      : '${active.name} · week ${active.weekAt(date)} of '
            '${active.totalWeeks}';

  double? _programProgressOf(ActiveProgramEntry active, DateTime date) {
    if (active.hasFixedLength) {
      return active.dayNumberAt(date) / active.totalDays;
    }
    if (active.totalWeeks <= 0) return null;
    return active.weekAt(date) / active.totalWeeks;
  }

  Future<void> _renameGeneratedPlan() async {
    if (_isRenamingPlan || _isBuildingPlan) return;
    WorkoutProgramEntity? stale;
    for (final program in _allPrograms) {
      if (program.needsGeneratedName) stale = program;
    }
    if (stale == null) return;
    _isRenamingPlan = true;
    try {
      final renamed = stale.copyWith(name: WorkoutProgramEntity.generatedName);
      await _catalogService.saveProgram(renamed);
      final active = (await _programService.loadState()).activeProgram;
      if (active != null && active.id == renamed.id) {
        await _planService.scheduleProgram(
          renamed,
          active.withProgram(renamed),
          from: _today,
          saveActive: true,
        );
      }
    } on WorkoutException catch (_) {
      return;
    } finally {
      _isRenamingPlan = false;
    }
  }

  bool get isBuildingPlan => _isBuildingPlan;

  bool get needsRebuildWarning =>
      _state.activeProgram != null && !_hasActiveEnded;

  String get rebuildWarningTitle => 'Replace your current plan?';

  String get rebuildWarningMessage {
    final name = _activeProgramName;
    return 'WAVE builds a new plan from today and replaces '
        '${name == null || name.isEmpty ? 'your current plan' : name}. '
        'Every upcoming session is overwritten, including exercise swaps, '
        'moved sessions and edits you made, and the program restarts from '
        'week 1. Workouts you already logged stay in your history.';
  }

  String get rebuildWarningConfirm => 'Rebuild Plan';

  String get rebuildWarningCancel => 'Keep Current Plan';

  bool get _isPlanBannerHidden =>
      _isPlanBannerDismissed &&
      !_isBuildingPlan &&
      _planBuildError == null &&
      !_hasActiveEnded;

  bool get _hasActiveEnded =>
      dayStatus != WorkoutDayStatus.past &&
      (_state.activeProgram?.hasEndedBy(_selectedDate) ?? false);

  bool get canDismissPlanBanner => !_isBuildingPlan;

  String? get planRebuildLabel {
    if (_isLoading ||
        !_isPlanBannerHidden ||
        isLoggingMode ||
        _isChatPlanActive) {
      return null;
    }
    return _state.generatedProgramId == null
        ? 'Build my plan'
        : 'Rebuild my plan';
  }

  void dismissPlanBanner() {
    if (_isPlanBannerDismissed) return;
    _isPlanBannerDismissed = true;
    _planBuildError = null;
    notifyListeners();
    unawaited(_planBannerService.markDismissed());
  }

  Future<void> _loadPlanBannerDismissed() async {
    final dismissed = await _planBannerService.isDismissed();
    if (_isPlanBannerDismissed || !dismissed) return;
    _isPlanBannerDismissed = true;
    notifyListeners();
  }

  bool get _isChatPlanActive => _isFromChatPlan(_state.activeProgram?.id);

  bool get isLoggingMode => WorkoutPlanBuildService.isLoggingMode(_answers);

  WorkoutPlanBuilderItem? get planBuilder {
    if ((_isLoading && !_isBuildingPlan) || isLoggingMode) return null;
    final active = _state.activeProgram;
    final generatedId = _state.generatedProgramId;
    final isGeneratedActive = active != null && active.id == generatedId;
    final isVisible = switch (_selectedTab) {
      WorkoutTab.overview =>
        _isBuildingPlan ||
            _hasActiveEnded ||
            (!needsProgram &&
                (active == null || !_activeMatchesDiscipline) &&
                dayStatus != WorkoutDayStatus.past),
      WorkoutTab.programs =>
        _isBuildingPlan ||
            _hasActiveEnded ||
            _planBuildError != null ||
            (!isGeneratedActive && !_isChatPlanActive) ||
            !_activeMatchesDiscipline,
      _ => false,
    };
    if (!isVisible || _isPlanBannerHidden) return null;
    if (_isBuildingPlan) {
      return WorkoutPlanBuilderItem(
        title: 'WAVE is building your $_planLengthLabel plan',
        message:
            'Reading your onboarding answers and picking exercises from your '
            'library.',
        actionLabel: 'Building…',
        progress: _buildProgress,
      );
    }
    if (active != null && _hasActiveEnded) {
      return WorkoutPlanBuilderItem(
        title: '${active.name} is complete',
        message:
            'You finished every scheduled day of this plan. WAVE builds your '
            'next $_planLengthLabel block from your onboarding answers and '
            'recent training. Logged workouts stay in your history.',
        actionLabel: 'Build my next plan',
        errorMessage: _planBuildError,
      );
    }
    final generated = generatedId == null ? null : _programById(generatedId);
    final generatedCal = CalisthenicsLibrary.programOfCourse(generated?.course);
    if (isGeneratedActive && generatedCal != null) {
      return WorkoutPlanBuilderItem(
        title: 'Calisthenics · ${generatedCal.name}',
        message:
            'In your test week, log your level-up test in Exercises. WAVE '
            'follows the pathway: pass 80% of the next level test to move '
            'up, otherwise repeat the last 4 weeks. Logged workouts stay in '
            'your history.',
        actionLabel: 'Rebuild my plan',
        errorMessage: _planBuildError,
      );
    }
    final courseCopy = _courseBuilderCopy(
      isGeneratedActive: isGeneratedActive,
      hasGenerated: generatedId != null,
    );
    if (courseCopy != null) return courseCopy;
    return WorkoutPlanBuilderItem(
      title: isGeneratedActive
          ? 'Your WAVE $_planLengthLabel plan'
          : 'Get your personal $_planLengthLabel plan',
      message: isGeneratedActive
          ? 'Changed your schedule, equipment or goal? Rebuild the plan from '
                'your latest onboarding answers. Logged workouts stay in your '
                'history.'
          : active != null
          ? 'WAVE builds a standard $_planLengthLabel program from your '
                'onboarding answers. It replaces ${active.name} and reschedules your '
                'upcoming sessions.'
          : 'WAVE builds a standard $_planLengthLabel program from your '
                'onboarding answers: your training days, session length, equipment and '
                'goal.',
      actionLabel: generatedId == null ? 'Build my plan' : 'Rebuild my plan',
      errorMessage: _planBuildError,
    );
  }

  WorkoutPlanBuilderItem? _courseBuilderCopy({
    required bool isGeneratedActive,
    required bool hasGenerated,
  }) {
    final actionLabel = hasGenerated ? 'Rebuild my plan' : 'Build my plan';
    return switch (_discipline) {
      WorkoutDiscipline.yoga => WorkoutPlanBuilderItem(
        title: isGeneratedActive && _isYogaCourseActive
            ? 'Your NYASP Hatha course'
            : 'Start your NYASP Hatha course',
        message: isGeneratedActive && _isYogaCourseActive
            ? 'Changed your practice days, class length or limitations? '
                  'Rebuild from your latest answers. Logged classes stay in '
                  'your history.'
            : 'WAVE builds the 4-week beginner Hatha course from your '
                  'answers: practice days, class length, experience and any '
                  'limitations, with safe alternatives for each.',
        actionLabel: actionLabel,
        errorMessage: _planBuildError,
      ),
      WorkoutDiscipline.calisthenics when _courseProgram == null =>
        WorkoutPlanBuilderItem(
          title: 'Find your calisthenics level',
          message:
              'WAVE places you from Ultra Beginner to Advanced with a short '
              'level test, then builds that program\'s weeks, warm-ups, skill '
              'slots and deloads.',
          actionLabel: actionLabel,
          errorMessage: _planBuildError,
        ),
      _ => null,
    };
  }

  static const Duration _buildTick = Duration(milliseconds: 500);
  static const Duration _buildTimeout = Duration(minutes: 3);
  static const Duration _aiPlanExpected = Duration(seconds: 25);
  static const double _buildEaseRate = 1.6;
  static const double _buildEaseCap = 0.95;
  static const double _libraryRateFloor = 0.05;
  static const int _overtimeFactor = 2;
  static const int _almostDoneSeconds = 3;
  static const String _buildFailure =
      'WAVE could not build your plan. Check your connection and try again.';

  Future<void> buildPlan({bool showResult = true}) async {
    final built = await _runPlanBuild(() async {
      await _ensureLibrary();
      await _buildService.build(
        answers: _answers.isEmpty ? null : _answers,
        onStep: _enterBuildStep,
      );
    });
    if (!showResult && isLoggingMode) _planBuildError = null;
    if (built && showResult && !_disposed) {
      _setDate(_today);
      selectTab(WorkoutTab.overview);
    }
  }

  Future<void> _realignPlan() async {
    if (_realignTried) return;
    _realignTried = true;
    final needed = await _buildService.needsRealign().catchError((_) => false);
    if (!needed || _disposed) return;
    await _runPlanBuild(() async {
      await _ensureLibrary();
      await _buildService.build(
        answers: _answers.isEmpty ? null : _answers,
        onStep: _enterBuildStep,
        replaceUpcoming: true,
      );
    });
  }

  Future<void> _renewPlan() async {
    await _runPlanBuild(() async {
      await _ensureLibrary();
      _enterBuildStep(WorkoutPlanBuildStep.generating);
      await _buildService.renewIfEnded();
    });
  }

  Future<void> _ensureLibrary() {
    _seeded = _catalogService.ensureSeeded(onProgress: _onLibraryProgress);
    return _seeded;
  }

  Future<bool> _runPlanBuild(Future<void> Function() action) async {
    if (_isBuildingPlan) return false;
    _isBuildingPlan = true;
    _planBuildError = null;
    _libraryFraction = 0;
    _enterBuildStep(WorkoutPlanBuildStep.library);
    _buildTicker?.cancel();
    _buildTicker = Timer.periodic(_buildTick, (_) => _notifyBuild());
    try {
      await action().timeout(_buildTimeout);
      return true;
    } on WorkoutException catch (error) {
      _planBuildError = error.message;
    } catch (error, stackTrace) {
      debugPrint('buildPlan failed: $error\n$stackTrace');
      _planBuildError = _buildFailure;
    } finally {
      _buildTicker?.cancel();
      _buildTicker = null;
      _isBuildingPlan = false;
      _notifyBuild();
    }
    return false;
  }

  void _notifyBuild() {
    if (!_disposed) notifyListeners();
  }

  void _enterBuildStep(WorkoutPlanBuildStep step) {
    _buildStep = step;
    _stepStartedAt = DateTime.now();
    _notifyBuild();
  }

  void _onLibraryProgress(double fraction) {
    if (fraction <= _libraryFraction) return;
    _libraryFraction = fraction;
    _notifyBuild();
  }

  Duration _expectedOf(WorkoutPlanBuildStep step) =>
      step == WorkoutPlanBuildStep.generating &&
          WorkoutDiscipline.fromAnswers(_answers) == WorkoutDiscipline.gym
      ? _aiPlanExpected
      : step.expected;

  WorkoutPlanBuildProgressItem get _buildProgress {
    final step = _buildStep;
    final inStep = DateTime.now().difference(_stepStartedAt);
    final expected = _expectedOf(step);
    final ratio = inStep.inMilliseconds / expected.inMilliseconds;
    final isLibrary = step == WorkoutPlanBuildStep.library;
    final stepFraction = isLibrary
        ? _libraryFraction
        : math.min(_buildEaseCap, 1 - math.exp(-_buildEaseRate * ratio));
    final fraction = step.start + (step.end - step.start) * stepFraction;
    final Duration stepLeft;
    if (isLibrary && _libraryFraction > _libraryRateFloor) {
      stepLeft = inStep * ((1 - _libraryFraction) / _libraryFraction);
    } else {
      stepLeft = inStep < expected ? expected - inStep : Duration.zero;
    }
    var left = stepLeft;
    for (final later in WorkoutPlanBuildStep.values.skip(step.index + 1)) {
      left += _expectedOf(later);
    }
    final isOvertime = !isLibrary && ratio > _overtimeFactor;
    return WorkoutPlanBuildProgressItem(
      fraction: fraction,
      stepLabel: step.label,
      stepCountLabel: 'Step ${step.number} of ${WorkoutPlanBuildStep.count}',
      percentLabel: '${(fraction * 100).round()}%',
      timeLabel: isOvertime
          ? 'Taking a little longer than usual. Hang tight.'
          : _timeLeftLabel(left),
    );
  }

  String _timeLeftLabel(Duration left) {
    final seconds = left.inSeconds;
    if (seconds <= _almostDoneSeconds) return 'Almost done';
    if (seconds < Duration.secondsPerMinute) return 'About ${seconds}s left';
    final minutes = (seconds / Duration.secondsPerMinute).ceil();
    return 'About $minutes min left';
  }

  bool get _wantsLongPlan => WorkoutPlanBuildService.wantsLongPlan(_answers);

  String get _planLengthLabel => _wantsLongPlan ? '90-day' : '30-day';

  Future<void> _refreshShiftOffer() async {
    final request = ++_shiftRequest;
    try {
      final offer = await _shiftService.offerFor(
        date: _selectedDate,
        activeProgram: _state.activeProgram,
        sessions: _sessions,
        todayPlan: _plan,
        includePostpone: false,
      );
      if (request != _shiftRequest) return;
      _shiftOffer = offer;
      notifyListeners();
    } on WorkoutException catch (_) {
      return;
    }
  }

  WorkoutShiftOffer? get shiftOffer {
    final offer = _shiftOffer;
    if (_selectedTab != WorkoutTab.overview || offer == null) return null;
    return offer;
  }

  bool get isShifting => _isShifting;

  Future<void> applyShift() async {
    final offer = _shiftOffer;
    final active = _state.activeProgram;
    if (offer == null || active == null || _isShifting) return;
    _isShifting = true;
    notifyListeners();
    try {
      await _shiftService.apply(offer, active);
      _shiftOffer = null;
    } on WorkoutException catch (error) {
      _onError(error);
    }
    _isShifting = false;
    notifyListeners();
    unawaited(_refreshShiftOffer());
  }

  bool get _isRestDay =>
      _state.activeProgram != null &&
      !_hasActiveEnded &&
      _activeMatchesDiscipline &&
      _plan == null &&
      _catchUps.isEmpty &&
      dayStatus != WorkoutDayStatus.past;

  String get _restDayMessage => switch (_discipline) {
    WorkoutDiscipline.calisthenics => calLevel.restGuidance,
    WorkoutDiscipline.yoga =>
      'No class scheduled. Gentle walking and easy breathing are enough; '
          'your next class follows your practice days.',
    WorkoutDiscipline.gym =>
      'No workout scheduled. Recover well: walk, stretch and sleep so your '
          'next session counts.',
  };

  bool get _hasNoProgram =>
      _state.hasStoppedProgram && !_isBuildingPlan && !_isStartingProgram;

  bool get needsProgram =>
      !_isLoading &&
      isOverviewTab &&
      _hasNoProgram &&
      dayStatus == WorkoutDayStatus.today &&
      _dayWorkouts.isEmpty;

  WorkoutEmptyState get emptyState => switch (_selectedTab) {
    WorkoutTab.overview when needsProgram => const WorkoutEmptyState(
      icon: AppIcons.running,
      title: 'No program running',
      message:
          'Go to Programs and start one. Today\'s workout will show up here.',
      actionLabel: 'GO TO PROGRAMS',
    ),
    WorkoutTab.overview when _isRestDay => WorkoutEmptyState(
      icon: AppIcons.sleep,
      title: 'Rest day',
      message: _restDayMessage,
    ),
    WorkoutTab.overview =>
      dayStatus == WorkoutDayStatus.future
          ? WorkoutEmptyState(
              icon: AppIcons.calendar,
              title: 'Nothing logged for this day',
              message:
                  'This is a future date. Come back on '
                  '${AppDateUtils.weekdayName(_selectedDate)} to log your '
                  'workout, or start a program to schedule one.',
            )
          : WorkoutEmptyState(
              icon: AppIcons.running,
              title: 'No ${_discipline.sessionNoun} logged yet',
              message: _discipline == WorkoutDiscipline.yoga
                  ? 'Start your first class to track practice minutes, your '
                        'self-check and your progress through the course.'
                  : 'Start your first session to unlock training stats, '
                        'muscle tracking, and progress insights.',
            ),
    WorkoutTab.history => WorkoutEmptyState(
      icon: AppIcons.reminder,
      title: 'No ${selectedDiscipline.label.toLowerCase()} history',
      message:
          'Complete your first ${selectedDiscipline.sessionNoun} and it\'ll '
          'appear here with your stats.',
    ),
    WorkoutTab.programs => const WorkoutEmptyState(
      icon: AppIcons.reminder,
      title: 'No programs available',
      message:
          'Your program library is still syncing. Pull back in a moment to '
          'pick a weekly training plan.',
    ),
    WorkoutTab.exercises => const WorkoutEmptyState(
      icon: AppIcons.workouts,
      title: 'No exercises tracked',
      message:
          'Log a workout and every exercise you perform will show up here '
          'with your best sets.',
    ),
  };

  bool get showOverview =>
      _selectedTab == WorkoutTab.overview && overview != null;

  bool get showOverviewInsights => _selectedSession?.isCompleted ?? false;

  bool get isHistoryLoading =>
      _selectedTab == WorkoutTab.history && !_historyLoaded && !_isLoading;

  bool get showHistory => _selectedTab == WorkoutTab.history && history != null;

  bool get showEmptyState =>
      !_isLoading &&
      !isHistoryLoading &&
      _errorMessage == null &&
      (isPlanDiscipline || !isOverviewTab) &&
      agenda == null &&
      (planBuilder == null || !isOverviewTab) &&
      !showOverview &&
      !showHistory &&
      !showPrograms &&
      !showExercises &&
      !showSuggestion;

  DateTime? get _planStart => _state.activeProgram?.startDate;

  bool get _hasEarlierHistory {
    final start = _planStart;
    if (start == null) return false;
    return _historySessions.any(
          (session) => session.scheduledDate.isBefore(start),
        ) ||
        _historyPlans.any((plan) => plan.date.isBefore(start));
  }

  DateTime? get _historyCutoff =>
      _showsFullHistory || !_hasEarlierHistory ? null : _planStart;

  String? get historyResetLabel {
    final start = _planStart;
    if (_selectedTab != WorkoutTab.history ||
        start == null ||
        !_hasEarlierHistory) {
      return null;
    }
    final name = _activeProgramName ?? 'current plan';
    return _showsFullHistory
        ? 'Showing everything, including sessions from before $name started '
              'on ${AppDateUtils.dayMonth(start)}.'
        : 'Your session list starts on ${AppDateUtils.dayMonth(start)}, when '
              '$name began. Earlier sessions are saved, not deleted.';
  }

  List<WorkoutSessionEntity> get _historySessions =>
      _showsFullHistory ? [..._sessions, ..._olderSessions] : _sessions;

  bool get _hasUnloadedSessions =>
      _sessions.length >= WorkoutSessionService.recentLimit;

  String? get historyToggleLabel {
    if (_selectedTab != WorkoutTab.history || !_historyLoaded) return null;
    if (_showsFullHistory) return 'Show recent history';
    final hasMore =
        _hasEarlierHistory ||
        _hasUnloadedSessions ||
        (history?.hasOlderWeeks ?? false);
    return hasMore ? 'Show full history' : null;
  }

  void toggleFullHistory() {
    _showsFullHistory = !_showsFullHistory;
    notifyListeners();
    if (_showsFullHistory) unawaited(_loadFullHistory());
  }

  Future<void> _loadFullHistory() async {
    if (_hasUnloadedSessions) {
      final oldest = _sessions
          .map((session) => session.startedAt)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      try {
        _olderSessions = await _sessionService.loadSessionsBefore(oldest);
      } on WorkoutException catch (error) {
        _onError(error);
        return;
      }
    }
    if (_showsFullHistory && !_disposed) await _loadHistory();
  }

  static bool _isFromChatPlan(String? programId) =>
      programId == CustomPlanBuilder.programId;

  WorkoutDiscipline? _customDisciplineOf(String? programId) {
    final program = programId == null ? null : _programById(programId);
    return program == null || !program.isCustom
        ? null
        : WorkoutDiscipline.ofProgram(program);
  }

  bool _isPlanOfSelected(WorkoutPlanEntity plan) =>
      plan.exercises.isEmpty || _isFromChatPlan(plan.programId)
      ? isPlanDiscipline
      : (_customDisciplineOf(plan.programId) ??
                WorkoutDiscipline.ofPlan(plan)) ==
            selectedDiscipline;

  bool _isSessionOfSelected(WorkoutSessionEntity session) =>
      _isFromChatPlan(session.programId)
      ? isPlanDiscipline
      : (_customDisciplineOf(session.programId) ??
                WorkoutDiscipline.ofEntries(session.exercises)) ==
            selectedDiscipline;

  WorkoutHistoryAnalysis? _historyAnalysisSince(DateTime? cutoff) {
    final from = _historyFrom;
    if (!_historyLoaded || from == null) return null;
    final cutoffWeek = cutoff == null ? null : AppDateUtils.startOfWeek(cutoff);
    return WorkoutHistoryAnalyzer.analyze(
      today: _today,
      from: cutoffWeek == null || from.isAfter(cutoffWeek) ? from : cutoffWeek,
      plans: [
        for (final plan in _historyPlans)
          if ((cutoff == null || !plan.date.isBefore(cutoff)) &&
              _isPlanOfSelected(plan))
            plan,
      ],
      sessions: [
        for (final session in _historySessions)
          if ((cutoff == null || !session.scheduledDate.isBefore(cutoff)) &&
              _isSessionOfSelected(session))
            session,
      ],
      activeProgram: isPlanDiscipline ? _state.activeProgram : null,
    );
  }

  WorkoutHistoryOverviewItem? get history {
    final inputs = [
      _historyLoaded,
      _historyFrom,
      _today,
      _historyPlans,
      _sessions,
      _olderSessions,
      _state.activeProgram,
      _showsFullHistory,
      selectedDiscipline,
    ];
    final cachedInputs = _historyCacheInputs;
    if (cachedInputs != null && _sameInputs(cachedInputs, inputs)) {
      return _historyCache;
    }
    _historyCacheInputs = inputs;
    return _historyCache = _buildHistory();
  }

  static bool _sameInputs(List<Object?> a, List<Object?> b) {
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i]) && a[i] != b[i]) return false;
    }
    return true;
  }

  WorkoutHistoryOverviewItem? _buildHistory() {
    final cutoff = _historyCutoff;
    final analysis = _historyAnalysisSince(null);
    final listed = cutoff == null ? analysis : _historyAnalysisSince(cutoff);
    if (analysis == null || listed == null) return null;
    final weeks = _historyWeeksOf(listed.days);
    final consistency = _consistencyOf(analysis);
    if (weeks.isEmpty && consistency == null) return null;
    final hasOlderWeeks = weeks.length > _recentHistoryWeeks;
    return WorkoutHistoryOverviewItem(
      consistency: consistency,
      weeks: _showsFullHistory
          ? weeks
          : weeks.take(_recentHistoryWeeks).toList(),
      hasOlderWeeks: hasOlderWeeks,
    );
  }

  List<WorkoutHistoryWeekItem> _historyWeeksOf(List<WorkoutHistoryDay> days) {
    final today = _today;
    final weeks = <WorkoutHistoryWeekItem>[];
    DateTime? weekStart;
    var entries = <WorkoutHistoryEntryItem>[];
    var planned = 0;
    var done = 0;
    var workouts = 0;

    void closeWeek() {
      final start = weekStart;
      if (start == null || entries.isEmpty) return;
      weeks.add(
        WorkoutHistoryWeekItem(
          title: _weekTitleOf(start),
          summaryLabel: planned > 0
              ? '$done of $planned done'
              : workouts > 0
              ? '$workouts ${workouts == 1 ? 'workout' : 'workouts'}'
              : null,
          entries: entries,
        ),
      );
    }

    for (final day in days.reversed) {
      if (day.date.isAfter(today)) continue;
      final start = AppDateUtils.startOfWeek(day.date);
      if (weekStart == null || !AppDateUtils.isSameDay(start, weekStart)) {
        closeWeek();
        weekStart = start;
        entries = [];
        planned = 0;
        done = 0;
        workouts = 0;
      }
      final isCompleted = day.outcome == WorkoutDayOutcome.completed;
      if (isCompleted) workouts++;
      if (day.isPlanned && day.outcome != WorkoutDayOutcome.pending) {
        planned++;
        if (isCompleted) done++;
      }
      for (final session in day.sessions) {
        entries.add(WorkoutHistoryEntryItem.session(_historyItemOf(session)));
      }
      final missed = _missedItemOf(day);
      if (missed != null) entries.add(WorkoutHistoryEntryItem.missed(missed));
    }
    closeWeek();
    return weeks;
  }

  String _weekTitleOf(DateTime start) {
    final thisWeek = AppDateUtils.startOfWeek(_today);
    if (AppDateUtils.isSameDay(start, thisWeek)) return 'This week';
    if (AppDateUtils.isSameDay(
      start,
      AppDateUtils.addDays(thisWeek, -DateTime.daysPerWeek),
    )) {
      return 'Last week';
    }
    final end = AppDateUtils.endOfWeek(start);
    final withYear = end.year != _today.year;
    return start.month == end.month
        ? '${start.day} – ${AppDateUtils.dayMonth(end, withYear: withYear)}'
        : '${AppDateUtils.dayMonth(start)} – '
              '${AppDateUtils.dayMonth(end, withYear: withYear)}';
  }

  String _historyDayLabel(DateTime date) {
    final today = _today;
    if (AppDateUtils.isSameDay(date, today)) return 'Today';
    if (AppDateUtils.isSameDay(date, AppDateUtils.addDays(today, -1))) {
      return 'Yesterday';
    }
    return '${AppDateUtils.weekdayName(date)}, ${AppDateUtils.monthDay(date)}';
  }

  WorkoutHistoryItem _historyItemOf(WorkoutSessionEntity session) {
    final isToday = AppDateUtils.isSameDay(session.date, _today);
    final dateLabel = isToday
        ? 'Today · ${AppDateUtils.time(session.startedAt)}'
        : _historyDayLabel(session.date);
    return WorkoutHistoryItem(
      id: session.id,
      name: session.name,
      dateLabel: session.isCatchUp
          ? '$dateLabel · Catch-up for '
                '${AppDateUtils.shortWeekday(session.scheduledDate)}'
          : dateLabel,
      effectLabel: _discipline == WorkoutDiscipline.yoga
          ? session.selfCheckAverage?.toStringAsFixed(1) ?? '—'
          : session.trainingEffect.toStringAsFixed(1),
      effectCaption: _discipline == WorkoutDiscipline.yoga
          ? 'comfort'
          : 'effect',
      metrics: [
        WorkoutMetricItem(
          icon: AppIcons.timer,
          label: _durationLabel(session.trackedSeconds),
        ),
        WorkoutMetricItem(
          icon: AppIcons.streak,
          label: '${NumberFormatter.grouped(session.caloriesKcal)} kcal',
        ),
        WorkoutMetricItem(
          icon: AppIcons.progress,
          label: _discipline.countLabel(session.exerciseCount),
        ),
      ],
      statusLabel: session.isCompleted
          ? 'Completed'
          : isToday && session.isInProgress
          ? 'In Progress'
          : 'Missed',
      isHighlighted: isToday,
    );
  }

  MissedWorkoutItem? _missedItemOf(WorkoutHistoryDay day) {
    final plan = day.plan;
    final insight = day.insight;
    if (day.outcome != WorkoutDayOutcome.missed ||
        plan == null ||
        insight == null) {
      return null;
    }
    final advice = _missedAdviceOf(plan, insight);
    return MissedWorkoutItem(
      date: day.date,
      name: plan.name,
      dateLabel: _historyDayLabel(day.date),
      detailLabel: plan.programLabel.isNotEmpty
          ? plan.programLabel
          : plan.focus,
      metrics: [
        WorkoutMetricItem(
          icon: AppIcons.timer,
          label: '${plan.durationMinutes} min',
        ),
        WorkoutMetricItem(
          icon: AppIcons.progress,
          label: _discipline.countLabel(plan.exercises.length),
        ),
        WorkoutMetricItem(
          icon: AppIcons.program,
          label: '${plan.totalSets} sets',
        ),
      ],
      adviceTitle: advice.title,
      advice: advice.message,
      adviceTone: advice.tone,
      musclesLabel: insight.muscles.join(' · '),
      exercises: [
        for (final entry in plan.exercises)
          MissedExerciseItem(
            name: entry.name,
            targetLabel: entry.isTimed
                ? '${entry.targetSets} × ${entry.targetReps}s'
                : '${entry.targetSets} × ${entry.targetReps}',
          ),
      ],
      goal: plan.goal.isNotEmpty ? plan.goal : plan.focus,
      actionLabel: insight.canSchedule ? 'Do it today' : null,
    );
  }

  ({String title, String message, WorkoutStatTone tone}) _missedAdviceOf(
    WorkoutPlanEntity plan,
    MissedWorkoutInsight insight,
  ) {
    final muscles = insight.muscles;
    final musclesLabel = muscles.join(' & ');
    final keyExercise = insight.keyExercise;
    final coveredOn = insight.coveredOn;
    if (_discipline == WorkoutDiscipline.yoga) {
      return switch (insight.recovery) {
        MissedRecovery.scheduled => (
          title: 'Scheduled for today',
          message:
              '${plan.name} is on today\'s practice. Move at an easy pace and '
              'rest whenever you need; it counts toward yesterday.',
          tone: WorkoutStatTone.accent,
        ),
        MissedRecovery.catchUp => (
          title: 'Practise it today',
          message:
              'Missed yesterday\'s class? Add ${plan.name} to today. Today\'s '
              'own class stays on your plan, so keep both gentle.',
          tone: WorkoutStatTone.accent,
        ),
        _ => (
          title: 'Continue with the course',
          message:
              'Only yesterday\'s class can be made up. Pick up with your next '
              'class at a comfortable pace; the course progresses only when '
              'breathing and movement stay comfortable.',
          tone: WorkoutStatTone.neutral,
        ),
      };
    }
    switch (insight.recovery) {
      case MissedRecovery.scheduled:
        return (
          title: 'Scheduled for today',
          message:
              '${plan.name} is on today\'s plan. Today\'s own '
              '${_discipline.sessionNoun} stays too, so do both and nothing '
              'gets lost.',
          tone: WorkoutStatTone.accent,
        );
      case MissedRecovery.catchUp:
        return (
          title: 'Catch up today',
          message:
              'Add ${plan.name} to today. Today\'s own '
              '${_discipline.sessionNoun} stays on your plan, and both show up '
              'in your history.',
          tone: WorkoutStatTone.accent,
        );
      case MissedRecovery.covered:
        return (
          title: 'Already covered',
          message:
              'You trained ${muscles.first} '
              '${_relativeLabel(coveredOn ?? plan.date)}, so the main work '
              'of this session is done. No need to make it up.',
          tone: WorkoutStatTone.accent,
        );
      case MissedRecovery.prioritize:
        final focus = muscles.isEmpty
            ? 'This session'
            : '$musclesLabel ${muscles.length == 1 ? 'hasn\'t' : 'haven\'t'} '
                  'been trained since';
        final addition = keyExercise == null
            ? 'Only yesterday\'s session can be made up, so add a few extra '
                  'sets to your next session'
            : 'Only yesterday\'s session can be made up, so add 2–3 sets of '
                  '$keyExercise to your next session';
        return (
          title: 'Make it up this week',
          message: '$focus. $addition to keep progressing.',
          tone: WorkoutStatTone.warning,
        );
      case MissedRecovery.letGo:
        return (
          title: 'Let it go',
          message:
              'Too far back to make up. Your program has already moved on. '
              'Focus on hitting this week\'s sessions.',
          tone: WorkoutStatTone.neutral,
        );
    }
  }

  String _relativeLabel(DateTime date) {
    final today = _today;
    if (AppDateUtils.isSameDay(date, today)) return 'today';
    if (AppDateUtils.isSameDay(date, AppDateUtils.addDays(today, -1))) {
      return 'yesterday';
    }
    return 'on ${AppDateUtils.weekdayName(date)}, ${AppDateUtils.monthDay(date)}';
  }

  WorkoutConsistencyItem? _consistencyOf(WorkoutHistoryAnalysis analysis) {
    final days = analysis.consistencyDays;
    final hasActivity = days.any(
      (day) => day.isPlanned || day.outcome == WorkoutDayOutcome.completed,
    );
    if (!hasActivity) return null;
    final consistency = analysis.consistency;
    final adherence = consistency.adherence;
    final today = _today;
    final marks = [for (final day in days) _markOf(day)];
    final links = WorkoutHistoryAnalyzer.streakLinksOf(days);

    return WorkoutConsistencyItem(
      periodLabel: 'Last ${WorkoutHistoryAnalyzer.consistencyWeeks} weeks',
      headline: adherence == null
          ? '${consistency.workouts}'
          : '${(adherence * _percent).round()}%',
      caption: adherence == null
          ? consistency.workouts == 1
                ? 'workout logged'
                : 'workouts logged'
          : '${consistency.completed} of ${consistency.planned} planned '
                'sessions done',
      progress: adherence,
      stats: [
        WorkoutConsistencyStat(
          value: '${consistency.workouts}',
          label: 'Done',
          tone: WorkoutStatTone.accent,
        ),
        WorkoutConsistencyStat(
          value: '${consistency.missed}',
          label: 'Missed',
          tone: consistency.missed > 0
              ? WorkoutStatTone.alert
              : WorkoutStatTone.neutral,
        ),
        WorkoutConsistencyStat(
          value: '${consistency.streak}',
          label: 'Streak',
          tone: WorkoutStatTone.neutral,
          isBurning: consistency.streak > 0,
        ),
      ],
      weekdayLabels: [
        for (final day in days.take(DateTime.daysPerWeek))
          AppDateUtils.shortWeekday(day.date).substring(0, 1),
      ],
      days: [
        for (var i = 0; i < days.length; i++)
          WorkoutDayMarkItem(
            label: '${days[i].date.day}',
            mark: marks[i],
            isToday: AppDateUtils.isSameDay(days[i].date, today),
            link: links[i],
            missed: _missedItemOf(days[i]),
          ),
      ],
      legend: [
        WorkoutDayMark.completed,
        WorkoutDayMark.missed,
        if (marks.contains(WorkoutDayMark.planned)) WorkoutDayMark.planned,
      ],
      insight: _consistencyInsightOf(consistency),
    );
  }

  WorkoutDayMark _markOf(WorkoutHistoryDay day) => switch (day.outcome) {
    WorkoutDayOutcome.completed => WorkoutDayMark.completed,
    WorkoutDayOutcome.missed => WorkoutDayMark.missed,
    WorkoutDayOutcome.rest => WorkoutDayMark.rest,
    WorkoutDayOutcome.pending =>
      day.isPlanned ? WorkoutDayMark.planned : WorkoutDayMark.rest,
  };

  String? _consistencyInsightOf(WorkoutConsistency consistency) {
    final adherence = consistency.adherence;
    final weekday = consistency.mostMissedWeekday;
    if (consistency.missedInRow >= WorkoutHistoryAnalyzer.patternThreshold) {
      return '${consistency.missedInRow} sessions missed in a row. A shorter '
          'version of your next workout keeps the habit alive. Momentum '
          'beats perfection.';
    }
    if (weekday != null) {
      final name = AppDateUtils.weekdayName(
        AppDateUtils.addDays(
          AppDateUtils.startOfWeek(_today),
          weekday - DateTime.monday,
        ),
      );
      return 'You\'ve missed ${consistency.mostMissedCount} ${name}s recently. '
          'If that day is usually busy, plan a lighter session or a rest day '
          'there instead.';
    }
    if (adherence != null &&
        adherence >= _strongAdherence &&
        consistency.planned >= _strongAdherenceMinPlanned) {
      return 'Strong consistency: ${(adherence * _percent).round()}% of '
          'planned sessions done. Keep this rhythm going.';
    }
    if (consistency.missed > 0) {
      return 'Tap a missed session to see what WAVE recommends doing about it.';
    }
    return null;
  }

  Future<void> catchUp(MissedWorkoutItem item) async {
    if (_isShifting ||
        !AppDateUtils.isSameDay(item.date, AppDateUtils.addDays(_today, -1))) {
      return;
    }
    WorkoutPlanEntity? missed;
    for (final plan in _historyPlans) {
      if (AppDateUtils.isSameDay(plan.date, item.date)) missed = plan;
    }
    if (missed == null) return;
    _isShifting = true;
    notifyListeners();
    var scheduled = false;
    try {
      await _planService.scheduleCatchUp(missed, _today);
      _historyPlans = [
        for (final plan in _historyPlans)
          if (identical(plan, missed))
            plan.copyWith(rescheduledTo: _today)
          else
            plan,
      ];
      scheduled = true;
    } on WorkoutException catch (error) {
      _onError(error);
    }
    _isShifting = false;
    notifyListeners();
    if (!scheduled) return;
    _setDate(_today);
    selectTab(WorkoutTab.overview);
    unawaited(_refreshShiftOffer());
  }

  bool get showSuggestion =>
      _selectedTab == WorkoutTab.overview &&
      overview == null &&
      agenda == null &&
      suggestion != null;

  bool get showPrograms =>
      _selectedTab == WorkoutTab.programs && _programs.isNotEmpty;

  bool get showExercises => _selectedTab == WorkoutTab.exercises;

  WorkoutPlanBuilderItem? get leadPlanBuilder =>
      pendingPlanBanner == null ? planBuilder : null;

  WorkoutShiftOffer? get leadShiftOffer =>
      pendingPlanBanner == null && planBuilder == null ? shiftOffer : null;

  String? get todayPlanHeading =>
      isOverviewTab &&
          isPlanDiscipline &&
          agenda == null &&
          (showSuggestion || course != null)
      ? '$titlePrefix plan'
      : null;

  String? get summaryHeading =>
      isOverviewTab && isPlanDiscipline && showOverview && !isReadOnly
      ? 'How it went'
      : null;

  WorkoutOverviewItem? get overview {
    final session = _selectedSession;
    if (session == null) return null;
    final isYoga = _discipline == WorkoutDiscipline.yoga;
    final daySessions = [
      for (final item in _daySessions)
        if (item.isCompleted || item.isInProgress) item,
    ];
    return WorkoutOverviewItem(
      summary: _summaryOf(session),
      summaries: [for (final item in daySessions) _summaryOf(item)],
      summaryIndex: daySessions
          .indexWhere((item) => item.id == session.id)
          .clamp(0, daySessions.isEmpty ? 0 : daySessions.length - 1),
      trainingEffect: isYoga ? null : _trainingEffectOf(session),
      muscles: isYoga ? const [] : _musclesOf(session),
      targets: isYoga ? MuscleTargets.empty : _targetsOf(session),
      heartRate: _heartRateOf(session),
      performance: isYoga
          ? _yogaPerformanceOf(session)
          : _performanceOf(session),
    );
  }

  WorkoutSummaryItem _summaryOf(WorkoutSessionEntity session) {
    return WorkoutSummaryItem(
      name: session.name,
      exercisesLabel: _exercisesLabelOf(session),
      flowPointsLabel:
          '${session.flowPoints > 0 ? '+' : ''}${session.flowPoints} '
          'FLOWW points',
      statusLabel: session.isCompleted
          ? 'Completed'
          : session.isTimerPaused
          ? 'Paused'
          : 'In Progress',
      isCompleted: session.isCompleted,
      imageUrl: ProgramArtwork.ofSession(session),
      sessionId: session.id,
      stats: [
        WorkoutStatItem(
          icon: AppIcons.timer,
          title: 'DURATION',
          value: _durationLabel(session.trackedSeconds),
          unit: 'min',
        ),
        _loadStatOf(session),
        WorkoutStatItem(
          icon: AppIcons.streak,
          title: 'CALORIES',
          value: NumberFormatter.grouped(session.caloriesKcal),
          unit: 'kcal',
        ),
        WorkoutStatItem(
          icon: AppIcons.heartRate,
          title: 'AVG HEART RATE',
          value: session.averageHeartRate == null
              ? '—'
              : '${session.averageHeartRate}',
          unit: session.averageHeartRate == null ? '' : 'bpm',
        ),
      ],
    );
  }

  WorkoutStatItem _loadStatOf(WorkoutSessionEntity session) =>
      switch (_discipline) {
        WorkoutDiscipline.gym => WorkoutStatItem(
          icon: AppIcons.progress,
          title: 'VOLUME',
          value: NumberFormatter.grouped(session.volumeKg.round()),
          unit: 'kg',
        ),
        WorkoutDiscipline.calisthenics => WorkoutStatItem(
          icon: AppIcons.progress,
          title: 'TOTAL REPS',
          value: NumberFormatter.grouped(session.totalReps),
          unit: _holdLabelOf(session),
        ),
        WorkoutDiscipline.yoga => WorkoutStatItem(
          icon: AppIcons.yoga,
          title: 'COMFORT',
          value: session.selfCheckAverage?.toStringAsFixed(1) ?? '—',
          unit: session.selfCheckAverage == null ? '' : '/ 5',
        ),
      };

  int _holdSecondsOf(WorkoutSessionEntity session) {
    var total = 0;
    for (final exercise in session.exercises) {
      if (exercise.isTimed) total += exercise.completedSeconds;
    }
    return total;
  }

  String _holdLabelOf(WorkoutSessionEntity session) {
    final seconds = _holdSecondsOf(session);
    return seconds == 0 ? '' : '+ ${_durationLabel(seconds)} hold';
  }

  PerformanceItem _yogaPerformanceOf(WorkoutSessionEntity session) {
    var sides = 0;
    for (final exercise in session.exercises) {
      sides += exercise.workingSetCount;
    }
    return PerformanceItem(
      stats: [
        PerformanceStatItem(
          label: 'Poses Practised',
          value: '${session.exerciseCount}',
          tone: WorkoutStatTone.accent,
        ),
        PerformanceStatItem(
          label: 'Holds & Rounds',
          value: '$sides',
          tone: WorkoutStatTone.neutral,
        ),
        PerformanceStatItem(
          label: 'Time in Poses',
          value: '${_durationLabel(_holdSecondsOf(session))} min',
          tone: WorkoutStatTone.neutral,
        ),
        PerformanceStatItem(
          label: 'Self-check',
          value: session.selfCheckAverage == null
              ? 'Not saved'
              : '${session.selfCheckAverage!.toStringAsFixed(1)} / 5',
          tone: WorkoutStatTone.neutral,
        ),
      ],
      records: const [],
      previewCount: _recordPreviewCount,
      showAllLabel: '',
      showLessLabel: '',
    );
  }

  String _exercisesLabelOf(WorkoutSessionEntity session) {
    if (session.isInProgress) {
      final done = session.exercises.where((entry) => entry.isComplete).length;
      return '$done / ${session.exercises.length} '
          '${_capitalized(_discipline.itemsNoun)} done';
    }
    final count = session.exerciseCount;
    final noun = count == 1 ? _discipline.itemNoun : _discipline.itemsNoun;
    return '$count ${_capitalized(noun)}';
  }

  static String _capitalized(String text) =>
      text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

  TrainingEffectItem _trainingEffectOf(WorkoutSessionEntity session) {
    const total = WorkoutMetrics.effectSegments;
    final filled =
        (session.trainingEffect / WorkoutMetrics.maxTrainingEffect * total)
            .round()
            .clamp(0, total);
    return TrainingEffectItem(
      score: session.trainingEffect.toStringAsFixed(1),
      rating: WorkoutMetrics.effectRatingOf(session.trainingEffect),
      summary: WorkoutMetrics.effectSummaryOf(
        session.trainingEffect,
        session.muscleActivation,
      ),
      filledSegments: filled,
      totalSegments: total,
      recoveryLabel: 'Recovery Recommended',
      recoveryValue:
          '${WorkoutMetrics.recoveryHoursOf(session.trainingEffect)}h',
    );
  }

  MuscleTargets _targetsOf(WorkoutSessionEntity session) =>
      MuscleTargeting.ofShares({
        for (final muscle in session.muscleActivation)
          muscle.name: muscle.share,
      });

  AnatomyMesh? get muscleMap => _muscleMapService.mesh;

  Future<void> _loadMuscleMap() async {
    try {
      await _muscleMapService.load();
      notifyListeners();
    } catch (_) {}
  }

  List<MuscleFocusEntry> _musclesOf(WorkoutSessionEntity session) => [
    for (final muscle in session.muscleActivation)
      MuscleFocusEntry(
        name: muscle.name,
        shareLabel: '${(muscle.share * 100).round()}%',
        share: muscle.share,
      ),
  ];

  String get summaryInfoMessage => switch (_discipline) {
    WorkoutDiscipline.yoga =>
      '$titlePrefix overview: class length, calories, your self-check comfort '
          'score and heart rate. Comfort is the average of the five 1–5 '
          'statements you rate after class: steady breath, knowing when to '
          'modify, slow transitions, using support and finishing settled.',
    WorkoutDiscipline.calisthenics =>
      '$titlePrefix overview: session length, total reps and time under '
          'hold, calories and heart rate. Bodyweight work is tracked in reps '
          'and seconds rather than kilograms, so progress shows as harder '
          'progressions and more clean reps.',
    WorkoutDiscipline.gym =>
      '$titlePrefix overview: total volume, calories burned, and average '
          'heart rate from your logged session. Volume is the weight you '
          'lifted multiplied by the reps you completed across every set. '
          'Calories use your logged body weight and the intensity of each '
          'movement. Heart rate is read from Apple Health or Health Connect '
          'when connected.',
  };

  String get trainingEffectInfoMessage =>
      'Training Effect (1–5) measures how much this session moved your '
      'fitness. It combines the sets you completed, how long you trained, '
      'and the intensity of the movements you chose. 1–2 = recovery, '
      '3 = maintaining, 4 = improving, 5 = highly impactful.';

  MuscleAnatomyItem? get anatomy {
    final session = _selectedSession;
    if (session == null || session.muscleActivation.isEmpty) return null;
    final activation = session.muscleActivation;
    return MuscleAnatomyItem(
      subtitle: '$titlePrefix activation map',
      targets: _targetsOf(session),
      muscles: [
        for (var i = 0; i < activation.length; i++)
          MuscleFocusEntry(
            name: activation[i].name,
            shareLabel: '${(activation[i].share * 100).round()}%',
            share: activation[i].share,
            highlight: i == 0 ? _highestActivationLabel : null,
          ),
      ],
      recoveryTip:
          'Primary muscles (${activation.first.name}) need '
          '${WorkoutMetrics.recoveryHoursOf(session.trainingEffect)}h to '
          'fully recover. Avoid targeting them again tomorrow.',
    );
  }

  String get _highestActivationLabel => dayStatus == WorkoutDayStatus.today
      ? 'Highest activation today'
      : 'Highest activation';

  HeartRateItem? _heartRateOf(WorkoutSessionEntity session) {
    final average = session.averageHeartRate;
    final peak = session.peakHeartRate;
    if (average == null || peak == null || session.heartRateSamples.isEmpty) {
      return null;
    }
    final totalMinutes = session.durationSeconds ~/ _secondsPerMinute;
    final step = totalMinutes / _heartRateAxisSteps;
    return HeartRateItem(
      stats: [
        HeartRateStatItem(
          value: '$average',
          unit: 'bpm',
          label: 'Average',
          tone: WorkoutStatTone.alert,
        ),
        HeartRateStatItem(
          value: '$peak',
          unit: 'bpm',
          label: 'Peak',
          tone: WorkoutStatTone.accent,
        ),
        HeartRateStatItem(
          value: '${_zoneOf(average, peak)}',
          unit: '/ 5',
          label: 'Zone',
          tone: WorkoutStatTone.ember,
        ),
      ],
      samples: [
        for (final sample in session.heartRateSamples) sample.toDouble(),
      ],
      axisLabels: [
        for (var i = 0; i < _heartRateAxisSteps; i++) '${(step * i).round()}m',
        '${totalMinutes}m',
      ],
    );
  }

  int _zoneOf(int average, int peak) {
    if (peak == 0) return 1;
    final ratio = average / peak;
    if (ratio < 0.6) return 1;
    if (ratio < 0.7) return 2;
    if (ratio < 0.8) return 3;
    if (ratio < 0.9) return 4;
    return 5;
  }

  PerformanceItem _performanceOf(WorkoutSessionEntity session) {
    return PerformanceItem(
      stats: [
        PerformanceStatItem(
          label: 'New PRs',
          value: '${session.personalRecords.length}',
          tone: WorkoutStatTone.accent,
        ),
        PerformanceStatItem(
          label: 'Exercises Completed',
          value: '${session.exerciseCount}',
          tone: WorkoutStatTone.neutral,
        ),
        PerformanceStatItem(
          label: 'Total Sets',
          value: '${session.totalSets}',
          tone: WorkoutStatTone.neutral,
        ),
        PerformanceStatItem(
          label: 'Total Reps',
          value: '${session.totalReps}',
          tone: WorkoutStatTone.neutral,
        ),
      ],
      records: [
        for (final record in _rankedRecords(session.personalRecords))
          PersonalRecordItem(
            label: record.exercise,
            improvement: record.improvement,
          ),
      ],
      previewCount: _recordPreviewCount,
      showAllLabel: 'See all ${session.personalRecords.length} PRs',
      showLessLabel: 'Show top $_recordPreviewCount',
    );
  }

  static const int _recordPreviewCount = 3;
  static final RegExp _recordAmount = RegExp(r'[\d.]+');

  List<PersonalRecordEntry> _rankedRecords(List<PersonalRecordEntry> records) {
    final ranked = [...records];
    ranked.sort((a, b) => _recordRank(b).compareTo(_recordRank(a)));
    return ranked;
  }

  double _recordRank(PersonalRecordEntry record) {
    final text = record.improvement;
    final amount =
        double.tryParse(_recordAmount.firstMatch(text)?.group(0) ?? '') ?? 0;
    if (text.endsWith('kg')) return _weightRecordWeight + amount;
    if (text.contains('rep')) return _repRecordWeight + amount;
    return amount / _secondsPerMinute;
  }

  static const double _weightRecordWeight = 10000;
  static const double _repRecordWeight = 1000;

  String _durationLabel(int seconds) {
    final minutes = seconds ~/ _secondsPerMinute;
    final remainder = seconds % _secondsPerMinute;
    return '$minutes:${remainder.toString().padLeft(2, '0')}';
  }

  bool get isReadOnly => dayStatus == WorkoutDayStatus.past;

  bool get showReadOnlyBanner =>
      isReadOnly && _selectedTab == WorkoutTab.overview && overview != null;

  String get readOnlyLabel {
    final isYesterday = AppDateUtils.isSameDay(
      _selectedDate,
      AppDateUtils.addDays(_today, -1),
    );
    final distance = AppDateUtils.daysBetween(_today, _selectedDate).abs();
    final reference = isYesterday
        ? 'Yesterday'
        : distance <= _weekdayReferenceDays
        ? AppDateUtils.weekdayName(_selectedDate)
        : AppDateUtils.dayMonth(_selectedDate);
    return '$reference\'s session: historical data (read-only)';
  }

  String get suggestionTitle => _nextPending?.isCatchUp ?? false
      ? 'Catch-up For Today'
      : dayStatus == WorkoutDayStatus.today
      ? 'Scheduled For Today'
      : 'Scheduled For ${AppDateUtils.weekdayName(_selectedDate)}';

  WorkoutSuggestionItem? get suggestion {
    if (dayStatus == WorkoutDayStatus.past) return null;
    final next = _nextPending;
    final plan = next?.plan;
    if (next == null || plan == null) return null;
    final active = _state.activeProgram;
    final kind = WorkoutDiscipline.ofPlan(plan);
    return WorkoutSuggestionItem(
      eyebrow: suggestionTitle.toUpperCase(),
      title: plan.name,
      metaChips: [
        WorkoutMetaChipItem(
          label: '${plan.durationMinutes} min',
          icon: AppIcons.timer,
        ),
        WorkoutMetaChipItem(
          label: kind.countLabel(plan.exercises.length),
          icon: kind.icon,
        ),
        if (plan.focus.isNotEmpty)
          WorkoutMetaChipItem(label: plan.focus, icon: AppIcons.target),
      ],
      contextLabel: next.isCatchUp
          ? 'Missed on ${AppDateUtils.weekdayName(plan.date)}, '
                '${AppDateUtils.dayMonth(plan.date)}'
          : kind != WorkoutDiscipline.gym && plan.programLabel.isNotEmpty
          ? plan.programLabel
          : active == null
          ? null
          : _programProgressLabel(active, plan.date),
      imageUrl: _suggestionImageOf(plan),
      actionLabel: dayStatus == WorkoutDayStatus.future
          ? 'PREVIEW ${kind.sessionNoun.toUpperCase()}'
          : null,
    );
  }

  String? _suggestionImageOf(WorkoutPlanEntity plan) {
    final image = ProgramArtwork.ofPlan(plan);
    if (image != null) return image;
    final active = _state.activeProgram;
    final program = active == null ? null : _programById(active.id);
    return program == null ? null : ProgramArtwork.of(program);
  }

  ActiveProgramItem? get activeProgram {
    final program = _state.activeProgram;
    if (program == null) return null;
    final entity = _programById(program.id);
    final imageUrl = entity == null ? null : ProgramArtwork.of(entity);
    final levelName =
        CalisthenicsLibrary.programOfCourse(entity?.course)?.level.standing ??
        program.level;
    if (program.hasFixedLength) {
      final day = program.dayNumberAt(_today);
      final progress = day / program.totalDays;
      return ActiveProgramItem(
        name: _activeProgramName ?? program.name,
        scheduleLabel:
            'Day $day of ${program.totalDays} · '
            '${program.daysPerWeek} days/week',
        statusLabel: 'ACTIVE',
        levelLabel: '$levelName · ${program.totalDays - day} days remaining',
        progressLabel: '${(progress * 100).round()}% complete',
        progress: progress,
        isWave: program.id == _state.generatedProgramId,
        imageUrl: imageUrl,
      );
    }
    if (program.totalWeeks == 0) return null;
    final week = program.weekAt(_today);
    final remaining = program.totalWeeks - week + 1;
    final progress = week / program.totalWeeks;
    return ActiveProgramItem(
      name: _activeProgramName ?? program.name,
      scheduleLabel:
          'Week $week of ${program.totalWeeks} · '
          '${program.daysPerWeek} days/week',
      statusLabel: 'ACTIVE',
      levelLabel: '$levelName · $remaining weeks remaining',
      progressLabel: '${(progress * 100).round()}% complete',
      progress: progress,
      imageUrl: imageUrl,
    );
  }

  String? get activeProgramId => _state.activeProgram?.id;

  bool get _hasCustomPrograms => _programs.any((program) => program.isCustom);

  List<WorkoutDiscipline> get disciplines => WorkoutDiscipline.values;

  bool get isPlanDiscipline =>
      selectedDiscipline == _discipline || (isOverviewTab && _hasNoProgram);

  WorkoutDiscipline get planDiscipline => _discipline;

  void selectDiscipline(WorkoutDiscipline discipline) {
    if (discipline == selectedDiscipline) return;
    _tabReverse = discipline.index < selectedDiscipline.index;
    _selectedDiscipline = discipline;
    _showsFullHistory = false;
    _goalFilter = _allFilter;
    _levelFilter = null;
    _isBrowsingPrograms = true;
    notifyListeners();
  }

  CalProgram? get _userCalProgram {
    final course = _courseProgram;
    if (course != null) return course;
    final results = CalisthenicsPlacement.resultsOf(_answers);
    if (_discipline != WorkoutDiscipline.calisthenics && results.isEmpty) {
      return null;
    }
    return CalisthenicsPlacement.programOfProfile(calProfile);
  }

  String? _calStartWarningOf(WorkoutProgramEntity program) {
    final target = CalisthenicsLibrary.programOfCourse(program.course);
    if (target == null) return null;
    final placed = CalisthenicsPlacement.levelOfProfile(calProfile);
    if (CalisthenicsPlacement.allowedStarts(placed).contains(target.level)) {
      return null;
    }
    return target.level.order > placed.order
        ? 'Your level test places you at ${placed.standing} '
              '(${CalisthenicsLibrary.startProgramOf(placed).name}). Pass the '
              '${CalisthenicsCopy.levelName(target.level)} level test first: '
              'take the level-up test in Exercises.'
        : 'You can start at most one level below where your level test '
              'places you (${placed.standing}, '
              '${CalisthenicsLibrary.startProgramOf(placed).name}).';
  }

  ProgramLevel? get _userProgramLevel {
    final key = switch (selectedDiscipline) {
      WorkoutDiscipline.gym => _gymExperienceKey,
      WorkoutDiscipline.yoga => _yogaExperienceKey,
      WorkoutDiscipline.calisthenics => null,
    };
    final answer = key == null ? null : _answers[key];
    if (answer is! String) return null;
    final label = answer.trim().toLowerCase();
    for (final level in ProgramLevel.values) {
      if (level.label.toLowerCase() == label) return level;
    }
    return null;
  }

  List<WorkoutHeroRailItem> programRails({required bool isUnlocked}) =>
      WorkoutHeroPresenter.railsOf(
        discipline: selectedDiscipline,
        programs: _programs,
        challenges: _challenges,
        doneChallengeIds: _challengesDoneThisWeek,
        activeProgramId: _state.activeProgram?.id,
        calLevel: _userCalProgram?.level,
        gymLevel: _userProgramLevel,
        isUnlocked: isUnlocked,
      );

  ProgramPromptItem? programPrompt({required bool isUnlocked}) => needsProgram
      ? WorkoutHeroPresenter.promptOf(
          programRails(isUnlocked: isUnlocked),
          waveTarget: isLoggingMode
              ? null
              : selectedDiscipline == _discipline
              ? WorkoutHeroTarget.waveBuild
              : WorkoutHeroTarget.waveChat,
          errorMessage: _planBuildError,
        )
      : null;

  bool get _activeMatchesSelected {
    final program = _activeProgramEntity;
    if (program == null) return false;
    if (program.id == _state.generatedProgramId) return isPlanDiscipline;
    return selectedDiscipline.matches(program);
  }

  ActiveProgramItem? get activeProgramForSelected =>
      _activeMatchesSelected ? activeProgram : null;

  DisciplineTodayItem? disciplineToday({required bool isUnlocked}) {
    if (!isOverviewTab || isPlanDiscipline) return null;
    final label = selectedDiscipline.label;
    final planLabel = _discipline.label;
    final active = _activeSession;
    return DisciplineTodayItem(
      title: '$label today',
      message:
          'Your plan today is $planLabel. Anything you add from $label sits '
          'on top of it, and WAVE counts it toward your Flow Score.',
      planActionLabel: 'Go to $planLabel',
      sessions: [
        for (final session in _daySessions)
          if (_isSessionOfSelected(session) &&
              (session.isCompleted || session.isInProgress))
            DisciplineSessionItem(
              id: session.id,
              title: session.name,
              metaLabel: session.isInProgress
                  ? 'In progress'
                  : '${selectedDiscipline.countLabel(session.exerciseCount)} · '
                        '${(session.durationSeconds / Duration.secondsPerMinute).round()} min',
              isActive: session.id == active?.id,
            ),
      ],
      rails: [
        for (final rail in programRails(isUnlocked: isUnlocked))
          if (rail.id != WorkoutHeroPresenter.levelRailId &&
              rail.id != WorkoutHeroPresenter.goalRailId)
            rail,
      ],
    );
  }

  void selectPlanDiscipline() => selectDiscipline(_discipline);

  ProgramCollectionItem? get programCollection {
    if (!_hasCustomPrograms) return null;
    final count = _programs.where((program) => program.isCustom).length;
    return ProgramCollectionItem(
      title: 'My programs',
      subtitle:
          '$count ${count == 1 ? 'program' : 'programs'} you built, ready to '
          'run or tweak.',
    );
  }

  bool get showProgramExplore => _isBrowsingPrograms;

  String get programListTitle {
    if (_isBrowsingPrograms) return 'All programs';
    if (_goalFilter == _mineFilter) return 'My programs';
    if (_goalFilter != _allFilter) return ProgramGoal.fromId(_goalFilter).label;
    final level = _levelFilter;
    for (final item in ProgramLevel.values) {
      if (item.name == level) return '${item.label} programs';
    }
    return 'All programs';
  }

  void exploreGoal(String goalId) {
    _goalFilter = goalId;
    _levelFilter = null;
    _isBrowsingPrograms = false;
    notifyListeners();
  }

  void exploreLevel(String levelId) {
    _goalFilter = _allFilter;
    _levelFilter = levelId == ProgramLevel.allLevels.name ? null : levelId;
    _isBrowsingPrograms = false;
    notifyListeners();
  }

  void backToExplore() {
    _goalFilter = _allFilter;
    _levelFilter = null;
    _isBrowsingPrograms = true;
    notifyListeners();
  }

  void showMyPrograms() {
    _goalFilter = _mineFilter;
    _levelFilter = null;
    _isBrowsingPrograms = false;
    notifyListeners();
  }

  void showCustomPrograms() {
    selectDiscipline(WorkoutDiscipline.gym);
    showMyPrograms();
  }

  bool _matchesFilters(WorkoutProgramEntity program) {
    final goalMatches = switch (_goalFilter) {
      _allFilter => true,
      _mineFilter => program.isCustom,
      _ => program.goal.id == _goalFilter,
    };
    if (!program.isStandard) return false;
    final level = ProgramLevel.fromLabel(program.level);
    final levelMatches =
        _levelFilter == null ||
        level == ProgramLevel.allLevels ||
        level.name == _levelFilter;
    return goalMatches && levelMatches;
  }

  String get programsCountLabel {
    final count = programs.length;
    return '$count ${count == 1 ? 'program' : 'programs'}';
  }

  String get programsEmptyMessage => switch (selectedDiscipline) {
    WorkoutDiscipline.yoga =>
      'Your yoga programs are still syncing. Pull back in a moment to see '
          'the NYASP Hatha course.',
    WorkoutDiscipline.calisthenics =>
      'No calisthenics levels match this filter. Try another level.',
    WorkoutDiscipline.gym =>
      'No programs match these filters. Try another goal or level, or build '
          'your own.',
  };

  ProgramStartSetup? programStartSetupFor(String id) {
    final program = _programById(id);
    if (program == null) return null;
    return ProgramStartSetup(
      programId: program.id,
      name: program.name,
      dayWeekdays: [for (final day in program.days) day.weekday],
      weeks: program.weeks,
      lengthDays: program.lengthDays,
    );
  }

  List<int> _weekdaysOf(WorkoutProgramEntity program) {
    final active = _state.activeProgram;
    if (active != null &&
        active.id == program.id &&
        active.weekdays.length == program.days.length) {
      return active.weekdays;
    }
    return [for (final day in program.days) day.weekday];
  }

  ProgramSessionExerciseItem _sessionExerciseOf(ProgramExerciseEntry entry) {
    final catalog =
        _exerciseCatalog[entry.exerciseId] ??
        WorkoutCatalogData.entryOf(entry.exerciseId);
    final sets = entry.sets ?? catalog?.defaultSets ?? _fallbackSets;
    final reps = entry.reps ?? catalog?.defaultReps ?? _fallbackReps;
    final isTimed =
        entry.isTimed || catalog?.trackingMode == TrackingMode.duration;
    return ProgramSessionExerciseItem(
      id: entry.exerciseId,
      name: entry.name ?? catalog?.name ?? entry.exerciseId,
      targetLabel: '$sets × $reps${isTimed ? 's' : ''}',
      imageUrl: WorkoutCatalogData.imageOf(entry.exerciseId, catalog?.imageUrl),
    );
  }

  ProgramDetailItem? programDetailFor(String id) {
    final program = _programById(id);
    if (program == null) return null;
    final active = _state.activeProgram;
    final isActive = active?.id == program.id;
    final calWarning = _calStartWarningOf(program);
    final canStart = !program.isChallenge && calWarning == null;
    final isOwnType = _discipline.matches(program);
    final canAddToday =
        program.isChallenge &&
        !isActive &&
        program.days.isNotEmpty &&
        !_hasSessionInProgress;
    final weekdays = _weekdaysOf(program);
    final order = [for (var i = 0; i < program.days.length; i++) i]
      ..sort((a, b) => weekdays[a].compareTo(weekdays[b]));
    final anchor = AppDateUtils.startOfWeek(_today);
    final calProgram = CalisthenicsLibrary.programOfCourse(program.course);
    final hasSteps = program.isChallenge && program.days.length > 1;
    return ProgramDetailItem(
      id: program.id,
      name: program.name,
      canRetest: calWarning != null,
      eyebrow: calProgram == null
          ? null
          : '${WorkoutDiscipline.calisthenics.label} · '
                    '${CalisthenicsCopy.levelName(calProgram.level)}'
                .toUpperCase(),
      description: program.description,
      logo: ProgramArtwork.of(program),
      isActive: isActive,
      isCustom: program.isCustom,
      isPremium: _isPremium(program),
      isWave: program.isGenerated,
      isCourse: canStart && YogaPlanMapper.isCourse(program.course),
      canStart: canStart,
      canCustomize: program.isStandard && (isActive || program.course == null),
      canAddToday: canAddToday,
      scheduleLabel: hasSteps
          ? 'Steps'
          : isActive
          ? 'Weekly schedule'
          : 'Sessions',
      addTodayNote: isActive
          ? null
          : program.isChallenge && !canAddToday
          ? 'Finish the session you have in progress to add another one '
                'today.'
          : hasSteps
          ? 'Start at the step you can do with clean form and tap Today on it '
                'to do it today. Move up a step once it feels easy. Each one '
                'earns Flow Score and keeps your streak going.'
          : program.isChallenge
          ? 'Tap Today to do the session today. Finishing it earns Flow Score, '
                'keeps your streak going and counts toward your challenge '
                'badges.'
          : program.isSkill
          ? 'Tap a stage to see its exercises. Move to the next stage once '
                'every set feels controlled.'
          : !canStart
          ? 'Tap a session to see its exercises.'
          : isOwnType
          ? 'Tap a session to see its exercises. Start the program to make it '
                'your plan.'
          : 'This sits outside your ${_discipline.label} plan. Tap a session '
                'to see its exercises, or start the program to make it your '
                'plan instead.',
      schedule: [
        for (final index in order)
          ProgramScheduleItem(
            dayIndex: index,
            weekdayLabel: hasSteps
                ? 'STEP ${index + 1}'
                : AppDateUtils.shortWeekday(
                    AppDateUtils.addDays(
                      anchor,
                      weekdays[index] - DateTime.monday,
                    ),
                  ).toUpperCase(),
            name: program.days[index].name,
            detail:
                '${calProgram == null ? '${program.days[index].focus} · ' : ''}'
                '${program.days[index].exerciseCountLabel} · '
                '${program.days[index].durationMinutes} min',
            exercises: [
              for (final entry in program.days[index].exercises)
                _sessionExerciseOf(entry),
            ],
          ),
      ],
      stats: [
        if (program.isChallenge)
          WorkoutStatItem(
            icon: AppIcons.timer,
            title: 'Time',
            value: '${program.averageMinutes}',
            unit: 'min',
          )
        else
          WorkoutStatItem(
            icon: AppIcons.timer,
            title: 'Duration',
            value: program.hasFixedLength
                ? '${program.lengthDays}'
                : '${program.weeks}',
            unit: program.hasFixedLength ? 'days' : 'weeks',
          ),
        if (program.isStandard)
          WorkoutStatItem(
            icon: AppIcons.target,
            title: 'Weekly',
            value: '${program.sessionsPerWeek}',
            unit: program.sessionsPerWeek == 1 ? 'session' : 'sessions',
          )
        else
          WorkoutStatItem(
            icon: AppIcons.target,
            title: program.isSkill
                ? 'Stages'
                : hasSteps
                ? 'Steps'
                : 'Moves',
            value: program.isSkill || hasSteps
                ? '${program.days.length}'
                : '${program.days.first.exercises.length}',
            unit: '',
          ),
        WorkoutStatItem(
          icon: AppIcons.progress,
          title: 'Level',
          value: calProgram == null
              ? program.level
              : CalisthenicsCopy.levelName(calProgram.level),
          unit: '',
        ),
      ],
      warning:
          calWarning ??
          (active == null || isActive || !canStart
              ? null
              : 'Starting this program replaces ${_activeProgramName ?? active.name} and '
                    'reschedules your upcoming sessions.'),
    );
  }

  List<ProgramItem> get programs {
    final activeId = _state.activeProgram?.id;
    final filtered =
        [
          for (final program in _programs)
            if (_matchesFilters(program) &&
                !(_isChatPlanActive && program.isGenerated))
              program,
        ]..sort((a, b) {
          final activeOrder = (b.id == activeId ? 1 : 0).compareTo(
            a.id == activeId ? 1 : 0,
          );
          if (activeOrder != 0) return activeOrder;
          final generatedOrder = (b.isGenerated ? 1 : 0).compareTo(
            a.isGenerated ? 1 : 0,
          );
          if (generatedOrder != 0) return generatedOrder;
          final customOrder = (b.isCustom ? 1 : 0).compareTo(
            a.isCustom ? 1 : 0,
          );
          if (customOrder != 0) return customOrder;
          return a.name.compareTo(b.name);
        });
    return [for (final program in filtered) _itemOf(program)];
  }

  bool _isPremium(WorkoutProgramEntity program) =>
      program.goal.isPremium && !program.isCustom && !program.isChallenge;

  String _programSummaryOf(WorkoutProgramEntity program) =>
      GymLibrary.programOfCourse(program.course)?.tagline ??
      CalisthenicsLibrary.programOfCourse(program.course)?.tagline ??
      program.description;

  String _lengthLabelOf(WorkoutProgramEntity program) {
    final days = program.lengthDays;
    if (program.hasFixedLength && days % DateTime.daysPerWeek != 0) {
      return '$days days';
    }
    final weeks = program.hasFixedLength
        ? days ~/ DateTime.daysPerWeek
        : program.weeks;
    return '$weeks ${weeks == 1 ? 'week' : 'weeks'}';
  }

  ProgramItem _itemOf(WorkoutProgramEntity program, {String? badgeLabel}) {
    final activeId = _state.activeProgram?.id;
    final anchor = AppDateUtils.startOfWeek(_today);
    final stages = program.days.length;
    return ProgramItem(
      id: program.id,
      name: program.name,
      description: _programSummaryOf(program),
      logo: ProgramArtwork.of(program),
      metaLabel: program.isChallenge
          ? '${program.averageMinutes} min · ${program.days.first.focus}'
          : '${program.level} · ${_lengthLabelOf(program)}',
      scheduleLabel: program.isChallenge && program.days.length > 1
          ? '${program.days.length} steps · ~${program.averageMinutes} min'
          : program.isChallenge
          ? '${program.days.first.exercises.length} moves · no kit plan needed'
          : program.isSkill
          ? '$stages ${stages == 1 ? 'stage' : 'stages'} · '
                '~${program.averageMinutes} min'
          : '${program.sessionsPerWeek}x / week · '
                '~${program.averageMinutes} min',
      weekdays: [
        if (program.isStandard)
          for (var i = 0; i < DateTime.daysPerWeek; i++)
            ProgramWeekdayItem(
              label: AppDateUtils.shortWeekday(
                AppDateUtils.addDays(anchor, i),
              ).substring(0, 1),
              isTraining: _weekdaysOf(program).contains(DateTime.monday + i),
            ),
      ],
      badgeLabel:
          badgeLabel ??
          (program.id == activeId
              ? 'Active'
              : program.isGenerated
              ? 'WAVE'
              : program.isCustom
              ? 'Custom'
              : null),
      isActive: program.id == activeId,
      isPremium: _isPremium(program),
      isWave: program.isGenerated,
    );
  }

  List<WorkoutProgramEntity> get _challenges => [
    for (final program in _allPrograms)
      if (program.isChallenge && !TrainingContent.hidesProgram(program.id))
        program,
  ]..sort((a, b) => a.id.compareTo(b.id));

  Set<String> get _challengesDoneThisWeek {
    final weekStart = AppDateUtils.startOfWeek(_today);
    return {
      for (final session in _sessions)
        if (session.isCompleted && !session.date.isBefore(weekStart))
          ?session.programId,
    };
  }

  WorkoutLevelReportItem? get levelReport {
    if (selectedDiscipline != _discipline) return null;
    final report = _baseLevelReport;
    final program = _courseProgram;
    if (report == null || program == null) return report;
    final actionLabel = report.actionLabel;
    return WorkoutLevelReportItem(
      levelLabel: CalisthenicsCopy.levelName(program.level),
      currentLabel:
          "You're at: ${program.level.standing} "
          '(${CalisthenicsCopy.programName(program)})',
      targetLabel: _calTargetLabelOf(program.level),
      verdictTitle: report.verdictTitle,
      verdictMessage: report.verdictMessage,
      isReady: report.isReady,
      actionLabel: actionLabel,
      secondaryActionLabel: actionLabel == _calRetestLabel
          ? null
          : _calRetestLabel,
    );
  }

  String _calTargetLabelOf(CalLevel level) {
    final next = level.next;
    if (next == null) return 'Top level: rotate your skills each block';
    return 'Moving to: ${_calTargetNameOf(level)} '
        '(${CalisthenicsLibrary.startProgramOf(next).name})';
  }

  String? _calTargetNameOf(CalLevel level) =>
      CalisthenicsLibrary.targetNameOf(level);

  WorkoutLevelReportItem? get _baseLevelReport {
    final active = _state.activeProgram;
    if (active == null || !_activeMatchesDiscipline) return null;
    final today = _today;
    final daysOnPlan =
        AppDateUtils.daysBetween(_levelTrackingStart(active), today) + 1;
    if (daysOnPlan < 1) return null;
    final weeksOnPlan = (daysOnPlan / DateTime.daysPerWeek).ceil().clamp(
      1,
      _reportWeeks,
    );
    final month = _levelWindowOf(
      from: AppDateUtils.addDays(
        today,
        -(_reportWeeks * DateTime.daysPerWeek - 1),
      ),
      planned: active.daysPerWeek * weeksOnPlan,
    );
    final adherence = month.adherence;
    final reserve = month.reserve;
    final weeksLeft = _reportWeeks - daysOnPlan ~/ DateTime.daysPerWeek;
    final next = _nextLevelLabel;
    final levelLabel = _currentLevelLabel;
    final window = _levelWindowLabel(active);
    if (_discipline == WorkoutDiscipline.yoga) {
      return _yogaLevelReport(
        levelLabel: levelLabel,
        weeksLeft: weeksLeft,
        adherence: adherence,
        window: window,
      );
    }
    final verdict = WorkoutLevelRule.verdictOf(
      weeksLeft: weeksLeft,
      adherence: adherence,
      averageReserve: reserve,
    );
    if (verdict == WorkoutLevelVerdict.checkPending) {
      return WorkoutLevelReportItem(
        levelLabel: levelLabel,
        verdictTitle:
            'Level check in $weeksLeft '
            '${weeksLeft == 1 ? 'week' : 'weeks'}',
        verdictMessage:
            'WAVE reviews your consistency, sets, reps and reps in reserve '
            'after $_reportWeeks weeks on the plan before deciding on a '
            'level-up.',
        isReady: false,
      );
    }
    if (verdict == WorkoutLevelVerdict.needsEffortData) {
      return WorkoutLevelReportItem(
        levelLabel: levelLabel,
        verdictTitle: 'Log your reps in reserve',
        verdictMessage:
            'You completed ${(adherence * _percent).round()}% of your planned '
            'sessions $window. Log how many reps you had left on your sets '
            'so WAVE can confirm you are ready to move up.',
        isReady: false,
      );
    }
    if (verdict == WorkoutLevelVerdict.holdLowReserve) {
      return WorkoutLevelReportItem(
        levelLabel: levelLabel,
        verdictTitle: 'Hold this level',
        verdictMessage:
            'Your consistency is there, but sets are ending with almost '
            'nothing left (${reserve?.toStringAsFixed(1)} reps in reserve on '
            'average). Stay here until they feel more comfortable.',
        isReady: false,
      );
    }
    final calRetest = _calRetestReportOf(
      verdict: verdict,
      adherence: adherence,
      levelLabel: levelLabel,
      window: window,
    );
    if (calRetest != null) return calRetest;
    if (verdict == WorkoutLevelVerdict.ready) {
      return WorkoutLevelReportItem(
        levelLabel: levelLabel,
        verdictTitle: next == null
            ? 'Top level, still progressing'
            : 'Ready for $next',
        verdictMessage: next == null
            ? 'You completed ${(adherence * _percent).round()}% of your '
                  'planned sessions $window. WAVE keeps raising sets, reps '
                  'and load inside your plan.'
            : 'You completed ${(adherence * _percent).round()}% of your '
                  'planned sessions $window, with reps to spare. You can '
                  'move up.',
        isReady: next != null,
        actionLabel: next == null ? null : 'Level up to $next',
      );
    }
    return WorkoutLevelReportItem(
      levelLabel: levelLabel,
      verdictTitle: adherence >= _steadyAdherence
          ? 'On track to level up'
          : 'Build consistency first',
      verdictMessage:
          'You completed ${(adherence * _percent).round()}% of your planned '
          'sessions $window. Reach '
          '${(_readyAdherence * _percent).round()}% to level up.',
      isReady: false,
    );
  }

  WorkoutLevelReportItem? _calRetestReportOf({
    required WorkoutLevelVerdict verdict,
    required double adherence,
    required String levelLabel,
    required String window,
  }) {
    final program = _courseProgram;
    final active = _state.activeProgram;
    final next = program?.level.next;
    if (verdict != WorkoutLevelVerdict.ready ||
        program == null ||
        active == null ||
        next == null ||
        levelUpProgramId != null) {
      return null;
    }
    final week = CalisthenicsPlanMapper.weekOf(
      program,
      active,
      calProfile,
      _today,
    );
    final testWeek = [
      for (var i = week; i <= program.weeks; i++)
        if (CalisthenicsLibrary.periodWeekOf(program.id, i).isTest) i,
    ].firstOrNull;
    final when = testWeek == null || testWeek == week
        ? 'This is your test week.'
        : 'Your test week is week $testWeek.';
    return WorkoutLevelReportItem(
      levelLabel: levelLabel,
      verdictTitle: 'Consistency check passed',
      verdictMessage:
          'You completed ${(adherence * _percent).round()}% of your planned '
          'sessions $window, with reps to spare. To move up to '
          '${_calTargetNameOf(program.level) ?? next.title}, pass '
          'its level test. $when',
      isReady: false,
      actionLabel: _calRetestLabel,
    );
  }

  static const String _calRetestLabel = 'Take the level-up test';

  WorkoutLevelReportItem _yogaLevelReport({
    required String levelLabel,
    required int weeksLeft,
    required double adherence,
    required String window,
  }) {
    final percent = (adherence * _percent).round();
    final String title;
    final String message;
    if (weeksLeft > 0) {
      title =
          'Progress check in $weeksLeft '
          '${weeksLeft == 1 ? 'week' : 'weeks'}';
      message =
          'WAVE reviews how consistently you practise after $_reportWeeks '
          'weeks on the course.';
    } else if (adherence >= _readyAdherence) {
      title = 'Course practice on track';
      message =
          'You completed $percent% of your planned sessions $window. More Hatha '
          'levels are on the way. Keep deepening your holds and breath '
          'inside this course.';
    } else {
      title = adherence >= _steadyAdherence
          ? 'On track'
          : 'Build consistency first';
      message =
          'You completed $percent% of your planned sessions $window. '
          'Aim for ${(_readyAdherence * _percent).round()}% '
          'to get the most from the course.';
    }
    return WorkoutLevelReportItem(
      levelLabel: levelLabel,
      verdictTitle: title,
      verdictMessage: message,
      isReady: false,
    );
  }

  DateTime _levelTrackingStart(ActiveProgramEntry active) {
    var start = active.startDate;
    if (_courseProgram != null) return start;
    for (final session in _sessions) {
      if (!session.isCompleted || session.isManual) continue;
      final day = AppDateUtils.dateOnly(session.date);
      if (day.isBefore(start)) start = day;
    }
    return start;
  }

  String _levelWindowLabel(ActiveProgramEntry active) {
    const window = 'over the last $_reportWeeks weeks';
    return _levelTrackingStart(active).isBefore(active.startDate)
        ? '$window, earlier programs included'
        : window;
  }

  ({double adherence, double? reserve}) _levelWindowOf({
    required DateTime from,
    required int planned,
  }) {
    final start = _state.activeProgram?.startDate;
    final since =
        _courseProgram != null && start != null && from.isBefore(start)
        ? start
        : from;
    var done = 0;
    var reserveTotal = 0;
    var reserveCount = 0;
    for (final session in _sessions) {
      if (!session.isCompleted || session.date.isBefore(since)) continue;
      if (!session.isManual) done++;
      for (final entry in session.exercises) {
        for (final set in entry.workingSets) {
          final reserve = set.repsInReserve;
          if (reserve == null) continue;
          reserveTotal += reserve;
          reserveCount++;
        }
      }
    }
    return (
      adherence: planned > 0 ? (done / planned).clamp(0, 1).toDouble() : 0,
      reserve: reserveCount == 0 ? null : reserveTotal / reserveCount,
    );
  }

  WorkoutProgramProgressItem? get programProgress {
    final active = _state.activeProgram;
    final item = activeProgram;
    if (active == null ||
        item == null ||
        selectedDiscipline != _discipline ||
        !_activeMatchesDiscipline) {
      return null;
    }
    final program = _activeProgramEntity;
    final loaded = {for (final session in _sessions) session.id};
    final sessions = [
      ..._sessions,
      for (final session in _olderProgramSessions)
        if (!loaded.contains(session.id)) session,
    ];
    final week = WorkoutProgramProgress.weekOf(
      active: active,
      program: program,
      sessions: sessions,
      today: _today,
    );
    final whole = WorkoutProgramProgress.wholeOf(
      active: active,
      program: program,
      sessions: sessions,
    );
    return WorkoutProgramProgressItem(
      programName: item.name,
      scheduleLabel: item.scheduleLabel,
      periods: [
        if (!week.isEmpty) _programPeriodOf('This week', week),
        _programPeriodOf('Whole program', whole),
      ],
    );
  }

  WorkoutLevelPeriodItem _programPeriodOf(
    String label,
    ProgramPeriodTotals totals,
  ) {
    final reserve = totals.averageReserve;
    final done = totals.done;
    return WorkoutLevelPeriodItem(
      label: label,
      sessionsLabel: totals.planned > 0
          ? '$done of ${totals.planned} sessions'
          : '$done ${done == 1 ? 'session' : 'sessions'}',
      detailLabel: totals.sets == 0
          ? 'No sets logged yet'
          : [
              '${totals.sets} sets',
              '${totals.reps} reps',
              if (reserve != null)
                '${reserve.toStringAsFixed(1)} avg RIR'
              else if (_discipline != WorkoutDiscipline.yoga)
                'No RIR logged',
            ].join(' · '),
      progress: totals.progress,
    );
  }

  Future<void> _loadOlderProgramSessions() async {
    final active = _state.activeProgram;
    if (active == null || !_hasUnloadedSessions) return;
    final oldest = _sessions
        .map((session) => session.startedAt)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    if (oldest.isBefore(active.startDate) || oldest == _olderProgramBefore) {
      return;
    }
    _olderProgramBefore = oldest;
    try {
      final older = await _sessionService.loadSessionsBefore(oldest);
      if (_disposed || oldest != _olderProgramBefore) return;
      _olderProgramSessions = older;
      notifyListeners();
    } on WorkoutException {
      if (oldest == _olderProgramBefore) _olderProgramBefore = null;
    }
  }

  String get _currentLevelLabel => switch (_discipline) {
    WorkoutDiscipline.calisthenics => calLevel.label,
    WorkoutDiscipline.yoga => ProgramLevel.beginner.label,
    _ => _primaryLevel?.label ?? 'Your level',
  };

  ProgramLevel? get _primaryLevel {
    final key = _discipline == WorkoutDiscipline.yoga
        ? _yogaExperienceKey
        : _gymExperienceKey;
    final answer = _answers[key];
    if (answer is! String) return null;
    for (final level in ProgramLevel.values) {
      if (level.label.toLowerCase() == answer.trim().toLowerCase()) {
        return level;
      }
    }
    return null;
  }

  ProgramLevel? get _nextProgramLevel => _discipline == WorkoutDiscipline.yoga
      ? null
      : switch (_primaryLevel) {
          ProgramLevel.beginner => ProgramLevel.intermediate,
          ProgramLevel.intermediate => ProgramLevel.advanced,
          _ => null,
        };

  String? get _nextLevelLabel => switch (_discipline) {
    WorkoutDiscipline.calisthenics => _calTargetNameOf(calLevel),
    _ => _nextProgramLevel?.label,
  };

  CalPathwayDecision? get calPathway {
    final current = _courseProgram;
    if (current == null || _calState.retestOn == null) return null;
    if (_calState.programId != null && _calState.programId != current.id) {
      return null;
    }
    return CalisthenicsPathways.afterRetest(
      current.id,
      calProfile.latestResults,
      useAlt: calProfile.usesAltGates,
      queuedProgramId: _calState.queuedProgramId,
    );
  }

  bool get opensCalisthenicsRetest =>
      _discipline == WorkoutDiscipline.calisthenics && levelUpProgramId == null;

  String? get levelUpProgramId {
    if (_discipline != WorkoutDiscipline.calisthenics) return null;
    final decision = calPathway;
    if (decision == null || !decision.movesUp) return null;
    return CalisthenicsLibrary.program(decision.programId)?.courseId;
  }

  String get levelUpTitle => 'Level up to ${_nextLevelLabel ?? ''}?';

  String get levelUpMessage =>
      'WAVE updates your experience level and rebuilds your plan at the new '
      'level. Upcoming sessions are replaced; workouts you already logged '
      'stay in your history.';

  String get levelUpConfirmLabel => 'Level up';

  String get levelUpCancelLabel => 'Not yet';

  Future<void> levelUp() async {
    final next = _nextProgramLevel;
    if (next == null || _isBuildingPlan) return;
    try {
      await _answersService.saveAnswers({
        ..._answers,
        _gymExperienceKey: next.label,
      });
    } on OnboardingAnswersException catch (error) {
      _planBuildError = error.message;
      notifyListeners();
      return;
    }
    await buildPlan();
  }

  WorkoutProgramEntity? _programById(String id) {
    for (final program in _allPrograms) {
      if (program.id == id) return program;
    }
    return null;
  }

  Future<void> startProgram(String id, ProgramStartConfig config) async {
    final program = _programById(id);
    if (program == null || _isStartingProgram) return;
    _startingProgramId = id;
    _errorMessage = null;
    _selectedDiscipline = WorkoutDiscipline.ofProgram(program);
    _goalFilter = _allFilter;
    _levelFilter = null;
    _isBrowsingPrograms = true;
    _focusedSessionId = null;
    _setDate(_today);
    selectTab(WorkoutTab.overview);
    notifyListeners();
    try {
      await _planService.applyProgram(
        program: program,
        activeProgram: _programService.activeEntryFor(
          program,
          startDate: config.startDate,
          weeks: config.weeks,
          weekdays: config.weekdays,
        ),
        answers: _answers.isEmpty ? null : _answers,
        from: config.startDate,
        clearFrom: _today,
        savesProgram: false,
      );
    } on WorkoutException catch (error) {
      _onError(error);
    } finally {
      _startingProgramId = null;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> applyCalisthenicsPathway(CalPathwayDecision decision) async {
    final target = CalisthenicsLibrary.program(decision.programId);
    final program = target == null ? null : _programById(target.courseId);
    if (target == null || program == null) {
      await refreshCalisthenicsState();
      return;
    }
    final weeks = target.weeks - decision.startWeek + 1;
    final active = ActiveProgramEntry(
      id: program.id,
      name: program.name,
      level: program.level,
      startedAt: _today,
      totalWeeks: weeks,
      daysPerWeek: program.sessionsPerWeek,
      weekdays: _weekdaysOf(program),
      totalDays: weeks * DateTime.daysPerWeek,
    );
    try {
      await _planService.scheduleProgram(
        program,
        active,
        from: _today,
        saveActive: true,
      );
      await refreshCalisthenicsState();
      _setDate(_today);
      selectTab(WorkoutTab.overview);
    } on WorkoutException catch (error) {
      _onError(error);
    }
  }

  bool get _hasSessionInProgress {
    final today = _today;
    return _sessions.any(
      (session) =>
          session.isInProgress && AppDateUtils.isSameDay(session.date, today),
    );
  }

  Future<ActiveWorkoutArgs?> startExtraSession(
    String programId,
    int dayIndex,
  ) async {
    final program = _programById(programId);
    if (program == null || _isStartingExtra || _hasSessionInProgress) {
      return null;
    }
    if (dayIndex < 0 || dayIndex >= program.days.length) return null;
    _isStartingExtra = true;
    try {
      final today = _today;
      final active = _programService.activeEntryFor(
        program,
        startDate: today,
        weekdays: [
          for (var i = 0; i < program.days.length; i++)
            (today.weekday - 1 + i - dayIndex) % DateTime.daysPerWeek + 1,
        ],
      );
      final plan = await _planService.buildPlan(
        date: today,
        program: program,
        activeProgram: active,
      );
      if (plan == null) return null;
      final session = await _sessionService.startExtraSession(plan);
      _setDate(today);
      return ActiveWorkoutArgs(
        date: today,
        plan: plan,
        history: _sessions,
        session: session,
      );
    } on WorkoutException catch (error) {
      _onError(error);
      return null;
    } finally {
      _isStartingExtra = false;
    }
  }

  String deleteProgramTitle(ProgramDetailItem detail) =>
      'Delete ${detail.name}?';

  String deleteProgramMessage(ProgramDetailItem detail) => detail.isActive
      ? 'This also stops the program and clears your upcoming sessions. '
            'Workouts you already logged stay in your history.'
      : 'This removes the program. Workouts you already logged stay in your '
            'history.';

  String stopProgramTitle(ProgramDetailItem detail) => 'Stop ${detail.name}?';

  String get stopProgramMessage =>
      'Your upcoming planned sessions will be cleared. Workouts you already '
      'logged stay in your history, and you can start any program again.';

  Future<void> stopProgram() async {
    try {
      await _clearProgram();
    } on WorkoutException catch (error) {
      _onError(error);
    }
  }

  Future<void> _clearProgram() {
    _focusedSessionId = null;
    return _planService.clearUpcoming(_today, stopProgram: true);
  }

  Future<void> deleteProgram(String id) async {
    final program = _programById(id);
    if (program == null || !program.isCustom) return;
    final programs = _allPrograms;
    _allPrograms = [
      for (final other in programs)
        if (other.id != id) other,
    ];
    if (_goalFilter == _mineFilter && !_hasCustomPrograms) {
      backToExplore();
    } else {
      notifyListeners();
    }
    try {
      if (_state.activeProgram?.id == id) await _clearProgram();
      await _catalogService.deleteProgram(id);
    } on WorkoutException catch (error) {
      _allPrograms = programs;
      _onError(error);
    }
  }

  void stepTab(int delta) {
    final index = _selectedTab.index + delta;
    if (index < 0 || index >= WorkoutTab.values.length) return;
    selectTab(WorkoutTab.values[index]);
  }

  void selectTab(WorkoutTab tab) {
    if (tab == _selectedTab) return;
    _tabReverse = tab.index < _selectedTab.index;
    _selectedTab = tab;
    _showsFullHistory = false;
    notifyListeners();
    _reloadHistoryIfVisible();
  }

  void previousDay() {
    if (canGoPrevious) _setDate(AppDateUtils.addDays(_selectedDate, -1));
  }

  void nextDay() {
    if (canGoNext) _setDate(AppDateUtils.addDays(_selectedDate, 1));
  }

  void selectDate(DateTime date) => _setDate(AppDateUtils.dateOnly(date));

  void _onNewDay() {
    if (WorkoutPlanBuildService.isGeneratedActive(_state) &&
        WorkoutPlanBuildService.hasEnded(_state, _today)) {
      _renewTried = true;
      unawaited(_renewPlan());
    }
    final previousDay = AppDateUtils.addDays(_today, -1);
    if (AppDateUtils.isSameDay(_selectedDate, previousDay)) {
      _setDate(_today);
    } else {
      notifyListeners();
    }
    _reloadHistoryIfVisible();
  }

  void _dropStaleDay() {
    if (!_isPlanStale && !_isCatchUpStale) return;
    if (_isPlanStale) _plan = null;
    if (_isCatchUpStale) _catchUps = const [];
    notifyListeners();
  }

  void _setDate(DateTime date) {
    if (AppDateUtils.isSameDay(date, _selectedDate)) return;
    _dateDirection = date.isAfter(_selectedDate)
        ? DateChangeDirection.forward
        : DateChangeDirection.backward;
    _tabReverse = !date.isAfter(_selectedDate);
    _selectedDate = date;
    _focusedSessionId = null;
    _isPlanStale = true;
    _isCatchUpStale = true;
    _staleTimer?.cancel();
    _staleTimer = Timer(AppMotion.contentHeightHold, _dropStaleDay);
    _shiftOffer = null;
    notifyListeners();
    _watchPlan();
    unawaited(_ensurePlan());
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _buildTicker?.cancel();
    _dayRollover.cancel();
    _answersSubscription?.cancel();
    _sessionSubscription?.cancel();
    _stateSubscription?.cancel();
    _firstLoadTimer?.cancel();
    _staleTimer?.cancel();
    _programSubscription?.cancel();
    _exerciseSubscription?.cancel();
    _planSubscription?.cancel();
    _catchUpSubscription?.cancel();
    _pendingPlanSubscription?.cancel();
    super.dispose();
  }
}

class _DayWorkout {
  const _DayWorkout({
    required this.planDate,
    this.plan,
    this.session,
    this.isCatchUp = false,
  });

  final DateTime planDate;
  final WorkoutPlanEntity? plan;
  final WorkoutSessionEntity? session;
  final bool isCatchUp;

  String get id =>
      plan != null ? AppDateUtils.dateKey(planDate) : session?.id ?? '';
}
