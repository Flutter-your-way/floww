import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/onboarding/services/onboarding_rules.dart';
import 'package:floww/core/workout/services/training_rules.dart';

enum GymGateKind { months, reps, seconds, ratio }

class GymGate {
  const GymGate({
    required this.id,
    required this.title,
    required this.kind,
    required this.male,
    required this.female,
  });

  final String id;
  final String title;
  final GymGateKind kind;
  final Map<CalLevel, double> male;
  final Map<CalLevel, double> female;

  double? targetFor(CalLevel level, {required bool isFemale}) =>
      (isFemale ? female : male)[level];

  bool get isLift => kind == GymGateKind.ratio;
}

class GymLiftResult {
  const GymLiftResult({
    required this.loadKg,
    required this.reps,
    this.rpe,
    this.trainedRecently = true,
  });

  final double loadKg;
  final int reps;
  final double? rpe;
  final bool trainedRecently;

  double? get e1rm =>
      trainedRecently ? TrainingRules.e1rmOf(loadKg, reps, rpe: rpe) : null;
}

class GymPlacementInput {
  const GymPlacementInput({
    required this.isFemale,
    this.bodyweightKg,
    this.months = 0,
    this.values = const {},
    this.lifts = const {},
  });

  final bool isFemale;
  final double? bodyweightKg;
  final int months;
  final Map<String, double> values;
  final Map<String, GymLiftResult> lifts;
}

class GymPlacementResult {
  const GymPlacementResult({
    required this.level,
    required this.cleared,
    required this.missed,
  });

  final CalLevel level;
  final Map<CalLevel, List<String>> cleared;
  final Map<CalLevel, List<String>> missed;
}

class GymPlacement {
  GymPlacement._();

  static const String history = 'history';
  static const String pushUps = 'pushups';
  static const String squats = 'squats';
  static const String plank = 'plank';
  static const String hang = 'hang';
  static const String squat = 'squat_e1rm';
  static const String bench = 'bench_e1rm';
  static const String deadlift = 'deadlift_e1rm';
  static const String overhead = 'ohp_e1rm';
  static const String pullUps = 'pullups';

  static const List<CalLevel> gatedLevels = [
    CalLevel.bg,
    CalLevel.bi,
    CalLevel.ia,
    CalLevel.ad,
  ];

  static const List<GymGate> gates = [
    GymGate(
      id: history,
      title: 'Training history (2+ days a week)',
      kind: GymGateKind.months,
      male: {CalLevel.bg: 2, CalLevel.bi: 6, CalLevel.ia: 18, CalLevel.ad: 36},
      female: {
        CalLevel.bg: 2,
        CalLevel.bi: 6,
        CalLevel.ia: 18,
        CalLevel.ad: 36,
      },
    ),
    GymGate(
      id: pushUps,
      title: 'Strict push-ups',
      kind: GymGateKind.reps,
      male: {
        CalLevel.bg: 10,
        CalLevel.bi: 15,
        CalLevel.ia: 25,
        CalLevel.ad: 35,
      },
      female: {
        CalLevel.bg: 3,
        CalLevel.bi: 8,
        CalLevel.ia: 15,
        CalLevel.ad: 20,
      },
    ),
    GymGate(
      id: squats,
      title: 'Bodyweight squats',
      kind: GymGateKind.reps,
      male: {CalLevel.bg: 20},
      female: {CalLevel.bg: 20},
    ),
    GymGate(
      id: plank,
      title: 'Forearm plank',
      kind: GymGateKind.seconds,
      male: {CalLevel.bg: 30, CalLevel.bi: 60, CalLevel.ia: 90},
      female: {CalLevel.bg: 30, CalLevel.bi: 60, CalLevel.ia: 90},
    ),
    GymGate(
      id: hang,
      title: 'Dead hang',
      kind: GymGateKind.seconds,
      male: {CalLevel.bg: 20, CalLevel.bi: 30},
      female: {CalLevel.bg: 20, CalLevel.bi: 30},
    ),
    GymGate(
      id: squat,
      title: 'Back squat e1RM',
      kind: GymGateKind.ratio,
      male: {CalLevel.bi: 0.75, CalLevel.ia: 1.25, CalLevel.ad: 1.75},
      female: {CalLevel.bi: 0.6, CalLevel.ia: 1.0, CalLevel.ad: 1.25},
    ),
    GymGate(
      id: bench,
      title: 'Bench press e1RM',
      kind: GymGateKind.ratio,
      male: {CalLevel.bi: 0.6, CalLevel.ia: 1.0, CalLevel.ad: 1.25},
      female: {CalLevel.bi: 0.4, CalLevel.ia: 0.6, CalLevel.ad: 0.8},
    ),
    GymGate(
      id: deadlift,
      title: 'Deadlift e1RM',
      kind: GymGateKind.ratio,
      male: {CalLevel.bi: 1.0, CalLevel.ia: 1.5, CalLevel.ad: 2.0},
      female: {CalLevel.bi: 0.8, CalLevel.ia: 1.2, CalLevel.ad: 1.5},
    ),
    GymGate(
      id: overhead,
      title: 'Overhead press e1RM',
      kind: GymGateKind.ratio,
      male: {CalLevel.ia: 0.6, CalLevel.ad: 0.75},
      female: {CalLevel.ia: 0.4, CalLevel.ad: 0.5},
    ),
    GymGate(
      id: pullUps,
      title: 'Strict pull-ups',
      kind: GymGateKind.reps,
      male: {CalLevel.bi: 1, CalLevel.ia: 5, CalLevel.ad: 10},
      female: {CalLevel.ia: 1, CalLevel.ad: 5},
    ),
  ];

