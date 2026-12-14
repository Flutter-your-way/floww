import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/achievements/models/streak_day.dart';
import 'package:floww/core/achievements/models/streak_day_detail.dart';
import 'package:floww/core/achievements/models/streak_metric.dart';
import 'package:floww/core/achievements/models/streak_month_stat.dart';
import 'package:floww/core/achievements/models/streak_period.dart';
import 'package:floww/core/achievements/models/streak_period_stats.dart';
import 'package:floww/core/achievements/models/streak_score_line.dart';
import 'package:floww/core/achievements/models/streak_summary.dart';
import 'package:floww/core/achievements/services/streak_history.dart';
import 'package:floww/core/progress/models/progress_view_data.dart';
import 'package:floww/core/progress/services/progress_service.dart';

class StreakHistoryViewModel extends ChangeNotifier {
  StreakHistoryViewModel(this._summary, {ProgressService? progressService})
    : _flow = Map.of(_summary.flow),
      _anchor = _summary.today {
    _history = _buildHistory();
    _subscription = (progressService ?? ProgressService())
        .watchDailyFlow(ProgressService.flowHistoryStart(_summary.today))
        .listen(
          _onHistory,
          onError: (Object error) =>
              debugPrint('streak history watch failed: $error'),
        );
  }

  static const int recentDayCount = 7;
  static const int _yearLabelLength = 1;

  final StreakSummary _summary;
  final Map<String, DailyFlowEntry> _flow;
  late StreakHistory _history;
  StreamSubscription<List<DailyFlowEntry>>? _subscription;
  StreakPeriod _period = StreakPeriod.week;
  DateTime _anchor;
  bool _movedBack = false;
  bool _disposed = false;

  List<StreakPeriod> get periods => StreakPeriod.values;

  StreakPeriod get period => _period;

  bool get movedBack => _movedBack;

  StreakSummary get summary => _summary;

  DateTime get _today => _summary.today;

  DateTime get _earliest {
    final windowStart = ProgressService.flowHistoryStart(_today);
    final joined = _summary.joinedAt;
    return joined.isBefore(windowStart) ? windowStart : joined;
  }

  bool get canGoBack =>
      _periodStartOf(_anchor).isAfter(_periodStartOf(_earliest));

  bool get canGoForward =>
      _periodStartOf(_anchor).isBefore(_periodStartOf(_today));

  String get rangeTitle => switch (_period) {
    StreakPeriod.day =>
      '${AppDateUtils.shortWeekday(_anchor)}, ${AppDateUtils.monthDayYear(_anchor)}',
    StreakPeriod.week => _weekRange,
    StreakPeriod.month => AppDateUtils.monthYear(_anchor),
    StreakPeriod.year => '${_anchor.year}',
  };

  String get rangeCaption {
    final offset = _periodOffset;
    if (_period == StreakPeriod.day) {
      return switch (offset) {
        0 => 'Today',
        -1 => 'Yesterday',
        _ => '${-offset} days ago',
      };
    }
    final unit = _period.label.toLowerCase();
    return switch (offset) {
      0 => 'This $unit',
      -1 => 'Last $unit',
      _ => '${-offset} ${unit}s ago',
    };
  }

  int get _periodOffset => switch (_period) {
    StreakPeriod.day => AppDateUtils.daysBetween(_today, _anchor),
    StreakPeriod.week =>
      AppDateUtils.daysBetween(
            AppDateUtils.startOfWeek(_today),
            AppDateUtils.startOfWeek(_anchor),
          ) ~/
          DateTime.daysPerWeek,
    StreakPeriod.month =>
      (_anchor.year - _today.year) * DateTime.monthsPerYear +
          _anchor.month -
          _today.month,
    StreakPeriod.year => _anchor.year - _today.year,
  };

  String get _weekRange {
    final start = AppDateUtils.startOfWeek(_anchor);
    final end = AppDateUtils.endOfWeek(_anchor);
    final endLabel = start.month == end.month
        ? '${end.day}'
        : AppDateUtils.shortMonthDay(end);
    return '${AppDateUtils.shortMonthDay(start)} – $endLabel, ${end.year}';
  }

  StreakDayDetail get dayDetail => _history.detailOf(_anchor);

  String get dayTitle => AppDateUtils.monthDayYear(_anchor);

  List<StreakScoreLine> get dayScoreLines {
    final detail = dayDetail;
    return [
      StreakScoreLine(label: 'Workout', score: detail.workoutScore),
      StreakScoreLine(label: 'Habits', score: detail.habitScore),
      StreakScoreLine(label: 'Nutrition', score: detail.nutritionScore),
    ];
  }

  List<StreakDay> get recentDays =>
      _history.recentDaysEndingOn(_anchor, recentDayCount);

  String recentDayLabel(StreakDay day) {
    final date = day.date;
    return date == null
        ? day.label
        : AppDateUtils.relativeDay(date, now: _today);
  }

  List<StreakDay> get weekDays => _history.weekOf(_anchor);

  StreakPeriodStats get weekStats => _history.weekStatsOf(_anchor);

  List<StreakDay> get monthDays => _history.monthOf(_anchor);

  int get monthLeadingBlanks =>
      DateTime(_anchor.year, _anchor.month).weekday - DateTime.monday;

  StreakPeriodStats get monthStats => _history.monthStatsOf(_anchor);

  String get monthTitle => AppDateUtils.monthName(_anchor);

  List<String> get weekdayInitials => [
    for (final day in _history.weekOf(_today)) day.label,
  ];

