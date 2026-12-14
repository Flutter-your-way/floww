import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/core/progress/models/progress_view_data.dart';

class FlowScoreReportBuilder {
  const FlowScoreReportBuilder();

  static const int _weekLength = DateTime.daysPerWeek;
  static const int _monthsPerYear = 12;

  DateTime startOf(FlowScorePeriod period, DateTime today, int offset) {
    final day = AppDateUtils.dateOnly(today);
    return switch (period) {
      FlowScorePeriod.week => AppDateUtils.addDays(
        AppDateUtils.startOfWeek(day),
        offset * _weekLength,
      ),
      FlowScorePeriod.month => DateTime(day.year, day.month + offset, 1),
      FlowScorePeriod.year => DateTime(day.year + offset, 1, 1),
    };
  }

  DateTime endOf(FlowScorePeriod period, DateTime start) => switch (period) {
    FlowScorePeriod.week => AppDateUtils.addDays(start, _weekLength - 1),
    FlowScorePeriod.month => DateTime(start.year, start.month + 1, 0),
    FlowScorePeriod.year => DateTime(start.year, _monthsPerYear, 31),
  };

  FlowScoreReport build({
    required Map<String, DailyFlowEntry> flow,
    required FlowScorePeriod period,
    required DateTime today,
    int offset = 0,
  }) {
    final day = AppDateUtils.dateOnly(today);
    final start = startOf(period, day, offset);
    final end = endOf(period, start);
    final elapsed = _elapsedDays(start, end, day);
    final active = _activeIn(flow, elapsed);
    final previousStart = startOf(period, day, offset - 1);
    final previousActive = _activeIn(
      flow,
      _elapsedDays(previousStart, endOf(period, previousStart), day),
    );
    final highlights = period == FlowScorePeriod.year
        ? _monthHighlights(flow, start, day)
        : _dayHighlights(active, period);

    return FlowScoreReport(
      period: period,
      start: start,
      end: end,
      averageScore: _averageOf(active.map((entry) => entry.score)),
      previousAverage: _averageOf(previousActive.map((entry) => entry.score)),
      activeDays: active.length,
      trackedDays: elapsed.length,
      best: highlights.$1,
      worst: highlights.$2,
      bars: _barsOf(flow, period, start, end, day),
      calendar: period == FlowScorePeriod.month
          ? _calendarOf(flow, start, end, day)
          : const [],
      workoutPercent: _averageOf(active.map((entry) => entry.workoutScore)),
      nutritionPercent: _averageOf(active.map((entry) => entry.nutritionScore)),
      habitPercent: _averageOf(active.map((entry) => entry.habitScore)),
      recoveryPercent: _averageOf(active.map((entry) => entry.readinessScore)),
      entries: _entriesOf(flow, period, start, elapsed, active, day),
      bodyPercent: _pillarAverageOf(active, (entry) => entry.body),
      fuelPercent: _pillarAverageOf(active, (entry) => entry.fuel),
      balancePercent: _pillarAverageOf(active, (entry) => entry.balance),
    );
  }

  int averageOf({
    required Map<String, DailyFlowEntry> flow,
    required FlowScorePeriod period,
    required DateTime today,
    int offset = 0,
  }) {
    final day = AppDateUtils.dateOnly(today);
    final start = startOf(period, day, offset);
    final active = _activeIn(
      flow,
      _elapsedDays(start, endOf(period, start), day),
    );
    return _averageOf(active.map((entry) => entry.score));
  }

  List<DateTime> _elapsedDays(DateTime start, DateTime end, DateTime today) {
    final last = end.isAfter(today) ? today : end;
    if (last.isBefore(start)) return const [];
    return [
      for (
        var date = start;
        !date.isAfter(last);
        date = AppDateUtils.addDays(date, 1)
      )
        date,
    ];
  }

  List<DailyFlowEntry> _activeIn(
    Map<String, DailyFlowEntry> flow,
    List<DateTime> days,
  ) => [
    for (final date in days)
      if (flow[AppDateUtils.dateKey(date)] case final entry?
          when entry.hasActivity)
        entry,
  ];

