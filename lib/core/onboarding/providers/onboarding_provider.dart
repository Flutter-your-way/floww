import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/health/models/health_prefill.dart';
import 'package:floww/config/utils/formatters/measurement_converter.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/safety/models/health_screening.dart';
import 'package:floww/core/safety/services/age_policy.dart';
import '../data/onboarding_data.dart';
import '../models/goal_pace.dart';
import '../models/onboarding_analysis.dart';
import '../models/onboarding_models.dart';
import 'package:floww/config/entities/onboarding_details_entity.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import '../services/onboarding_rules.dart';
import '../services/onboarding_service.dart';
import 'onboarding_wave_provider.dart';

class OnboardingProvider extends ChangeNotifier {
  OnboardingProvider({
    OnboardingService? onboardingService,
    Map<String, dynamic>? initialAnswers,
    OnboardingWaveProvider? wave,
    AuthService? authService,
    HealthPrefillLoader? prefillLoader,
    String? healthSourceName,
    String? countryCode,
  }) : this._(
         onboardingService ?? OnboardingService(),
         initialAnswers,
         wave,
         authService,
         prefillLoader,
         healthSourceName,
         countryCode,
       );

  OnboardingProvider._(
    OnboardingService service,
    Map<String, dynamic>? initialAnswers,
    OnboardingWaveProvider? wave,
    AuthService? authService,
    HealthPrefillLoader? prefillLoader,
    String? healthSourceName,
    String? countryCode,
  ) : _onboardingService = service,
      _authService = authService,
      _prefillLoader = prefillLoader,
      _healthSourceName = healthSourceName ?? _defaultSourceName,
      wave = wave ?? OnboardingWaveProvider(aiReply: service.waveReply) {
    _waveHolding = this.wave.isHolding;
    this.wave.addListener(_onWaveChanged);
    if (initialAnswers != null) _answers.addAll(initialAnswers);
    _answers.putIfAbsent(
      _unitSystemId,
      () =>
          _imperialRegions.contains(
            countryCode ?? PlatformDispatcher.instance.locale.countryCode,
          )
          ? _imperial
          : _metric,
    );
  }

  static const String _defaultSourceName = 'Health';
  static const Set<String> _imperialRegions = {'US', 'LR', 'MM'};
  static const String _metric = 'Metric';
  static const String sourceTyped = 'typed';
  static const String sourceHealth = 'health';
  static const String sourceDefault = 'default';
  static const String answerMetaKey = 'answer_meta';
  static const String pushbackLogKey = 'pushback_log';
  static const String consentKey = 'consent';
  static const String consentPolicyVersion = '2026-11-28';
  static const String extraDaysOptionalId = 'extra_days_optional';
  static const String healthStepsAverageId = 'health_steps_average';
  static const String healthWorkoutDaysId = 'health_workout_days';

  static const String _noneOption = 'None';
  static const String heightUnitId = 'height_unit';
  static const String feetUnit = 'ft';
  static const String _cmUnit = 'cm';
  static const String _unitSystemId = 'unit_system';
  static const String _imperial = 'Imperial';

  final OnboardingService _onboardingService;
  final AuthService? _authService;
  final HealthPrefillLoader? _prefillLoader;
  final String _healthSourceName;
  final OnboardingWaveProvider wave;
  final Map<String, String> _sources = {};
  final Map<String, String> _answeredAt = {};
  final List<Map<String, dynamic>> _pushbackLog = [];
  final Set<String> _settledPushbacks = {};

  OnboardingPushback? _pendingPushback;
  bool _isPrefilling = false;

  OnboardingPushback? get pendingPushback => _pendingPushback;
  bool get isPrefilling => _isPrefilling;
  List<Map<String, dynamic>> get pushbackLog => List.unmodifiable(_pushbackLog);

  bool _isAgeBlocked = false;
  bool _isClosingAccount = false;
  String? closeAccountError;

  bool get isAgeBlocked => _isAgeBlocked;
  bool get isClosingAccount => _isClosingAccount;

  bool _isOnIntro = true;
  bool _hasLeftIntro = false;

  bool get isOnIntro => _isOnIntro;
  bool get hasLeftIntro => _hasLeftIntro;

  void startQuestions() {
    if (!_isOnIntro) return;
    _isOnIntro = false;
    _hasLeftIntro = true;
    notifyListeners();
  }