  static CalLevel provisionalLevelOf(Map<String, dynamic> answers) =>
      OnboardingRules.gymProvisionalLevel(answers);

  static List<CalLevel> testLevelsFor(CalLevel provisional) => [
    if (provisional != CalLevel.ub) provisional,
    ?provisional.next,
  ];

  static List<GymGate> gatesFor(CalLevel level, {required bool isFemale}) => [
    for (final gate in gates)
      if (gate.targetFor(level, isFemale: isFemale) != null) gate,
  ];

  static double? valueOf(GymGate gate, GymPlacementInput input) {
    switch (gate.kind) {
      case GymGateKind.months:
        return input.months.toDouble();
      case GymGateKind.ratio:
        final weight = input.bodyweightKg;
        final e1rm = input.lifts[gate.id]?.e1rm;
        if (weight == null || weight <= 0 || e1rm == null) return null;
        return e1rm / weight;
      case GymGateKind.reps:
      case GymGateKind.seconds:
        return input.values[gate.id];
    }
  }

  static bool clears(GymGate gate, CalLevel level, GymPlacementInput input) {
    final target = gate.targetFor(level, isFemale: input.isFemale);
    final value = valueOf(gate, input);
    if (target == null) return true;
    return value != null && value >= target - 1e-9;
  }

  static GymPlacementResult place(GymPlacementInput input) {
    var level = CalLevel.ub;
    final cleared = <CalLevel, List<String>>{};
    final missed = <CalLevel, List<String>>{};
    for (final candidate in gatedLevels) {
      final levelGates = gatesFor(candidate, isFemale: input.isFemale);
      final passed = [
        for (final gate in levelGates)
          if (clears(gate, candidate, input)) gate.id,
      ];
      cleared[candidate] = passed;
      missed[candidate] = [
        for (final gate in levelGates)
          if (!passed.contains(gate.id)) gate.id,
      ];
      if (!TrainingRules.passesGates(passed.length, levelGates.length)) break;
      level = candidate;
    }
    return GymPlacementResult(level: level, cleared: cleared, missed: missed);
  }

  static CalLevel overrideDown(CalLevel placed, CalLevel chosen) =>
      chosen.order == placed.order - 1 ? chosen : placed;

  static bool readyForNext(CalLevel next, GymPlacementInput input) {
    final levelGates = gatesFor(next, isFemale: input.isFemale);
    final passed = levelGates.where((gate) => clears(gate, next, input)).length;
    return TrainingRules.passesGates(passed, levelGates.length);
  }
}