  (FlowScoreHighlight?, FlowScoreHighlight?) _dayHighlights(
    List<DailyFlowEntry> active,
    FlowScorePeriod period,
  ) {
    if (active.isEmpty) return (null, null);
    final best = active.reduce(
      (best, entry) => entry.score >= best.score ? entry : best,
    );
    final worst = active.reduce(
      (worst, entry) => entry.score <= worst.score ? entry : worst,
    );
    String labelOf(DateTime date) => period == FlowScorePeriod.week
        ? AppDateUtils.weekdayName(date)
        : AppDateUtils.shortMonthDay(date);
    return (
      FlowScoreHighlight(score: best.score, label: labelOf(best.date)),
      FlowScoreHighlight(score: worst.score, label: labelOf(worst.date)),
    );
  }

  (FlowScoreHighlight?, FlowScoreHighlight?) _monthHighlights(
    Map<String, DailyFlowEntry> flow,
    DateTime yearStart,
    DateTime today,
  ) {
    final months = [
      for (final month in _monthsOf(yearStart, today))
        if (_monthAverage(flow, month, today) case final average
            when average > 0)
          (month, average),
    ];
    if (months.isEmpty) return (null, null);
    final best = months.reduce(
      (best, item) => item.$2 >= best.$2 ? item : best,
    );
    final worst = months.reduce(
      (worst, item) => item.$2 <= worst.$2 ? item : worst,
    );
    return (
      FlowScoreHighlight(
        score: best.$2,
        label: AppDateUtils.monthName(best.$1),
      ),
      FlowScoreHighlight(
        score: worst.$2,
        label: AppDateUtils.monthName(worst.$1),
      ),
    );
  }

  List<DateTime> _monthsOf(DateTime yearStart, DateTime today) => [
    for (var month = 1; month <= _monthsPerYear; month++)
      if (!DateTime(yearStart.year, month, 1).isAfter(today))
        DateTime(yearStart.year, month, 1),
  ];

  int _monthAverage(
    Map<String, DailyFlowEntry> flow,
    DateTime monthStart,
    DateTime today,
  ) => _averageOf(
    _activeIn(
      flow,
      _elapsedDays(monthStart, endOf(FlowScorePeriod.month, monthStart), today),
    ).map((entry) => entry.score),
  );

  int _monthActiveDays(
    Map<String, DailyFlowEntry> flow,
    DateTime monthStart,
    DateTime today,
  ) => _activeIn(
    flow,
    _elapsedDays(monthStart, endOf(FlowScorePeriod.month, monthStart), today),
  ).length;

  List<ProgressBarPoint> _barsOf(
    Map<String, DailyFlowEntry> flow,
    FlowScorePeriod period,
    DateTime start,
    DateTime end,
    DateTime today,
  ) => switch (period) {
    FlowScorePeriod.week => [
      for (var index = 0; index < _weekLength; index++)
        _percentBar(
          label: AppDateUtils.shortWeekday(AppDateUtils.addDays(start, index)),
          percent: _scoreOn(flow, AppDateUtils.addDays(start, index), today),
        ),
    ],
    FlowScorePeriod.month => [
      for (var first = 1; first <= end.day; first += _weekLength)
        _percentBar(
          label: '$first–${_lastDayOfChunk(first, end.day)}',
          percent: _averageOf(
            _activeIn(
              flow,
              _elapsedDays(
                DateTime(start.year, start.month, first),
                DateTime(
                  start.year,
                  start.month,
                  _lastDayOfChunk(first, end.day),
                ),
                today,
              ),
            ).map((entry) => entry.score),
          ),
        ),
    ],
    FlowScorePeriod.year => [
      for (var month = 1; month <= _monthsPerYear; month++)
        _monthBar(flow, DateTime(start.year, month, 1), today),
    ],
  };

  int _lastDayOfChunk(int first, int lastDay) {
    final last = first + _weekLength - 1;
    return last > lastDay ? lastDay : last;
  }

  ProgressBarPoint _percentBar({required String label, required int percent}) =>
      ProgressBarPoint(
        label: label,
        fraction: (percent / 100).clamp(0.0, 1.0),
        badgeLabel: percent > 0 ? '$percent%' : null,
      );