  void returnToIntro() {
    if (_isOnIntro) return;
    _isOnIntro = true;
    notifyListeners();
  }

  static const Map<String, List<String>> _dependents = {
    primaryGoalId: [OnboardingData.targetWeightId],
    OnboardingData.sportId: [OnboardingData.sportDaysId],
    OnboardingData.trainingTypeId: [
      OnboardingData.secondaryTypeId,
      OnboardingData.trainingHistoryId,
      OnboardingData.gymPushupsId,
      OnboardingData.gymPlanLengthId,
      'gym_equipment',
      'cal_equipment',
      HealthScreening.calisthenicsRisksId,
    ],
    OnboardingData.trainingHistoryId: [
      'lift_squat',
      'lift_bench',
      'lift_deadlift',
      'lift_ohp',
      OnboardingData.liftRepsId,
    ],
    HealthScreening.heartId: [
      HealthScreening.heartTypeId,
      HealthScreening.bloodPressureId,
    ],
    HealthScreening.heartTypeId: [HealthScreening.bloodPressureId],
    HealthScreening.chronicId: [HealthScreening.conditionsId],
  };

  int _currentPhaseIndex = 0;
  int _currentQuestionIndex = 0;
  final Map<String, dynamic> _answers = {};

  bool isSubmitting = false;
  String? submitError;
  bool _waveHolding = false;
  bool _disposed = false;

  void _onWaveChanged() {
    final holding = wave.isHolding;
    if (holding == _waveHolding) return;
    _waveHolding = holding;
    notifyListeners();
  }

  OnboardingAnalysis? _analysis;
  bool isAnalyzing = false;
  String? analysisError;
  int _analysisRun = 0;

  int get currentPhaseIndex => _currentPhaseIndex;
  int get currentQuestionIndex => _currentQuestionIndex;
  Map<String, dynamic> get answers => _answers;
  OnboardingAnalysis? get analysis => _analysis;

  List<OnboardingPhase> get activePhases =>
      OnboardingData.activePhasesFor(_answers);

  OnboardingPhase get currentPhase => activePhases[_currentPhaseIndex];
  OnboardingQuestion get currentQuestion =>
      currentPhase.questions[_currentQuestionIndex];

  bool get isOnAnalysis => currentQuestion.inputType == InputType.loading;

  bool _isFullScreen(OnboardingQuestion question) =>
      question.inputType == InputType.loading ||
      question.inputType == InputType.summary;

  bool get isOnBlueprint =>
      currentQuestion.inputType == InputType.summary && _analysis != null;

  List<String> get analysisSteps => [
    for (final option in currentQuestion.options ?? const <QuestionOption>[])
      option.title,
  ];

  String get blueprintTitle {
    final name = _answers['name'];
    final firstName = name is String ? name.trim().split(' ').first : '';
    return firstName.isEmpty ? 'Your Blueprint' : "$firstName's Blueprint";
  }

  int get chapterIndex => currentPhase.chapter;

  int get chapterCount => OnboardingData.chapterTitles.length;

  String get chapterTitle => OnboardingData.chapterTitles[chapterIndex];

  double get chapterProgress {
    final inChapter = [
      for (final phase in activePhases)
        if (phase.chapter == chapterIndex) ...phase.questions,
    ];
    if (inChapter.isEmpty) return 0;
    final position = inChapter.indexWhere((q) => q.id == currentQuestion.id);
    return ((position + 1) / inChapter.length).clamp(0.0, 1.0);
  }

  double get globalProgress {
    int totalQuestions = 0;
    for (var phase in activePhases) {
      totalQuestions += phase.questions.length;
    }

    int currentGlobalIndex = 0;
    for (int i = 0; i < _currentPhaseIndex; i++) {
      currentGlobalIndex += activePhases[i].questions.length;
    }
    currentGlobalIndex += _currentQuestionIndex;

    if (totalQuestions == 0) return 0.0;
    return (currentGlobalIndex + 1) / totalQuestions;
  }

  /// Get answer for a specific question
  dynamic getAnswer(String questionId) {
    return _answers[questionId];
  }

  String? subtitleFor(OnboardingQuestion question) {
    if (_sources[question.id] == sourceHealth &&
        _answers[question.id] != null) {
      return 'From $_healthSourceName. Sound right? Change it if not.';
    }
    return question.subtitle;
  }

