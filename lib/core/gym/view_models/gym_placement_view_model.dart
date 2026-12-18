import 'package:flutter/foundation.dart';

import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/gym/data/gym_screen_copy.dart';
import 'package:floww/core/gym/models/gym_placement_record.dart';
import 'package:floww/core/gym/models/gym_placement_view_data.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_pathways.dart';
import 'package:floww/core/gym/services/gym_placement.dart';
import 'package:floww/core/gym/services/gym_profile_builder.dart';
import 'package:floww/core/gym/services/gym_profile_service.dart';
import 'package:floww/core/gym/services/gym_screening.dart';
import 'package:floww/core/gym/services/gym_state_service.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';
import 'package:floww/core/workout/services/training_rules.dart';
import 'package:floww/core/workout/services/workout_plan_build_service.dart';

class GymPlacementOutcome {
  const GymPlacementOutcome({required this.level, required this.rebuilt});

  final CalLevel level;
  final bool rebuilt;
}

class GymPlacementViewModel extends ChangeNotifier {
  GymPlacementViewModel({
    OnboardingAnswersService? answersService,
    GymStateService? stateService,
    WorkoutPlanBuildService? buildService,
  }) : _answersService = answersService ?? OnboardingAnswersService(),
       _stateService = stateService ?? GymStateService(),
       _buildService = buildService ?? WorkoutPlanBuildService();

  static const Map<String, String> _onboardingLifts = {
    GymPlacement.squat: 'lift_squat',
    GymPlacement.bench: 'lift_bench',
    GymPlacement.deadlift: 'lift_deadlift',
    GymPlacement.overhead: 'lift_ohp',
  };

  static const Map<GymGateKind, String> _units = {
    GymGateKind.months: 'months',
    GymGateKind.reps: 'reps',
    GymGateKind.seconds: 's',
  };

  static const Map<GymGateKind, double> _maxima = {
    GymGateKind.months: 120,
    GymGateKind.reps: 80,
    GymGateKind.seconds: 240,
  };

  static const double maxLoadKg = 300;
  static const double loadStepKg = 2.5;
  static const int defaultReps = 5;

  final OnboardingAnswersService _answersService;
  final GymStateService _stateService;
  final WorkoutPlanBuildService _buildService;

  GymProfile _profile = GymProfile.standard;
  GymPlacementRecord _record = GymPlacementRecord.empty;
  CalLevel _startLevel = CalLevel.ub;
  final Map<String, double> _values = {};
  final Map<String, GymLiftResult> _lifts = {};
  final Map<GymScreen, bool> _screens = {};
  bool _startLower = false;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _disposed = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  bool get isRetest => _record.isTested;

  CalLevel get provisionalLevel => _startLevel;

  String get title => 'Placement & calibration';

  String get intro =>
      'Day 1 checks your body, then tests your level and the one above. '
      'Stop at form break, never at failure. A joint that hurts means '
      '"not yet". You can split the tests over your first 2 sessions.';

  String get screensTitle => 'Body check';

  String get screensNote =>
      'Coaching guidance, not medical advice. A passed level test never '
      'overrides a failed body check: its lifts are swapped until it passes.';

  String get gatesTitle => 'Level tests';

  String get liftsTitle => 'Strength tests';

  String get liftsNote =>
      'Count only lifts you trained in the last 4 weeks: one set of 3–8 '
      'reps at RPE 8+ (about 2 reps left). The rest count as "not yet". '
      'Never test a true 1-rep max.';

  String? get bloodPressureNote => _profile.holdsMaxEfforts
      ? 'Blood pressure: stop every test at RPE 8, about 2 reps or 5 s '
            'before you would fail, and count that result. Breathe through '
            'every rep.'
      : null;

  String? get bodyweightNote => _profile.bodyweightKg == null
      ? 'Add your bodyweight in your profile so strength tests can count.'
      : null;

  String get lowerLabel => 'Start one level lower';

  String get lowerNote =>
      'Optional. You can start one level below your result, never above.';

  bool get canStartLower => _placed.level.previous != null;

  bool get startLower => _startLower && canStartLower;

  String get rebuildNote =>
      'If your level changes, WAVE rebuilds your plan from today.';

  String get saveLabel => isRetest ? 'Save my retest' : 'Save and start';