  StreakPeriodStats get yearStats => _history.yearStatsOf(_anchor);

  List<StreakMonthStat> get yearMonths => _history.monthsOf(_anchor);

  List<ProgressBarPoint> get yearBars => [
    for (final month in yearMonths)
      ProgressBarPoint(
        label: AppDateUtils.shortMonth(
          month.month,
        ).substring(0, _yearLabelLength),
        fraction: month.stats.consistencyFraction,
      ),
  ];

  String monthShortLabel(StreakMonthStat month) =>
      AppDateUtils.shortMonth(month.month);

  String monthPercentLabel(StreakMonthStat month) =>
      month.stats.hasTrackedDays ? '${month.stats.consistencyPercent}%' : '–';

  String monthDaysLabel(StreakMonthStat month) => month.stats.hasTrackedDays
      ? '${month.stats.activeDays}/${month.stats.trackedDays} days'
      : 'No data';

  List<StreakMetric> get metrics => switch (_period) {
    StreakPeriod.day => [
      StreakMetric(label: 'Flow score', value: '${dayDetail.score}'),
      StreakMetric(label: 'Streak', value: _daysLabel(dayDetail.streakDays)),
      StreakMetric(
        label: 'This week',
        value: '${weekStats.activeDays}/${weekStats.trackedDays}',
      ),
    ],
    StreakPeriod.week => [
      StreakMetric(
        label: 'Completion',
        value: _percentLabel(weekStats.completionPercent),
      ),
      StreakMetric(
        label: 'Consistency',
        value: _percentLabel(weekStats.consistencyPercent),
      ),
      StreakMetric(label: 'Avg score', value: '${weekStats.averageScore}'),
      StreakMetric(label: 'Active', value: _activeLabel(weekStats)),
      StreakMetric(
        label: 'Longest',
        value: _daysLabel(weekStats.longestStreak),
      ),
      StreakMetric(label: 'Streak', value: _daysLabel(weekStats.endStreak)),
    ],
    StreakPeriod.month => [
      StreakMetric(label: 'Completed', value: '${monthStats.completedDays}'),
      StreakMetric(label: 'Missed', value: '${monthStats.missedDays}'),
      StreakMetric(
        label: 'Consistency',
        value: _percentLabel(monthStats.consistencyPercent),
      ),
      StreakMetric(label: 'Active', value: _activeLabel(monthStats)),
      StreakMetric(
        label: 'Longest',
        value: _daysLabel(monthStats.longestStreak),
      ),
      StreakMetric(label: 'Avg score', value: '${monthStats.averageScore}'),
    ],
    StreakPeriod.year => [
      StreakMetric(label: 'Active days', value: '${yearStats.activeDays}'),
      StreakMetric(
        label: 'Longest',
        value: _daysLabel(yearStats.longestStreak),
      ),
      StreakMetric(
        label: 'Consistency',
        value: _percentLabel(yearStats.consistencyPercent),
      ),
      StreakMetric(label: 'Completed', value: '${yearStats.completedDays}'),
      StreakMetric(label: 'Missed', value: '${yearStats.missedDays}'),
      StreakMetric(label: 'Avg score', value: '${yearStats.averageScore}'),
    ],
  };

  void selectPeriod(StreakPeriod period) {
    if (_period == period) return;
    _movedBack = period.index < _period.index;
    _period = period;
    notifyListeners();
  }

  void previous() {
    if (!canGoBack) return;
    _move(-1);
  }

  void next() {
    if (!canGoForward) return;
    _move(1);
  }

  void _move(int step) {
    _movedBack = step < 0;
    _anchor = _clamped(_shifted(_anchor, step));
    notifyListeners();
  }

  DateTime _shifted(DateTime date, int step) => switch (_period) {
    StreakPeriod.day => AppDateUtils.addDays(date, step),
    StreakPeriod.week => AppDateUtils.addDays(
      date,
      step * DateTime.daysPerWeek,
    ),
    StreakPeriod.month => _monthShifted(date, step),
    StreakPeriod.year => _monthShifted(date, step * DateTime.monthsPerYear),
  };

  DateTime _monthShifted(DateTime date, int months) {
    final firstOfTarget = DateTime(date.year, date.month + months);
    final day = math.min(date.day, StreakHistory.daysInMonth(firstOfTarget));
    return DateTime(firstOfTarget.year, firstOfTarget.month, day);
  }

  DateTime _clamped(DateTime date) {
    if (date.isAfter(_today)) return _today;
    if (date.isBefore(_earliest)) return _earliest;
    return date;
  }

  DateTime _periodStartOf(DateTime date) => switch (_period) {
    StreakPeriod.day => AppDateUtils.dateOnly(date),
    StreakPeriod.week => AppDateUtils.startOfWeek(date),
    StreakPeriod.month => DateTime(date.year, date.month),
    StreakPeriod.year => DateTime(date.year),
  };

  String _daysLabel(int days) => '${days}d';

  String _percentLabel(int percent) => '$percent%';

  String _activeLabel(StreakPeriodStats stats) =>
      '${stats.activeDays}/${stats.trackedDays}';

  StreakHistory _buildHistory() =>
      StreakHistory(flow: _flow, today: _today, joinedAt: _summary.joinedAt);

  void _onHistory(List<DailyFlowEntry> entries) {
    if (entries.isEmpty) return;
    for (final entry in entries) {
      _flow[AppDateUtils.dateKey(entry.date)] = entry;
    }
    _history = _buildHistory();
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