  Duration? sleepDurationFor(String questionId) {
    if (questionId != 'wake_time') return null;
    final sleep = _answers['sleep_time'];
    final wake = _answers['wake_time'];
    if (sleep is! DateTime || wake is! DateTime) return null;
    final sleepMinutes = sleep.hour * 60 + sleep.minute;
    final wakeMinutes = wake.hour * 60 + wake.minute;
    return Duration(
      minutes: (wakeMinutes - sleepMinutes) % Duration.minutesPerDay,
    );
  }

  static const String primaryGoalId = 'primary_goal';
  static const String goalPaceId = 'goal_pace';
  static const String goalPaceUnitId = 'goal_pace_unit';

  bool hasGoalPace(String questionId, String option) =>
      questionId == primaryGoalId && GoalPaceConfig.byGoal.containsKey(option);

  GoalPaceProjection? goalPaceProjectionFor(String questionId, String option) {
    if (questionId != primaryGoalId) return null;
    final config = GoalPaceConfig.byGoal[option];
    if (config == null) return null;
    final pace = _answers[goalPaceId];
    final weight = _answers['weight'];
    return GoalPaceProjection.from(
      config: config,
      pace: pace is double && _answers[primaryGoalId] == option
          ? config.snap(pace)
          : config.initial,
      weight: weight is double ? weight : GoalPaceConfig.fallbackWeight,
      today: DateTime.now(),
    );
  }

  void setGoalPace(GoalPaceConfig config, double pace) {
    final snapped = config.snap(pace);
    if (_answers[goalPaceId] == snapped) return;
    setAnswer(goalPaceId, snapped);
  }

  /// Save an answer and notify listeners so UI updates instantly
  void setAnswer(
    String questionId,
    dynamic answer, {
    bool react = true,
    String source = sourceTyped,
  }) {
    if (questionId == primaryGoalId && _answers[questionId] != answer) {
      _resetGoalPace(GoalPaceConfig.byGoal[answer]);
    }
    final previous = _answers[questionId];
    _answers[questionId] = answer;
    _mark(questionId, source);
    _pruneHidden(questionId);
    _analysis = null;
    notifyListeners();
    if (react) _react(questionId, previous);
    if (questionId == OnboardingData.healthAccessId &&
        answer == OnboardingData.allowHealth &&
        previous != answer) {
      _prefill();
    }
  }

  void setPainAreas(Map<String, double> areas) {
    final otherPainId = OnboardingData.painIdOf(
      OnboardingData.injuryOtherJoint,
    );
    if (areas.isEmpty) {
      _answers.remove(otherPainId);
    } else {
      _answers[otherPainId] = areas.values.reduce((a, b) => a > b ? a : b);
      _mark(otherPainId, sourceTyped);
    }
    setAnswer(
      OnboardingData.injuryOtherAreasId,
      areas.isEmpty ? null : Map<String, double>.unmodifiable(areas),
      react: false,
    );
  }

  void addPainArea(String area) {
    final name = area.trim();
    if (name.isEmpty) return;
    final areas = OnboardingData.injuryOtherAreasOf(_answers);
    final taken = areas.keys.any((k) => k.toLowerCase() == name.toLowerCase());
    if (taken) return;
    setPainAreas({...areas, name: 0});
  }

  void setPainAreaLevel(String area, double level) {
    final areas = OnboardingData.injuryOtherAreasOf(_answers);
    if (!areas.containsKey(area) || areas[area] == level) return;
    setPainAreas({...areas, area: level});
  }

  void removePainArea(String area) {
    setPainAreas(
      {...OnboardingData.injuryOtherAreasOf(_answers)}..remove(area),
    );
  }

  List<String> otherEntriesFor(String questionId) =>
      OnboardingData.otherEntriesOf(_answers, questionId);

  void addOtherEntry(String questionId, String text) {
    for (final name in OnboardingData.entryListOf(text)) {
      final entries = otherEntriesFor(questionId);
      final taken = entries.any((e) => e.toLowerCase() == name.toLowerCase());
      if (taken) continue;
      if (questionId == OnboardingData.injuriesId) {
        addPainArea(name);
        continue;
      }
      final id = OnboardingData.otherEntryIds[questionId];
      if (id == null) return;
      setAnswer(
        id,
        List<String>.unmodifiable([...entries, name]),
        react: false,
      );
    }
  }

