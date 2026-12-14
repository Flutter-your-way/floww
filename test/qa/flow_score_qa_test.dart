import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/progress/services/flow_streak.dart';
import 'package:flutter_test/flutter_test.dart';

final _date = DateTime(2026, 11, 15);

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
