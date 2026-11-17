import 'package:floww/core/workout/services/workout_level_rule.dart';
import 'package:flutter_test/flutter_test.dart';

WorkoutLevelVerdict _verdict(
  double adherence,
  double? reserve, {
  int weeksLeft = 0,
}) => WorkoutLevelRule.verdictOf(
  weeksLeft: weeksLeft,
  adherence: adherence,
  averageReserve: reserve,
);

void main() {
  group('WK-06 level-up: 80% of sessions over 4 weeks and avg RIR >= 1', () {
    test('rule constants match the client decision', () {
      expect(WorkoutLevelRule.reportWeeks, 4);
      expect(WorkoutLevelRule.readyAdherence, 0.8);
      expect(WorkoutLevelRule.minAverageReserve, 1);
    });

    test('ready only when both hold', () {
      expect(_verdict(0.8, 1), WorkoutLevelVerdict.ready);
      expect(_verdict(1, 2.5), WorkoutLevelVerdict.ready);
    });

    test('80% with avg RIR under 1 holds the level', () {
      expect(_verdict(0.9, 0.9), WorkoutLevelVerdict.holdLowReserve);
      expect(_verdict(0.8, 0), WorkoutLevelVerdict.holdLowReserve);
    });

    test('80% with no RIR logged asks for effort data, never ready', () {
      expect(_verdict(1, null), WorkoutLevelVerdict.needsEffortData);
    });

    test('under 80% is never ready, even with plenty of RIR', () {
      expect(_verdict(0.79, 3), WorkoutLevelVerdict.onTrack);
      expect(_verdict(0.6, 3), WorkoutLevelVerdict.onTrack);
      expect(_verdict(0.59, 3), WorkoutLevelVerdict.buildConsistency);
    });

    test('before 4 weeks on the plan there is no verdict yet', () {
      expect(_verdict(1, 3, weeksLeft: 1), WorkoutLevelVerdict.checkPending);
    });
  });
}