  void removeOtherEntry(String questionId, String entry) {
    if (questionId == OnboardingData.injuriesId) {
      removePainArea(entry);
      return;
    }
    final id = OnboardingData.otherEntryIds[questionId];
    if (id == null) return;
    final entries = otherEntriesFor(questionId)..remove(entry);
    setAnswer(
      id,
      entries.isEmpty ? null : List<String>.unmodifiable(entries),
      react: false,
    );
  }

  void initAnswer(String questionId, dynamic answer) {
    if (_answers[questionId] != null) return;
    setAnswer(questionId, answer, react: false, source: sourceDefault);
  }

  void _mark(String questionId, String source) {
    _sources[questionId] = source;
    _answeredAt[questionId] = AppDateUtils.isoKey(DateTime.now());
  }

  void _pruneHidden(String questionId) {
    final visible = {
      for (final phase in activePhases)
        for (final question in phase.questions) ...[
          question.id,
          for (final sub
              in question.subQuestions ?? const <OnboardingQuestion>[])
            sub.id,
        ],
    };
    for (final id in _dependents[questionId] ?? const <String>[]) {
      if (!visible.contains(id)) _answers.remove(id);
    }
    for (final entry in OnboardingData.otherEntryIds.entries) {
      if (!OnboardingData.picksOther(_answers, entry.key)) {
        _answers.remove(entry.value);
      }
    }
    if (visible.contains(OnboardingData.injuryOtherAreasId)) {
      visible.add(OnboardingData.painIdOf(OnboardingData.injuryOtherJoint));
    }
    if (questionId == OnboardingData.injuriesId) {
      _answers.removeWhere(
        (key, _) =>
            key.startsWith(OnboardingData.painPrefix) && !visible.contains(key),
      );
    }
  }

  Future<void> _prefill() async {
    final loader = _prefillLoader;
    if (loader == null || _isPrefilling) return;
    _isPrefilling = true;
    notifyListeners();
    try {
      applyPrefill(await loader());
    } finally {
      _isPrefilling = false;
      notifyListeners();
    }
  }

  void applyPrefill(HealthPrefill prefill) {
    void fill(String id, Object? value) {
      if (value == null || _answers[id] != null) return;
      _answers[id] = value;
      _mark(id, sourceHealth);
    }

    final weight = prefill.weightKg;
    final height = prefill.heightCm;
    fill('weight', weight == null ? null : (weight * 10).round() / 10);
    fill('height', height?.roundToDouble());
    fill('sleep_time', _timeOf(prefill.bedtimeMinutes));
    fill('wake_time', _timeOf(prefill.wakeMinutes));
    final steps = prefill.averageSteps;
    if (steps != null && prefill.stepDays >= HealthPrefillRules.minStepDays) {
      fill('activity_level', HealthPrefillRules.activityOf(steps));
      _answers[healthStepsAverageId] = steps.round();
    }
    final workouts = prefill.workoutDays;
    if (workouts != null) {
      fill(
        OnboardingData.recentTrainingId,
        HealthPrefillRules.recentBandOf(workouts),
      );
      _answers[healthWorkoutDaysId] = workouts;
    }
    _answers[OnboardingData.sleepNightsId] = prefill.sleepNights;
    _analysis = null;
    notifyListeners();
  }

