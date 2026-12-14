import 'package:flutter/material.dart';

import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/core/progress/services/flow_report_hint_service.dart';
import 'package:floww/core/progress/services/flow_score_report_builder.dart';
import 'package:floww/core/progress/view_models/flow_score_period_copy.dart';
import 'package:floww/core/progress/view_models/progress_view_model.dart';
import 'package:floww/config/constants/app_icons.dart';

class FlowScoreReportArgs {
  const FlowScoreReportArgs({required this.progress, required this.period});

  final ProgressViewModel progress;
  final FlowScorePeriod period;
}

class FlowScoreReportViewModel extends ChangeNotifier {
  FlowScoreReportViewModel(
    this._progress, {
    this._period = FlowScorePeriod.week,
    this._builder = const FlowScoreReportBuilder(),
    this._hints = const FlowReportHintService(),
  }) {
    _progress.addListener(_onProgress);
    _loadHint();
  }

  static const List<String> calendarWeekdays = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  final ProgressViewModel _progress;
  final FlowScoreReportBuilder _builder;
  final FlowReportHintService _hints;
  bool _showSwipeHint = false;
  bool _disposed = false;
  FlowScorePeriod _period;
  int _offset = 0;
  DateTime? _selectedDate;
  bool _movedBack = false;
  FlowScoreReport? _report;

  Future<void> _loadHint() async {
    final seen = await _hints.hasSeenSwipeHint();
    if (seen || _disposed) return;
    _showSwipeHint = true;
    notifyListeners();
  }

  void _dismissHint() {
    if (!_showSwipeHint) return;
    _showSwipeHint = false;
    _hints.markSwipeHintSeen();
  }

  bool get showSwipeHint => _showSwipeHint && canGoPrevious;

  String get swipeHintLabel =>
      'Swipe to see earlier ${FlowScorePeriodCopy.unit(_period)}s';

  void _onProgress() {
    _report = null;
    notifyListeners();
  }

  bool get isLoading => _progress.isLoading;

  String get title => 'FLOWW Report';

  List<FlowScorePeriod> get periods => FlowScorePeriodCopy.periods;

  FlowScorePeriod get period => _period;

  String periodLabel(FlowScorePeriod period) =>
      FlowScorePeriodCopy.chipLabel(period);

  void selectPeriod(FlowScorePeriod period) {
    if (period == _period) return;
    _movedBack = period.index < _period.index;
    _period = period;
    _selectedDate = null;
    _offset = 0;
    _report = null;
    notifyListeners();
  }

  DateTime get _today => AppDateUtils.dateOnly(_progress.today);

  FlowScoreReport get report => _report ??= _builder.build(
    flow: _progress.flowDays,
    period: _period,
    today: _today,
    offset: _offset,
  );

  DateTime? get _earliestTracked {
    DateTime? earliest;
    for (final entry in _progress.flowDays.values) {
      if (!entry.hasActivity) continue;
      if (earliest == null || entry.date.isBefore(earliest)) {
        earliest = entry.date;
      }
    }
    return earliest;
  }

  bool get canGoNext => _offset < 0;

  bool get canGoPrevious {
    final earliest = _earliestTracked;
    if (earliest == null) return false;
    final previousStart = _builder.startOf(_period, _today, _offset - 1);
    final previousEnd = _builder.endOf(_period, previousStart);
    return !previousEnd.isBefore(AppDateUtils.dateOnly(earliest));
  }

  void goPrevious() {
    if (!canGoPrevious) return;
    _dismissHint();
    _movedBack = true;
    _offset -= 1;
    _selectedDate = null;
    _report = null;
    notifyListeners();
  }

  void goNext() {
    if (!canGoNext) return;
    _dismissHint();
    _movedBack = false;
    _offset += 1;
    _selectedDate = null;
    _report = null;
    notifyListeners();
  }

  bool get movedBack => _movedBack;

  String get rangeTitle {
    final current = report;
    return switch (_period) {
      FlowScorePeriod.week => _weekRange(current.start, current.end),
      FlowScorePeriod.month => AppDateUtils.monthYear(current.start),
      FlowScorePeriod.year => '${current.start.year}',
    };
  }

  String _weekRange(DateTime start, DateTime end) {
    final endLabel = start.month == end.month
        ? '${end.day}'
        : AppDateUtils.shortMonthDay(end);
    return '${AppDateUtils.shortMonthDay(start)} – $endLabel, ${end.year}';
  }

  String get rangeCaption =>
      FlowScorePeriodCopy.relativeLabel(_period, _offset);

  String get averageTitle => 'Average FLOWW Score';

  String get averageValue => '${report.averageScore}';

  String get deltaLabel {
    final current = report;
    final unit = FlowScorePeriodCopy.unit(_period);
    if (!current.hasPrevious) return 'First $unit tracked';
    return '${FlowScorePeriodCopy.signed(current.delta)} vs previous $unit';
  }

  bool get hasDelta => report.hasPrevious;

  bool get isImproving => report.isImproving;

  String get previousLabel {
    final current = report;
    if (!current.hasPrevious) return 'Keep logging to compare periods';
    return 'Previous ${FlowScorePeriodCopy.unit(_period)}: '
        '${current.previousAverage}';
  }

  String get consistencyLabel => 'Consistency';

