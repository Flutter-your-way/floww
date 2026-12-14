import 'package:floww/core/calisthenics/data/generated/cal_gates_data.dart';
import 'package:floww/core/calisthenics/models/cal_gate.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';

class CalGateScore {
  const CalGateScore({required this.passed, required this.counted});

  final int passed;
  final int counted;

  int get needed => (counted * CalGatesData.passThreshold).ceil();

  bool get clears => counted > 0 && passed >= needed;
}

class CalAltGate {
  const CalAltGate({
    required this.id,
    required this.name,
    required this.shortName,
    required this.unit,
    required this.max,
    required this.minimum,
    required this.covers,
  });

  final String id;
  final String name;
  final String shortName;
  final String unit;
  final double max;
  final double minimum;
  final String covers;
}

class CalisthenicsPlacement {
  CalisthenicsPlacement._();

  static const String pushUps = 'cal_max_pushups';
  static const String dips = 'cal_max_dips';
  static const String pullUps = 'cal_max_pullups';
  static const String weightedPullUp = 'cal_test_weighted_pullup';
  static const String squats = 'cal_test_squats';
  static const String plank = 'cal_test_plank';
  static const String hollow = 'cal_test_hollow';
  static const String lSit = 'cal_test_lsit';
  static const String handstand = 'cal_test_handstand';
  static const String muscleUp = 'cal_test_muscle_up';

  static const List<CalAltGate> altGates = [
    CalAltGate(
      id: 'cal_alt_incline_pushups',
      name: 'Low-incline push-ups (bench ~40 cm)',
      shortName: 'Low-incline push-ups',
      unit: 'reps',
      max: 40,
      minimum: 10,
      covers: pushUps,
    ),
    CalAltGate(
      id: 'cal_alt_inverted_rows',
      name: 'Feet-flat inverted rows (table or low bar)',
      shortName: 'Inverted rows',
      unit: 'reps',
      max: 40,
      minimum: 10,
      covers: pullUps,
    ),
    CalAltGate(
      id: 'cal_alt_negative',
      name: 'Slowest negative pull-up',
      shortName: 'Negative pull-up',
      unit: 's',
      max: 30,
      minimum: 5,
      covers: pullUps,
    ),
  ];

  static const List<CalLevel> tierLevels = [
    CalLevel.bg,
    CalLevel.bi,
    CalLevel.ia,
    CalLevel.ad,
  ];

  static List<CalGate> get gates => CalGatesData.all;

  static List<CalGate> testsOfTier(CalLevel level) => [
    for (final gate in gates)
      if (gate.firstLevel == level) gate,
  ];

  static List<CalGate> gatesOf(CalLevel level) => [
    for (final gate in gates)
      if (gate.hasGate(level)) gate,
  ];

  static Map<String, double> resultsOf(Map<String, dynamic> answers) {
    final results = <String, double>{};
    for (final level in tierLevels) {
      if (!showsTier(level, results)) break;
      for (final gate in testsOfTier(level)) {
        if (answers[gate.id] case final num value) {
          results[gate.id] = value.toDouble();
        }
      }
      if (level == CalLevel.bg) {
        for (final alt in altGates) {
          if (answers[alt.id] case final num value) {
            results[alt.id] = value.toDouble();
          }
        }
      }
    }
    return results;
  }

  static bool altPasses(String gateId, Map<String, double> results) => [
    for (final alt in altGates)
      if (alt.covers == gateId && (results[alt.id] ?? 0) >= alt.minimum) alt,
  ].isNotEmpty;

  static bool passes(
    CalGate gate,
    CalLevel level,
    Map<String, double> results, {
    bool useAlt = false,
  }) {
    if (gate.passes(level, results[gate.id])) return true;
    return useAlt && level == CalLevel.bg && altPasses(gate.id, results);
  }

  static CalGateScore scoreOf(
    CalLevel level,
    Map<String, double> results, {
    bool useAlt = false,
  }) {
    final columns = gatesOf(level);
    var passed = 0;
    for (final gate in columns) {
      if (passes(gate, level, results, useAlt: useAlt)) passed++;
    }
    return CalGateScore(passed: passed, counted: columns.length);
  }

  static bool clears(
    CalLevel level,
    Map<String, double> results, {
    bool useAlt = false,
  }) => level == CalLevel.ub || scoreOf(level, results, useAlt: useAlt).clears;

  static CalLevel levelFor(Map<String, double> results, {bool useAlt = false}) {
    for (final level in tierLevels.reversed) {
      if (clears(level, results, useAlt: useAlt)) return level;
    }
    return CalLevel.ub;
  }

  static bool showsTier(CalLevel tier, Map<String, double> results) {
    final previous = tier.previous;
    return previous == null || clears(previous, results, useAlt: true);
  }

  static CalGate? gateById(String id) {
    for (final gate in gates) {
      if (gate.id == id) return gate;
    }
    return null;
  }

  static bool showsAltTests(Map<String, double> results) => [
    pushUps,
    pullUps,
  ].any((id) => gateById(id)?.passes(CalLevel.bg, results[id]) != true);

  static const Set<String> selfReportIds = {pushUps, pullUps, dips};
  static const String recentTrainingId = 'recent_training';
  static const String noRecentTraining = '0 days';

  static CalLevel provisionalLevelOf(Map<String, dynamic> answers) {
    final push = answers[pushUps];
    final pull = answers[pullUps];
    var level = CalLevel.ub;
    final pushGate = gateById(pushUps);
    final pullGate = gateById(pullUps);
    for (final tier in tierLevels) {
      final clears =
          push is num &&
          pull is num &&
          (pushGate?.passes(tier, push.toDouble()) ?? false) &&
          (pullGate?.passes(tier, pull.toDouble()) ?? false);
      if (clears) level = tier;
    }
    if (answers[recentTrainingId] == noRecentTraining) {
      level = level.previous ?? CalLevel.ub;
    }
    return level;
  }

  static bool isTested(CalisthenicsProfile profile) =>
      profile.state.retest.isNotEmpty ||
      profile.results.keys.any((id) => !selfReportIds.contains(id));

  static bool needsPlacement(CalisthenicsProfile profile) =>
      !isTested(profile) && profile.provisionalLevel != null;

  static CalLevel levelOfProfile(CalisthenicsProfile profile) {
    final provisional = profile.provisionalLevel;
    if (!isTested(profile) && provisional != null) return provisional;
    return levelFor(profile.latestResults, useAlt: profile.usesAltGates);
  }

  static List<CalLevel> placementLevels(CalisthenicsProfile profile) {
    final provisional = levelOfProfile(profile);
    return [if (provisional != CalLevel.ub) provisional, ?provisional.next];
  }

  static List<CalLevel> allowedStarts(CalLevel placed) => [
    placed,
    ?placed.previous,
  ];

  static CalProgram programFor(CalLevel level) =>
      CalisthenicsLibrary.startProgramOf(level);

  static CalProgram programOfProfile(CalisthenicsProfile profile) =>
      programFor(levelOfProfile(profile));

  static List<String> missedGates(
    CalLevel level,
    Map<String, double> results, {
    bool useAlt = false,
  }) => [
    for (final gate in gatesOf(level))
      if (!passes(gate, level, results, useAlt: useAlt)) gate.id,
  ];
}