  static DateTime? _timeOf(int? minutes) {
    if (minutes == null) return null;
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      minutes ~/ Duration.minutesPerHour,
      minutes % Duration.minutesPerHour,
    );
  }

  final Map<BlueprintTargetKind, num> _targetEdits = {};

  static const Map<BlueprintTargetKind, num> _targetSteps = {
    BlueprintTargetKind.calories: 50,
    BlueprintTargetKind.proteinG: 5,
    BlueprintTargetKind.waterMl: 100,
    BlueprintTargetKind.sleepHours: 0.5,
    BlueprintTargetKind.stepsTarget: 500,
  };

  num _proposedOf(BlueprintTargetKind kind) {
    final analysis = _analysis;
    if (analysis == null) return 0;
    return switch (kind) {
      BlueprintTargetKind.calories => analysis.targets.calories,
      BlueprintTargetKind.proteinG => analysis.targets.proteinG,
      BlueprintTargetKind.waterMl => analysis.targets.waterMl,
      BlueprintTargetKind.sleepHours => analysis.blueprint.sleepHours,
      BlueprintTargetKind.stepsTarget => analysis.blueprint.stepsTarget,
    };
  }

  TargetRange? _rangeOf(BlueprintTargetKind kind) {
    final ranges = _analysis?.ranges;
    if (ranges == null) return null;
    return switch (kind) {
      BlueprintTargetKind.calories => ranges.calories,
      BlueprintTargetKind.proteinG => ranges.proteinG,
      BlueprintTargetKind.waterMl => ranges.waterMl,
      BlueprintTargetKind.sleepHours => ranges.sleepHours,
      BlueprintTargetKind.stepsTarget => ranges.stepsTarget,
    };
  }

  num targetValueOf(BlueprintTargetKind kind) =>
      _targetEdits[kind] ?? _proposedOf(kind);

  void adjustTarget(BlueprintTargetKind kind, {required bool up}) {
    final range = _rangeOf(kind);
    if (range == null) return;
    final step = _targetSteps[kind]!;
    final next = range.clamp(targetValueOf(kind) + (up ? step : -step));
    if (next == _proposedOf(kind)) {
      _targetEdits.remove(kind);
    } else {
      _targetEdits[kind] = next;
    }
    notifyListeners();
  }

  List<BlueprintTarget> get blueprintTargets {
    final weight = _answers['weight'];
    final kg = weight is num && weight > 0 ? weight : null;
    BlueprintTarget target(
      BlueprintTargetKind kind,
      String label,
      String unit,
      String Function(num value) format,
      String why,
    ) {
      final value = targetValueOf(kind);
      final range = _rangeOf(kind);
      return BlueprintTarget(
        kind: kind,
        label: label,
        unit: unit,
        value: format(value),
        canDecrease: range != null && value > range.min,
        canIncrease: range != null && value < range.max,
        why: why,
      );
    }

    final protein = targetValueOf(BlueprintTargetKind.proteinG);
    final perKg = kg == null ? null : (protein / kg * 10).round() / 10;
    return [
      target(
        BlueprintTargetKind.calories,
        'Calories',
        'kcal',
        (value) => value.round().toString(),
        'Your maintenance, adjusted for your goal. Never below your floor.',
      ),
      target(
        BlueprintTargetKind.proteinG,
        'Protein',
        'g',
        (value) => value.round().toString(),
        perKg == null
            ? 'Spread over 3–5 meals.'
            : '$perKg g for each kg, spread over 3–5 meals.',
      ),
      target(
        BlueprintTargetKind.waterMl,
        'Water',
        'L',
        (value) => (value / 1000).toStringAsFixed(1),
        '35 ml for each kg, kept between 2 and 4 L.',
      ),
      target(
        BlueprintTargetKind.sleepHours,
        'Sleep',
        'h',
        (value) => value % 1 == 0 ? '${value.round()}' : '$value',
        'Bedtime ${_bedtimeLabel()} for your wake-up time.',
      ),
      target(
        BlueprintTargetKind.stepsTarget,
        'Steps',
        'steps',
        (value) => value.round().toString(),
        _answers[healthStepsAverageId] == null
            ? 'Set from how active your days are.'
            : 'Your 2-week average plus 1,000.',
      ),
    ];
  }

  String _bedtimeLabel() {
    final wake = _answers['wake_time'];
    final hours = targetValueOf(BlueprintTargetKind.sleepHours);
    if (wake is! DateTime) return 'about ${hours}h before you wake';
    final bed = wake.subtract(Duration(minutes: (hours * 60).round()));
    final hour = bed.hour.toString().padLeft(2, '0');
    final minute = bed.minute.toString().padLeft(2, '0');
    return 'around $hour:$minute';
  }

  BlueprintProgram get blueprintProgram {
    final days =
        (_answers[OnboardingData.trainingDaysId] as List?)?.length ?? 0;
    final cap = OnboardingRules.liftingCap(_answers);
    final lifting = cap != null && _answers[extraDaysOptionalId] == true
        ? days.clamp(0, cap)
        : days;
    final minutes = OnboardingData.sessionMinutesOf(
      _answers[OnboardingData.sessionLengthId],
    );
    final detail = [
      '$lifting ${lifting == 1 ? 'day' : 'days'} a week',
      if (minutes != null) '$minutes min',
      if (days > lifting) '+${days - lifting} optional',
    ].join(' · ');
    final level = OnboardingRules.provisionalLevel(_answers);
    return switch (OnboardingData.primaryTypeOf(_answers)) {
      OnboardingData.coachLedType => const BlueprintProgram(
        title: 'Your own program',
        detail: 'Logging mode: you lead, WAVE tracks and fuels you',
      ),
      OnboardingData.calisthenicsType when level != null => BlueprintProgram(
        title: CalisthenicsPlacement.programFor(level).name,
        detail: detail,
      ),
      OnboardingData.gymType when level != null => BlueprintProgram(
        title: 'Gym · ${level.title}',
        detail: detail,
      ),
      _ => BlueprintProgram(title: 'Yoga', detail: detail),
    };
  }

  bool get showsLearningLine =>
      !(_analysis?.blueprint.startingPoint.bodyFromHistory ?? false);

  String? get doctorNote {
    final screening = HealthScreening.fromAnswers(_answers);
    if (!screening.needsDoctorNote && !screening.pregnant) return null;
    if (screening.needsClearance) {
      return 'Check with your doctor before hard training. Until then I keep '
          'you to walking and mobility.';
    }
    return 'Check with your doctor before hard training. I keep every set '
        'at a safe effort until you are cleared.';
  }

  Map<String, dynamic> get submission => {
    ..._answers,
    if (_targetEdits.isNotEmpty)
      OnboardingDetailsEntity.targetEditsKey: {
        for (final entry in _targetEdits.entries) entry.key.name: entry.value,
      },
    answerMetaKey: {
      for (final entry in _answeredAt.entries)
        entry.key: {
          'source': _sources[entry.key] ?? sourceTyped,
          'at': entry.value,
        },
    },
    pushbackLogKey: List.of(_pushbackLog),
    consentKey: _consent,
  };

  Map<String, dynamic> get _consent {
    final now = AppDateUtils.isoKey(DateTime.now());
    final health =
        _answers[OnboardingData.healthAccessId] == OnboardingData.allowHealth;
    String state(bool granted) => granted ? 'granted' : 'skipped';
    return {
      'health': state(HealthScreening.fromAnswers(_answers).isComplete),
      'sleep': state(health),
      'wearable': state(health),
      'conditions': state(_answers[HealthScreening.conditionsId] is List),
      'at': now,
      'policyVersion': consentPolicyVersion,
    };
  }

  bool resolvePushback({required bool acceptWave}) {
    final pushback = _pendingPushback;
    if (pushback == null) return false;
    _pendingPushback = null;
    _settledPushbacks.add(pushback.key);
    final isCheck =
        pushback.kind == OnboardingPushbackKind.heightCheck ||
        pushback.kind == OnboardingPushbackKind.weightCheck;
    _pushbackLog.add({
      'id': pushback.kind.name,
      'questionId': pushback.questionId,
      'accepted': acceptWave,
      'wave': ?pushback.waveValue,
      'user': ?pushback.userValue,
      'at': AppDateUtils.isoKey(DateTime.now()),
    });
    if (acceptWave && !isCheck) {
      switch (pushback.kind) {
        case OnboardingPushbackKind.liftingDays:
          _answers[extraDaysOptionalId] = true;
        default:
          final value = pushback.waveValue;
          if (value != null) {
            setAnswer(pushback.questionId, value, react: false);
          }
      }
    } else if (pushback.kind == OnboardingPushbackKind.liftingDays) {
      _answers[extraDaysOptionalId] = false;
    }
    if (acceptWave && isCheck) {
      _settledPushbacks.remove(pushback.key);
    }
    notifyListeners();
    return !(acceptWave && isCheck);
  }

  void dismissPushback() {
    if (_pendingPushback == null) return;
    _pendingPushback = null;
    notifyListeners();
  }

  OnboardingPushback? _pushbackFor(OnboardingQuestion question) {
    final pushback = OnboardingRules.pushbackFor(question, _answers);
    if (pushback == null || _settledPushbacks.contains(pushback.key)) {
      return null;
    }
    return pushback;
  }

  void dismissAgeBlock() {
    if (!_isAgeBlocked || _isClosingAccount) return;
    _isAgeBlocked = false;
    closeAccountError = null;
    notifyListeners();
  }

  Future<bool> closeUnderageAccount() async {
    if (_isClosingAccount) return false;
    _isClosingAccount = true;
    closeAccountError = null;
    notifyListeners();
    try {
      await (_authService ?? AuthService()).deleteAccount();
      _answers.clear();
      return true;
    } on AuthException catch (error) {
      closeAccountError = error.message;
      return false;
    } catch (error) {
      debugPrint('closeUnderageAccount failed: $error');
      closeAccountError = 'Could not close this account. Please try again.';
      return false;
    } finally {
      _isClosingAccount = false;
      notifyListeners();
    }
  }

  bool get heightInFeet =>
      (_answers[heightUnitId] ??
          (_answers[_unitSystemId] == _imperial ? feetUnit : _cmUnit)) ==
      feetUnit;

  void setHeightInFeet(bool feet) {
    _answers[_unitSystemId] = feet ? _imperial : _metric;
    setAnswer(heightUnitId, feet ? feetUnit : _cmUnit, react: false);
  }

  void setHeightInches(OnboardingQuestion question, double inches) {
    _setHeightCm(
      question,
      MeasurementConverter.inchesToCm(inches.roundToDouble()),
    );
  }

  void setHeightText(OnboardingQuestion question, String text) {
    final cm = MeasurementConverter.feetInchesToCm(text);
    if (cm == null) return;
    if (cm < (question.min ?? cm) || cm > (question.max ?? cm)) return;
    _setHeightCm(question, cm);
  }

  void _setHeightCm(OnboardingQuestion question, double cm) {
    final rounded = (cm * 10).round() / 10;
    setAnswer(
      question.id,
      rounded.clamp(question.min ?? rounded, question.max ?? rounded),
    );
  }

  void reactTo(String questionId, Object? previous) =>
      _react(questionId, previous);

  void _react(String questionId, Object? previous) {
    if (isOnAnalysis) return;
    wave.answered(currentQuestion, questionId, previous, _answers);
  }

  void toggleAnswer(String questionId, String option, {bool react = true}) {
    if (_answers[questionId] != option) {
      setAnswer(questionId, option, react: react);
      return;
    }
    final previous = _answers.remove(questionId);
    if (questionId == primaryGoalId) _resetGoalPace(null);
    _analysis = null;
    notifyListeners();
    _react(questionId, previous);
  }

  void _resetGoalPace(GoalPaceConfig? config) {
    if (config == null) {
      _answers
        ..remove(goalPaceId)
        ..remove(goalPaceUnitId);
      return;
    }
    _answers[goalPaceId] = config.initial;
    _answers[goalPaceUnitId] = config.unit;
  }

  /// Helper for Multi-Select toggling
  void toggleMultiSelectAnswer(String questionId, String option) {
    final previous = _answers[questionId];
    List<String> currentList = [];
    if (_answers[questionId] != null) {
      currentList = List<String>.from(_answers[questionId]);
    }

    if (currentList.contains(option)) {
      currentList.remove(option);
    } else if (option == _noneOption) {
      currentList = [option];
    } else {
      currentList
        ..remove(_noneOption)
        ..add(option);
    }

    _answers[questionId] = currentList;
    _mark(questionId, sourceTyped);
    _pruneHidden(questionId);
    _analysis = null;
    notifyListeners();
    _react(questionId, previous);
  }

  bool _stepForward() {
    if (_currentQuestionIndex < currentPhase.questions.length - 1) {
      _currentQuestionIndex++;
      return true;
    }
    if (_currentPhaseIndex < activePhases.length - 1) {
      _currentPhaseIndex++;
      _currentQuestionIndex = 0;
      return true;
    }
    return false;
  }

  bool _stepBack() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      return true;
    }
    if (_currentPhaseIndex > 0) {
      _currentPhaseIndex--;
      _currentQuestionIndex = currentPhase.questions.length - 1;
      return true;
    }
    return false;
  }

  /// Go back to the previous question or phase
  void previousQuestion(PageController pageController) {
    wave.ask();
    if (isOnAnalysis) {
      _analysisRun++;
      isAnalyzing = false;
      analysisError = null;
    }
    if (_stepBack()) {
      if (isOnAnalysis) _stepBack();
      _animateToCurrentPage(pageController);
    }
    notifyListeners();
  }

  /// Proceed to the next question or phase. Returns true once the whole
  /// flow is complete and the answers have been submitted successfully.
  Future<bool> nextQuestion(PageController pageController) async {
    if (!canContinue) return false;
    if (currentQuestion.id == AgePolicy.birthDateId &&
        AgePolicy.isMinor(_answers[AgePolicy.birthDateId])) {
      wave.dismiss();
      _isAgeBlocked = true;
      notifyListeners();
      return false;
    }
    final pushback = _pushbackFor(currentQuestion);
    if (pushback != null) {
      wave.dismiss();
      _pendingPushback = pushback;
      notifyListeners();
      return false;
    }
    final left = currentQuestion;
    if (_stepForward()) {
      if (_isFullScreen(currentQuestion)) {
        wave.ask();
      } else {
        wave.react(left, _answers);
      }
      _animateToCurrentPage(pageController);
      notifyListeners();
      if (isOnAnalysis) analyzeProfile(pageController);
      return false;
    }

    wave.ask();
    submitError = null;
    isSubmitting = true;
    notifyListeners();

    try {
      await _onboardingService.submitOnboardingAnswers(submission);
      return true;
    } on OnboardingException catch (e) {
      submitError = e.message;
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> analyzeProfile(PageController pageController) async {
    if (isAnalyzing) return;
    final run = ++_analysisRun;
    isAnalyzing = true;
    analysisError = null;
    notifyListeners();

    final minimumDisplay = Future<void>.delayed(AppMotion.profileAnalysis);
    try {
      final analysis =
          _analysis ??
          await _onboardingService.analyzeOnboardingAnswers(submission);
      await minimumDisplay;
      if (run != _analysisRun) return;
      _analysis = analysis;
      _targetEdits.clear();
      if (isOnAnalysis && _stepForward()) {
        _animateToCurrentPage(pageController);
      }
    } on OnboardingException catch (e) {
      await minimumDisplay;
      if (run != _analysisRun) return;
      analysisError = e.message;
    }
    isAnalyzing = false;
    notifyListeners();
  }

  /// Private helper to animate the page view smoothly
  void _animateToCurrentPage(PageController pageController) {
    if (pageController.hasClients) {
      // Calculate global page index across all active phases
      int globalIndex = 0;
      for (int i = 0; i < _currentPhaseIndex; i++) {
        globalIndex += activePhases[i].questions.length;
      }
      globalIndex += _currentQuestionIndex;

      pageController.animateToPage(
        globalIndex,
        duration: AppMotion.onboardingPageTurn,
        curve: AppMotion.onboardingPageTurnCurve,
      );
    }
  }

  bool get canContinue => !wave.isHolding && isAnswered(currentQuestion);

  bool isAnswered(OnboardingQuestion question) {
    if (question.isOptional) return true;
    if (question.inputType == InputType.multiQuestion) {
      if (question.subQuestions == null || question.subQuestions!.isEmpty) {
        return true;
      }
      return question.subQuestions!.every(isAnswered);
    }

    if (OnboardingData.takesOtherEntries(question.id) &&
        OnboardingData.picksOther(_answers, question.id) &&
        otherEntriesFor(question.id).isEmpty) {
      return false;
    }

    final answer = _answers[question.id];
    switch (question.inputType) {
      case InputType.text:
        return answer != null && answer.toString().trim().isNotEmpty;
      case InputType.multiSelect:
      case InputType.multiSelectPill:
        if (question.minSelections == 0) return true;
        return answer is List && answer.length >= question.minSelections;
      case InputType.inlineSlider:
        return answer != null; // Will be initialized by renderer if null
      case InputType.painAreas:
        return answer is Map && answer.isNotEmpty;
      case InputType.loading:
        return false;
      case InputType.summary:
        return _analysis != null;
      default:
        return answer != null; // Most others just need a non-null answer
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _analysisRun++;
    wave.removeListener(_onWaveChanged);
    wave.dispose();
    super.dispose();
  }
}

typedef HealthPrefillLoader = Future<HealthPrefill> Function();

class HealthPrefillRules {
  const HealthPrefillRules._();

  static const int minStepDays = 7;

  static String activityOf(double steps) {
    if (steps < 5000) return 'Sedentary';
    if (steps < 7500) return 'Lightly Active';
    if (steps < 10000) return 'Active';
    return 'Very Active';
  }

  static String recentBandOf(int days) {
    if (days <= 0) return OnboardingData.recentTrainingBands[0];
    if (days <= 4) return OnboardingData.recentTrainingBands[1];
    if (days <= 12) return OnboardingData.recentTrainingBands[2];
    return OnboardingData.recentTrainingBands[3];
  }
}
