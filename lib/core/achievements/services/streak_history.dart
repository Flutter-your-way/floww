import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/achievements/models/streak_day.dart';
import 'package:floww/core/achievements/models/streak_day_detail.dart';
import 'package:floww/core/achievements/models/streak_day_status.dart';
import 'package:floww/core/achievements/models/streak_month_stat.dart';
import 'package:floww/core/achievements/models/streak_period_stats.dart';
import 'package:floww/core/progress/services/flow_streak.dart';

class StreakHistory {
  StreakHistory({
    required this.flow,
    required DateTime today,
    required DateTime joinedAt,
  }) : today = AppDateUtils.dateOnly(today),
       joinedAt = AppDateUtils.dateOnly(joinedAt);

  static const int completedFloor = 70;

  final Map<String, DailyFlowEntry> flow;
  final DateTime today;
  final DateTime joinedAt;

  DailyFlowEntry? _entryOn(DateTime date) => flow[AppDateUtils.dateKey(date)];

  bool isTracked(DateTime date) =>
      !date.isAfter(today) && !date.isBefore(joinedAt);

  StreakDayStatus statusOf(DateTime date) {
    if (!isTracked(date)) return StreakDayStatus.upcoming;
    final score = _entryOn(date)?.score ?? 0;
    if (score >= completedFloor) return StreakDayStatus.completed;
    if (score > 0) return StreakDayStatus.partial;
    return StreakDayStatus.missed;
  }

  StreakDay dayOf(DateTime date) {
    final day = AppDateUtils.dateOnly(date);
    return StreakDay(
      label: AppDateUtils.shortWeekday(day).substring(0, 1),
      status: statusOf(day),
      date: day,
      score: isTracked(day) ? _entryOn(day)?.score ?? 0 : 0,
    );
  }

  List<StreakDay> daysFrom(DateTime start, int count) => [
    for (var index = 0; index < count; index++)
      dayOf(AppDateUtils.addDays(start, index)),
  ];

  List<StreakDay> weekOf(DateTime date) =>
      daysFrom(AppDateUtils.startOfWeek(date), DateTime.daysPerWeek);

  List<StreakDay> monthOf(DateTime date) =>
      daysFrom(DateTime(date.year, date.month), daysInMonth(date));

  List<StreakDay> recentDaysEndingOn(DateTime date, int count) => [
    for (var index = 0; index < count; index++)
      dayOf(AppDateUtils.addDays(date, -index)),
  ].where((day) => day.status != StreakDayStatus.upcoming).toList();

  StreakDayDetail detailOf(DateTime date) {
    final day = AppDateUtils.dateOnly(date);
    final entry = isTracked(day) ? _entryOn(day) : null;
    return StreakDayDetail(
      date: day,
      status: statusOf(day),
      score: entry?.score ?? 0,
      workoutScore: entry?.workoutScore ?? 0,
      habitScore: entry?.habitScore ?? 0,
      nutritionScore: entry?.nutritionScore ?? 0,
      isRestDay: entry?.isRestDay ?? false,
      streakDays: isTracked(day) ? FlowStreak.currentOf(flow, day) : 0,
    );
  }

  StreakPeriodStats weekStatsOf(DateTime date) {
    final start = AppDateUtils.startOfWeek(date);
    return statsBetween(start, AppDateUtils.endOfWeek(date));
  }

  StreakPeriodStats monthStatsOf(DateTime date) => statsBetween(
    DateTime(date.year, date.month),
    DateTime(date.year, date.month, daysInMonth(date)),
  );

  StreakPeriodStats yearStatsOf(DateTime date) =>
      statsBetween(DateTime(date.year), DateTime(date.year, 12, 31));

  List<StreakMonthStat> monthsOf(DateTime date) => [
    for (var month = 1; month <= 12; month++)
      StreakMonthStat(
        month: DateTime(date.year, month),
        stats: monthStatsOf(DateTime(date.year, month)),
      ),
  ];

  StreakPeriodStats statsBetween(DateTime start, DateTime end) {
    final from = start.isBefore(joinedAt) ? joinedAt : start;
    final to = end.isAfter(today) ? today : end;
    if (from.isAfter(to)) return StreakPeriodStats.empty;

    var tracked = 0;
    var completed = 0;
    var partial = 0;
    var missed = 0;
    var scoreTotal = 0;
    final window = <String, DailyFlowEntry>{};

    for (
      var cursor = from;
      !cursor.isAfter(to);
      cursor = AppDateUtils.addDays(cursor, 1)
    ) {
      tracked++;
      final key = AppDateUtils.dateKey(cursor);
      final entry = flow[key];
      if (entry != null) {
        window[key] = entry;
        scoreTotal += entry.score;
      }
      switch (statusOf(cursor)) {
        case StreakDayStatus.completed:
          completed++;
        case StreakDayStatus.partial:
          partial++;
        case StreakDayStatus.missed:
          missed++;
        case StreakDayStatus.upcoming:
          break;
      }
    }

    return StreakPeriodStats(
      trackedDays: tracked,
      completedDays: completed,
      partialDays: partial,
      missedDays: missed,
      averageScore: (scoreTotal / tracked).round(),
      longestStreak: FlowStreak.longestOf(window),
      endStreak: FlowStreak.currentOf(flow, to),
    );
  }

  static int daysInMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0).day;
}