  Future<void> load() async {
    try {
      final answers = await _answersService.loadAnswers();
      _record = await _stateService.load();
      _profile = GymProfileService.merge(
        GymProfileBuilder.profileOf(answers),
        _record,
      );
      _startLevel = _profile.level;
      _prefill(answers);
      _errorMessage = null;
    } on OnboardingAnswersException catch (error) {
      _errorMessage = error.message;
    }
    _isLoading = false;
    _notify();
  }

  void _prefill(Map<String, dynamic> answers) {
    _values.addAll(_record.values);
    _lifts.addAll(_record.lifts);
    _screens.addAll(_record.screens);
    if (_record.isTested) return;
    _values[GymPlacement.history] = OnboardingData.historyMonthsOf(
      answers[OnboardingData.trainingHistoryId],
    ).toDouble();
    if (answers[OnboardingData.gymPushupsId] case final num pushUps) {
      _values[GymPlacement.pushUps] = pushUps.toDouble();
    }
    final reps = answers[OnboardingData.liftRepsId];
    for (final entry in _onboardingLifts.entries) {
      if (answers[entry.value] case final num load when load > 0) {
        _lifts[entry.key] = GymLiftResult(
          loadKg: load.toDouble(),
          reps: reps is num ? reps.round() : defaultReps,
          rpe: GymPlacementRecord.testRpe,
        );
      }
    }
  }

  CalLevel get _topTestLevel {
    final levels = GymPlacement.testLevelsFor(_startLevel);
    return levels.isEmpty ? CalLevel.bg : levels.last;
  }

  List<GymGate> get _gates {
    final top = _topTestLevel.order;
    return [
      for (final gate in GymPlacement.gates)
        if (GymPlacement.gatedLevels.any(
          (level) =>
              level.order <= top &&
              gate.targetFor(level, isFemale: _profile.isFemale) != null,
        ))
          gate,
    ];
  }

  double _targetOf(GymGate gate) {
    final female = _profile.isFemale;
    for (final level in GymPlacement.testLevelsFor(_startLevel)) {
      final target = gate.targetFor(level, isFemale: female);
      if (target != null) return target;
    }
    double? lower;
    for (final level in GymPlacement.gatedLevels) {
      if (level.order > _topTestLevel.order) break;
      lower = gate.targetFor(level, isFemale: female) ?? lower;
    }
    return lower ?? 0;
  }

  List<CalGateInputItem> get gates => [
    for (final gate in _gates)
      if (!gate.isLift)
        CalGateInputItem(
          id: gate.id,
          name: gate.title,
          unit: _units[gate.kind]!,
          max: _maxima[gate.kind]!,
          gate: _targetOf(gate),
          value: _values[gate.id] ?? 0,
        ),
  ];

  List<GymLiftInputItem> get lifts => [
    for (final gate in _gates)
      if (gate.isLift) _liftItemOf(gate),
  ];

  GymLiftInputItem _liftItemOf(GymGate gate) {
    final lift = _lifts[gate.id];
    final weight = _profile.bodyweightKg;
    final ratio = _targetOf(gate);
    final recent = lift?.trainedRecently ?? false;
    final e1rm = lift?.e1rm;
    final target = weight == null
        ? '${_number(ratio)} × bodyweight'
        : '${_number(ratio * weight)} kg (${_number(ratio)} × bodyweight)';
    return GymLiftInputItem(
      id: gate.id,
      name: gate.title.replaceAll(' e1RM', ''),
      loadKg: lift?.loadKg ?? 0,
      reps: lift?.reps ?? defaultReps,
      trainedRecently: recent,
      targetLabel: 'Target e1RM $target',
      resultLabel: !recent
          ? 'Not trained lately · counts as not yet'
          : e1rm == null
          ? 'Not tested · counts as not yet'
          : 'Your e1RM ${_number(e1rm)} kg',
      passes: weight != null && e1rm != null && e1rm / weight >= ratio - 1e-9,
      maxLoadKg: maxLoadKg,
    );
  }