  String get consistencyValue =>
      '${report.activeDays} of ${report.trackedDays} days active';

  double get consistency => report.consistency;

  String get consistencyPercent => '${(consistency * 100).round()}%';

  String get bestLabel => FlowScorePeriodCopy.bestLabel(_period);

  String get worstLabel => FlowScorePeriodCopy.worstLabel(_period);

  String get averageLabel => FlowScorePeriodCopy.averageLabel();

  String get averageCaption => rangeCaption;

  bool get showsCalendar => _period == FlowScorePeriod.month;

  String get chartTitle => switch (_period) {
    FlowScorePeriod.week => 'Daily scores',
    FlowScorePeriod.month => 'Score calendar',
    FlowScorePeriod.year => 'Monthly average',
  };

  String get chartCaption => switch (_period) {
    FlowScorePeriod.week => 'Score per day',
    FlowScorePeriod.month =>
      '${report.activeDays} active ${report.activeDays == 1 ? 'day' : 'days'}',
    FlowScorePeriod.year => 'Average per month',
  };

  String get legendLowLabel => 'Low';

  String get legendHighLabel => 'High';

  String get pillarsTitle => 'Score breakdown';

  String get pillarsCaption => 'Average across active days';

  List<FlowScorePillar> get pillars {
    final current = report;
    return _pillarsOf(
      workout: current.workoutPercent,
      nutrition: current.nutritionPercent,
      habits: current.habitPercent,
      recovery: current.recoveryPercent,
      body: current.bodyPercent,
      fuel: current.fuelPercent,
      balance: current.balancePercent,
    );
  }

  List<FlowScorePillar> _pillarsOf({
    required int workout,
    required int nutrition,
    required int habits,
    required int recovery,
    int? body,
    int? fuel,
    int? balance,
  }) => body != null || fuel != null || balance != null
      ? [
          FlowScorePillar(
            label: 'Body',
            icon: AppIcons.sleep,
            percent: body ?? 0,
          ),
          FlowScorePillar(
            label: 'Fuel',
            icon: AppIcons.meal,
            percent: fuel ?? 0,
          ),
          FlowScorePillar(
            label: 'Balance',
            icon: AppIcons.workouts,
            percent: balance ?? 0,
          ),
        ]
      : [
          FlowScorePillar(
            label: 'Workout',
            icon: AppIcons.workouts,
            percent: workout,
          ),
          FlowScorePillar(
            label: 'Nutrition',
            icon: AppIcons.meal,
            percent: nutrition,
          ),
          FlowScorePillar(
            label: 'Habits',
            icon: AppIcons.habits,
            percent: habits,
          ),
          FlowScorePillar(
            label: 'Recovery',
            icon: AppIcons.sleep,
            percent: recovery,
          ),
        ];

  FlowScoreCalendarDay? get selectedDay {
    final active = [
      for (final day in report.calendar)
        if (day != null && day.isActive) day,
    ];
    if (active.isEmpty) return null;
    final selected = _selectedDate;
    if (selected != null) {
      for (final day in active) {
        if (AppDateUtils.isSameDay(day.date, selected)) return day;
      }
    }
    return active.firstWhere((day) => day.isToday, orElse: () => active.last);
  }

  void selectDay(FlowScoreCalendarDay day) {
    if (!day.isActive) return;
    if (_selectedDate != null &&
        AppDateUtils.isSameDay(_selectedDate!, day.date)) {
      return;
    }
    _selectedDate = day.date;
    notifyListeners();
  }

  String dayTitleOf(FlowScoreCalendarDay day) => day.isToday
      ? 'Today, ${AppDateUtils.shortMonthDay(day.date)}'
      : '${AppDateUtils.weekdayName(day.date)}, '
            '${AppDateUtils.shortMonthDay(day.date)}';

  String get dayScoreLabel => 'FLOWW Score';

  List<FlowScorePillar> dayPillarsOf(FlowScoreCalendarDay day) => _pillarsOf(
    workout: day.workoutPercent,
    nutrition: day.nutritionPercent,
    habits: day.habitPercent,
    recovery: day.recoveryPercent,
    body: day.bodyPercent,
    fuel: day.fuelPercent,
    balance: day.balancePercent,
  );

  String get calendarHint => 'Tap a day to see its breakdown';

  String? get pillarsInsight {
    if (!report.hasScores) return null;
    final ranked = [...pillars]..sort((a, b) => b.percent.compareTo(a.percent));
    final strongest = ranked.first;
    final weakest = ranked.last;
    if (strongest.percent == weakest.percent) {
      return 'Your pillars are evenly balanced. Keep it steady.';
    }
    return '${strongest.label} carried your score at ${strongest.percent}%. '
        'Lift ${weakest.label.toLowerCase()} (${weakest.percent}%) for the '
        'biggest gain.';
  }

  String get entriesTitle =>
      _period == FlowScorePeriod.year ? 'Month by month' : 'Day by day';

  String get restLabel => 'No activity';

  String get emptyTitle => 'No scores ${rangeCaption.toLowerCase()}';

  String get emptyMessage =>
      'Log a workout, meal or habit and your FLOWW Score for this '
      '${FlowScorePeriodCopy.unit(_period)} will appear here.';

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _progress.removeListener(_onProgress);
    super.dispose();
  }
}