  ProgressBarPoint _monthBar(
    Map<String, DailyFlowEntry> flow,
    DateTime month,
    DateTime today,
  ) {
    final average = month.isAfter(today)
        ? 0
        : _monthAverage(flow, month, today);
    return ProgressBarPoint(
      label: AppDateUtils.shortMonth(month).substring(0, 1),
      fraction: (average / 100).clamp(0.0, 1.0),
      badgeLabel: average > 0 ? '$average' : null,
    );
  }

  int _scoreOn(
    Map<String, DailyFlowEntry> flow,
    DateTime date,
    DateTime today,
  ) {
    if (date.isAfter(today)) return 0;
    final entry = flow[AppDateUtils.dateKey(date)];
    return entry != null && entry.hasActivity ? entry.score : 0;
  }

  List<FlowScoreCalendarDay?> _calendarOf(
    Map<String, DailyFlowEntry> flow,
    DateTime start,
    DateTime end,
    DateTime today,
  ) => [
    for (var index = 1; index < start.weekday; index++) null,
    for (var dayOfMonth = 1; dayOfMonth <= end.day; dayOfMonth++)
      _calendarDay(flow, DateTime(start.year, start.month, dayOfMonth), today),
  ];

  FlowScoreCalendarDay _calendarDay(
    Map<String, DailyFlowEntry> flow,
    DateTime date,
    DateTime today,
  ) {
    final entry = flow[AppDateUtils.dateKey(date)];
    final isFuture = date.isAfter(today);
    final isActive = !isFuture && entry != null && entry.hasActivity;
    return FlowScoreCalendarDay(
      date: date,
      dayLabel: '${date.day}',
      score: isActive ? entry.score : 0,
      isActive: isActive,
      isToday: AppDateUtils.isSameDay(date, today),
      isFuture: isFuture,
      workoutPercent: isActive ? entry.workoutScore : 0,
      nutritionPercent: isActive ? entry.nutritionScore : 0,
      habitPercent: isActive ? entry.habitScore : 0,
      recoveryPercent: isActive ? entry.readinessScore : 0,
      bodyPercent: isActive && entry.isPillarScore ? entry.body ?? 0 : null,
      fuelPercent: isActive && entry.isPillarScore ? entry.fuel ?? 0 : null,
      balancePercent: isActive && entry.isPillarScore
          ? entry.balance ?? 0
          : null,
    );
  }

  List<FlowScoreEntry> _entriesOf(
    Map<String, DailyFlowEntry> flow,
    FlowScorePeriod period,
    DateTime start,
    List<DateTime> elapsed,
    List<DailyFlowEntry> active,
    DateTime today,
  ) => switch (period) {
    FlowScorePeriod.week => [
      for (final date in elapsed.reversed)
        _dayEntry(flow[AppDateUtils.dateKey(date)], date, today),
    ],
    FlowScorePeriod.month => [
      for (final entry in active.reversed) _dayEntry(entry, entry.date, today),
    ],
    FlowScorePeriod.year => [
      for (final month in _monthsOf(start, today).reversed)
        FlowScoreEntry(
          label: AppDateUtils.monthName(month),
          caption: _activeDaysCaption(_monthActiveDays(flow, month, today)),
          score: _monthAverage(flow, month, today),
          isActive: _monthAverage(flow, month, today) > 0,
        ),
    ],
  };

  FlowScoreEntry _dayEntry(
    DailyFlowEntry? entry,
    DateTime date,
    DateTime today,
  ) {
    final isActive = entry != null && entry.hasActivity;
    return FlowScoreEntry(
      label: AppDateUtils.isSameDay(date, today)
          ? 'Today'
          : AppDateUtils.weekdayName(date),
      caption: AppDateUtils.shortMonthDay(date),
      score: isActive ? entry.score : 0,
      isActive: isActive,
    );
  }

  String _activeDaysCaption(int days) =>
      '$days active ${days == 1 ? 'day' : 'days'}';

  int? _pillarAverageOf(
    List<DailyFlowEntry> active,
    int? Function(DailyFlowEntry entry) pick,
  ) {
    final scored = [
      for (final entry in active)
        if (entry.isPillarScore) pick(entry) ?? 0,
    ];
    if (scored.isEmpty) return null;
    return _averageOf(scored);
  }

  int _averageOf(Iterable<int> values) {
    final list = values.toList();
    if (list.isEmpty) return 0;
    return (list.reduce((sum, value) => sum + value) / list.length).round();
  }
}