  static String _number(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(
          value * 10 == (value * 10).roundToDouble() ? 1 : 2,
        );

  GymProgram get _startProgram => GymPathways.programFor(
    _startLevel,
    _profile.trainingDays,
    split: _profile.split,
  );

  List<CalScreenItem> get screens {
    final needed = GymScreening.placementScreensOf(_startProgram, _profile);
    return [
      for (final copy in GymScreenCopy.all)
        if (needed.contains(copy.screen))
          CalScreenItem(
            id: copy.screen.name,
            title: copy.title,
            how: copy.how,
            pass: copy.pass,
            onFail: copy.onFail,
            locks: copy.locks,
            retest: GymScreenCopy.retest,
            passed: _screens[copy.screen],
            isDue: false,
          ),
    ];
  }

  void setScreen(String id, bool passed) {
    for (final screen in GymScreen.values) {
      if (screen.name == id) _screens[screen] = passed;
    }
    _notify();
  }

  void setGate(String id, double value) {
    _values[id] = value;
    _notify();
  }

  void adjustLoad(String id, int steps) {
    final current = _lifts[id];
    final load = ((current?.loadKg ?? 0) + steps * loadStepKg).clamp(
      0,
      maxLoadKg,
    );
    _lifts[id] = GymLiftResult(
      loadKg: load.toDouble(),
      reps: current?.reps ?? defaultReps,
      rpe: GymPlacementRecord.testRpe,
      trainedRecently: current?.trainedRecently ?? true,
    );
    _notify();
  }

  void adjustReps(String id, int delta) {
    final current = _lifts[id];
    final reps = ((current?.reps ?? defaultReps) + delta).clamp(
      GymLiftLimits.minReps,
      GymLiftLimits.maxReps,
    );
    _lifts[id] = GymLiftResult(
      loadKg: current?.loadKg ?? 0,
      reps: reps,
      rpe: GymPlacementRecord.testRpe,
      trainedRecently: current?.trainedRecently ?? true,
    );
    _notify();
  }

  void setTrainedRecently(String id, bool value) {
    final current = _lifts[id];
    _lifts[id] = GymLiftResult(
      loadKg: current?.loadKg ?? 0,
      reps: current?.reps ?? defaultReps,
      rpe: GymPlacementRecord.testRpe,
      trainedRecently: value,
    );
    _notify();
  }

  void setStartLower(bool value) {
    _startLower = value;
    _notify();
  }

  GymPlacementInput get _input => GymPlacementInput(
    isFemale: _profile.isFemale,
    bodyweightKg: _profile.bodyweightKg,
    months: (_values[GymPlacement.history] ?? 0).round(),
    values: _values,
    lifts: _lifts,
  );

  GymPlacementResult get _placed => GymPlacement.place(_input);

  CalLevel get resultLevel {
    final placed = _placed.level;
    final lower = placed.previous;
    return startLower && lower != null
        ? GymPlacement.overrideDown(placed, lower)
        : placed;
  }

  GymPlacementSummary get summary {
    final placed = _placed;
    final level = resultLevel;
    final program = GymPathways.programFor(
      level,
      _profile.trainingDays,
      split: _profile.split,
    );
    final next = level.next;
    final nextGates = next == null
        ? null
        : GymPlacement.gatesFor(next, isFemale: _profile.isFemale);
    final cleared = next == null ? 0 : placed.cleared[next]?.length ?? 0;
    final hasNext = next != null && nextGates != null && nextGates.isNotEmpty;
    final neededPercent = (TrainingRules.gatePassShare * 100).round();
    return GymPlacementSummary(
      level: level.title,
      program: program.name,
      detail: hasNext
          ? '${next.title}: $cleared of ${nextGates.length} tests passed, '
                '$neededPercent% needed.'
          : 'You cleared every level. Retests run in deload weeks.',
      nextTitle: hasNext ? 'Next: ${next.title}' : null,
      progressLabel: hasNext
          ? '$cleared of ${nextGates.length} tests · $neededPercent% needed'
          : null,
      progress: hasNext ? cleared / nextGates.length : null,
    );
  }

  bool get canSave =>
      !_isSaving && screens.every((screen) => screen.passed != null);

  String get screensPending => 'Answer every body check to save.';

  Future<GymPlacementOutcome?> save() async {
    if (!canSave) return null;
    _isSaving = true;
    _errorMessage = null;
    _notify();
    final level = resultLevel;
    try {
      await _stateService.save(
        GymPlacementRecord(
          level: level,
          testedOn: DateTime.now(),
          values: Map.of(_values),
          lifts: Map.of(_lifts),
          screens: Map.of(_screens),
        ),
      );
      await _answersService.saveGymTestedLevel(level.code);
      final rebuilt = level != _startLevel;
      if (rebuilt) {
        await _buildService.build();
      }
      return GymPlacementOutcome(level: level, rebuilt: rebuilt);
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
      return null;
    } on OnboardingAnswersException catch (error) {
      _errorMessage = error.message;
      return null;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class GymLiftLimits {
  GymLiftLimits._();

  static const int minReps = 3;
  static const int maxReps = 8;
}
