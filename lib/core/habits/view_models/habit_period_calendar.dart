import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/habits/models/habit_day.dart';
import 'package:floww/core/habits/models/habit_period.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/habits/view_models/habit_heatmap_builder.dart';
import 'package:floww/core/habits/view_models/habit_labels.dart';

class HabitPeriodCalendar {
  HabitPeriodCalendar({
    this.habitId,
    this._period = HabitPeriod.month,
    DateTime? focus,
  }) : _focus = focus == null ? null : AppDateUtils.dateOnly(focus);

  final String? habitId;

  HabitSnapshot _snapshot = HabitSnapshot.empty;
  HabitPeriod _period;
  DateTime? _focus;
  int _offset = 0;
  bool _movedBack = false;
  HabitDotCalendarData? _data;

  DateTime get _today => _snapshot.today;

  void update(HabitSnapshot snapshot) {
    _snapshot = snapshot;
    _data = null;
    final focus = _focus;
    if (focus == null) return;
    _focus = null;
    _offset = _offsetOf(focus);
  }

  List<HabitPeriod> get periods => HabitPeriod.values;

  HabitPeriod get period => _period;

  String labelOf(HabitPeriod period) => period.label;

  bool get movedBack => _movedBack;

  bool select(HabitPeriod period) {
    if (period == _period) return false;
    _movedBack = period.index < _period.index;
    _period = period;
    _offset = 0;
    _data = null;
    return true;
  }

  bool get canGoNext => _offset < 0;

  bool get canGoPrevious {
    final previousEnd = _endOf(_startOf(_offset - 1));
    return !previousEnd.isBefore(_earliest);
  }

  bool previous() {
    if (!canGoPrevious) return false;
    _move(-1);
    return true;
  }

  bool next() {
    if (!canGoNext) return false;
    _move(1);
    return true;
  }

  void _move(int step) {
    _movedBack = step < 0;
    _offset += step;
    _data = null;
  }

  DateTime get _earliest {
    final tracked = _snapshot.firstTrackedDay(habitId: habitId);
    final window = AppDateUtils.addDays(_today, -HabitService.historyDays);
    return tracked.isBefore(window) ? window : tracked;
  }

  int _offsetOf(DateTime date) {
    final day = date.isAfter(_today) ? _today : date;
    final offset = switch (_period) {
      HabitPeriod.week =>
        AppDateUtils.daysBetween(
              AppDateUtils.startOfWeek(_today),
              AppDateUtils.startOfWeek(day),
            ) ~/
            DateTime.daysPerWeek,
      HabitPeriod.month =>
        (day.year - _today.year) * DateTime.monthsPerYear +
            day.month -
            _today.month,
      HabitPeriod.year => day.year - _today.year,
    };
    return offset > 0 ? 0 : offset;
  }

  DateTime _startOf(int offset) => switch (_period) {
    HabitPeriod.week => AppDateUtils.addDays(
      AppDateUtils.startOfWeek(_today),
      offset * DateTime.daysPerWeek,
    ),
    HabitPeriod.month => DateTime(_today.year, _today.month + offset),
    HabitPeriod.year => DateTime(_today.year + offset),
  };

  DateTime _endOf(DateTime start) => switch (_period) {
    HabitPeriod.week => AppDateUtils.addDays(start, DateTime.daysPerWeek - 1),
    HabitPeriod.month => DateTime(start.year, start.month + 1, 0),
    HabitPeriod.year => DateTime(start.year, DateTime.monthsPerYear, 31),
  };

  String get rangeTitle {
    final start = _startOf(_offset);
    final end = _endOf(start);
    return switch (_period) {
      HabitPeriod.week => _weekRange(start, end),
      HabitPeriod.month => AppDateUtils.monthYear(start),
      HabitPeriod.year => '${start.year}',
    };
  }

  String _weekRange(DateTime start, DateTime end) {
    final endLabel = start.month == end.month
        ? '${end.day}'
        : AppDateUtils.shortMonthDay(end);
    return '${AppDateUtils.shortMonthDay(start)} – $endLabel, ${end.year}';
  }

  bool get _isQuit =>
      habitId != null && (_snapshot.definitionOf(habitId!)?.isQuit ?? false);

  String get rangeCaption {
    final current = data;
    final done = current.countOf(HabitDayStatus.completed);
    final due =
        done +
        current.countOf(HabitDayStatus.partial) +
        current.countOf(HabitDayStatus.missed);
    if (due == 0) return 'Nothing tracked yet';
    final verb = _isQuit ? 'clean' : 'done';
    return '$done of ${HabitLabels.days(due)} $verb';
  }

  HabitDotCalendarData get data => _data ??= _build();

  HabitDotCalendarData _build() {
    final start = _startOf(_offset);
    final weekdayLabels = [
      for (var day = DateTime.monday; day <= DateTime.sunday; day++)
        HabitLabels.weekdayInitial(day),
    ];
    if (_period == HabitPeriod.year) {
      return HabitDotCalendarData(
        period: _period,
        weekdayLabels: weekdayLabels,
        months: [
          for (var month = 1; month <= DateTime.monthsPerYear; month++)
            HabitDotMonth(
              label: AppDateUtils.shortMonth(DateTime(start.year, month)),
              days: _cellsOf(
                DateTime(start.year, month),
                DateTime(start.year, month + 1, 0),
              ),
            ),
        ],
      );
    }
    return HabitDotCalendarData(
      period: _period,
      weekdayLabels: weekdayLabels,
      days: _cellsOf(start, _endOf(start)),
    );
  }

  List<HabitHeatmapCell?> _cellsOf(DateTime first, DateTime last) => [
    for (var blank = DateTime.monday; blank < first.weekday; blank++) null,
    for (
      var date = first;
      !date.isAfter(last);
      date = AppDateUtils.addDays(date, 1)
    )
      HabitHeatmapBuilder.cellOf(
        _snapshot,
        _snapshot.dayFor(date, habitId: habitId),
        habitId: habitId,
      ),
  ];

  List<HabitLegendItem> get legend {
    final current = data;
    String labelOf(String name, HabitDayStatus status) =>
        '$name ${current.countOf(status)}';
    if (_isQuit) {
      final slipped =
          current.countOf(HabitDayStatus.missed) +
          current.countOf(HabitDayStatus.partial);
      return [
        HabitLegendItem(
          label: labelOf('Clean', HabitDayStatus.completed),
          status: HabitDayStatus.completed,
        ),
        HabitLegendItem(
          label: 'Slipped $slipped',
          status: HabitDayStatus.missed,
        ),
      ];
    }
    return [
      HabitLegendItem(
        label: labelOf('Completed', HabitDayStatus.completed),
        status: HabitDayStatus.completed,
      ),
      HabitLegendItem(
        label: labelOf('Partial', HabitDayStatus.partial),
        status: HabitDayStatus.partial,
      ),
      HabitLegendItem(
        label: labelOf('Missed', HabitDayStatus.missed),
        status: HabitDayStatus.missed,
      ),
      if (current.countOf(HabitDayStatus.rest) > 0)
        HabitLegendItem(
          label: labelOf('Rest', HabitDayStatus.rest),
          status: HabitDayStatus.rest,
        ),
    ];
  }
}
