import 'dart:convert';
import 'dart:io';

import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/progress/services/flow_readiness_calculator.dart';
import 'package:floww/core/progress/services/flow_score_calculator.dart';
import 'package:floww/core/progress/services/flow_streak.dart';
import 'package:flutter_test/flutter_test.dart';

final _date = DateTime(2026, 11, 15);

WorkoutCredit _credit(double ratio, bool rest) {
  final session = ratio == 0
      ? WorkoutCredit.none
      : WorkoutCredit(
          creditedSets: ratio * 20,
          plannedSets: 20,
          loggedSets: (ratio * 20).round(),
          sessionRatio: ratio,
        );
  return rest ? session + WorkoutCredit.restDay : session;
}

DailyFlowEntry _day(DateTime date, {bool active = true, bool rest = false}) =>
    DailyFlowEntry(
      date: date,
      score: active ? 50 : 0,
      workoutScore: active ? 50 : 0,
      habitScore: 0,
      nutritionScore: 0,
      isActive: active,
      isRestDay: rest,
    );

Map<String, DailyFlowEntry> _flow(List<DailyFlowEntry> days) => {
  for (final day in days) AppDateUtils.dateKey(day.date): day,
};

DateTime _ago(int days) => AppDateUtils.addDays(_date, -days);

void main() {
  const calculator = FlowScoreCalculator();
  const readiness = FlowReadinessCalculator();
  final parity =
      jsonDecode(File('test/fixtures/flow_parity.json').readAsStringSync())
          as Map<String, dynamic>;

  group('FLOW-01 Flow Score weights', () {
    test('weights add up to 100', () {
      expect(
        FlowScoreCalculator.workoutPoints +
            FlowScoreCalculator.nutritionPoints +
            FlowScoreCalculator.habitPoints +
            FlowScoreCalculator.recoveryPoints,
        100,
      );
    });

    test('a perfect day scores 100', () {
      final entry = calculator.scoreOf(
        FlowScoreInputs(
          date: _date,
          workout: _credit(1, false),
          habitCompletion: 1,
          mealCount: 3,
          waterMl: 2500,
          readinessScore: 100,
        ),
      );
      expect(entry.score, 100);
      expect(entry.isActive, isTrue);
    });

    test('an empty day scores 0 and is inactive', () {
      final entry = calculator.scoreOf(
        FlowScoreInputs(
          date: _date,
          workout: WorkoutCredit.none,
          habitCompletion: 1,
          mealCount: 0,
          waterMl: 0,
        ),
      );
      expect(entry.score, 0);
      expect(entry.habitScore, 0);
      expect(entry.isActive, isFalse);
    });

    test('overshooting every input never exceeds 100', () {
      final entry = calculator.scoreOf(
        FlowScoreInputs(
          date: _date,
          workout: _credit(3, true),
          habitCompletion: 4,
          mealCount: 12,
          waterMl: 9000,
          readinessScore: 100,
        ),
      );
      expect(entry.score, 100);
      expect(entry.workoutScore, 100);
    });

    test('non-finite workout ratio scores 0 instead of crashing', () {
      expect(
        FlowScoreCalculator.workoutPercentOf(
          const WorkoutCredit(
            creditedSets: 0,
            plannedSets: 0,
            loggedSets: 0,
            sessionRatio: double.nan,
          ),
        ),
        0,
      );
    });

    test('rest day gives full workout credit', () {
      final entry = calculator.scoreOf(
        FlowScoreInputs(
          date: _date,
          workout: WorkoutCredit.restDay,
          habitCompletion: 0,
          mealCount: 0,
          waterMl: 0,
        ),
      );
      expect(entry.workoutScore, 100);
      expect(entry.isRestDay, isTrue);
    });

    test('logged sets without a plan count against 20 target sets', () {
      final credit = WorkoutCredit.session(
        creditedSets: 0,
        plannedSets: 0,
        loggedSets: 10,
      );
      expect(credit.sessionRatio, 0.5);
      expect(FlowScoreCalculator.workoutPercentOf(credit), 50);
    });
  });

  group('FLOW-02 client matches backend flowEntryOf', () {
    final cases = (parity['flow'] as List).cast<Map<String, dynamic>>();
    test('${cases.length} generated input combinations match', () {
      final mismatches = <String>[];
      for (final item in cases) {
        final input = item['in'] as Map<String, dynamic>;
        final expected = item['out'] as Map<String, dynamic>;
        final entry = calculator.scoreOf(
          FlowScoreInputs(
            date: _date,
            workout: _credit(
              (input['ratio'] as num).toDouble(),
              input['rest'] as bool,
            ),
            habitCompletion: (input['habit'] as num).toDouble(),
            habitEngaged: input['engaged'] as bool,
            mealCount: input['meals'] as int,
            waterMl: (input['water'] as num).toDouble(),
            readinessScore: input['readiness'] as int,
          ),
        );
        final actual = {
          'score': entry.score,
          'workoutScore': entry.workoutScore,
          'habitScore': entry.habitScore,
          'nutritionScore': entry.nutritionScore,
          'readinessScore': entry.readinessScore,
          'isActive': entry.isActive,
          'isRestDay': entry.isRestDay,
        };
        for (final key in actual.keys) {
          if (actual[key] != expected[key]) {
            mismatches.add(
              '$input $key client=${actual[key]} '
              'backend=${expected[key]}',
            );
          }
        }
      }
      expect(mismatches, isEmpty, reason: mismatches.take(5).join('\n'));
    });
  });

  group('FLOW-03 readiness matches backend', () {
    final cases = (parity['readiness'] as List).cast<Map<String, dynamic>>();

    int clientOf(Map<String, dynamic> input) => readiness.readinessOf(
      baseline: input['base'] as int,
      sleepMinutes: input['sleep'] as int,
      hrvMs: (input['hrv'] as num).toDouble(),
      sleepTargetHours: (input['target'] as num).toDouble(),
    );

    test('matches for every set sleep target', () {
      final mismatches = [
        for (final item in cases)
          if ((item['in']['target'] as num) > 0 &&
              clientOf(item['in']) != item['out'])
            '${item['in']} client=${clientOf(item['in'])} '
                'backend=${item['out']}',
      ];
      expect(mismatches, isEmpty, reason: mismatches.take(5).join('\n'));
    });

    test('matches when the stored sleep target is 0', () {
      final mismatches = [
        for (final item in cases)
          if ((item['in']['target'] as num) == 0 &&
              clientOf(item['in']) != item['out'])
            '${item['in']} client=${clientOf(item['in'])} '
                'backend=${item['out']}',
      ];
      expect(mismatches, isEmpty, reason: mismatches.take(5).join('\n'));
    });

    test('baseline is used only when there is no health data', () {
      expect(readiness.readinessOf(baseline: 64), 64);
      expect(readiness.readinessOf(baseline: 140), 100);
      expect(readiness.readinessOf(baseline: 64, sleepMinutes: 480), 100);
    });
  });

  group('FLOW-04 streaks', () {
    test('today not logged yet does not break the streak', () {
      final flow = _flow([_day(_ago(1)), _day(_ago(2)), _day(_ago(3))]);
      expect(FlowStreak.currentOf(flow, _date), 3);
    });

    test('today logged extends the streak', () {
      final flow = _flow([_day(_date), _day(_ago(1)), _day(_ago(2))]);
      expect(FlowStreak.currentOf(flow, _date), 3);
    });

    test('a gap day resets the current streak', () {
      final flow = _flow([_day(_date), _day(_ago(2)), _day(_ago(3))]);
      expect(FlowStreak.currentOf(flow, _date), 1);
    });

    test('a rest day bridges but does not count', () {
      final flow = _flow([
        _day(_date),
        _day(_ago(1), active: false, rest: true),
        _day(_ago(2)),
      ]);
      expect(FlowStreak.currentOf(flow, _date), 2);
      expect(FlowStreak.longestOf(flow), 2);
    });

    test('an inactive recorded day breaks the streak', () {
      final flow = _flow([
        _day(_date),
        _day(_ago(1), active: false),
        _day(_ago(2)),
      ]);
      expect(FlowStreak.currentOf(flow, _date), 1);
    });

    test('longest picks the longest run across gaps', () {
      final flow = _flow([
        _day(_ago(1)),
        for (var i = 5; i <= 9; i++) _day(_ago(i)),
        _day(_ago(12)),
      ]);
      expect(FlowStreak.longestOf(flow), 5);
    });

    test('empty history gives 0', () {
      expect(FlowStreak.currentOf({}, _date), 0);
      expect(FlowStreak.longestOf({}), 0);
    });
  });
}
