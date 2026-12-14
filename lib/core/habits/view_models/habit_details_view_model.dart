import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_day.dart';
import 'package:floww/core/habits/models/habit_detail.dart';
import 'package:floww/core/habits/models/habit_draft.dart';
import 'package:floww/core/habits/models/habit_period.dart';
import 'package:floww/core/habits/models/habit_schedule.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/services/habit_nudge_engine.dart';
import 'package:floww/core/habits/services/habit_nudge_service.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/habits/view_models/habit_labels.dart';
import 'package:floww/core/habits/view_models/habit_nudge_controller.dart';
import 'package:floww/core/habits/view_models/habit_period_calendar.dart';

class HabitDetailsViewModel extends ChangeNotifier {
  HabitDetailsViewModel(
    this._service,
    this._habitId, {
    HabitNudgeService? nudgeService,
  }) {
    _nudges = HabitNudgeController(
      nudgeService ?? HabitNudgeService(),
      notifyListeners,
    );
    _calendar = HabitPeriodCalendar(habitId: _habitId);
    start();
  }

  static const int _maxRuns = 8;

  final HabitService _service;
  final String _habitId;
  late final HabitNudgeController _nudges;
  late final HabitPeriodCalendar _calendar;

  StreamSubscription<HabitRecords>? _subscription;
  HabitSnapshot _snapshot = HabitSnapshot.empty;
  bool _isLoading = true;
  String? _errorMessage;
  String? _actionMessage;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String? get actionMessage => _actionMessage;

  void start() {
    _subscription?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    _subscription = _service.watchRecords().listen(
      (records) {
        _snapshot = HabitSnapshot.of(records);
        _calendar.update(_snapshot);
        _isLoading = false;
        _errorMessage = null;
        _nudges.update(HabitNudgeEngine.detect(_snapshot, habitId: _habitId));
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load this habit. Please try again.';
        notifyListeners();
      },
    );
  }

  Future<void> retry() async => start();

  HabitDetail? get _detail => _snapshot.detailFor(_habitId);

  DateTime get _today => AppDateUtils.dateOnly(DateTime.now());

  bool get hasHabit => _detail != null;

  String get title => 'Habit Details';

  String get missingLabel => 'This habit is no longer available.';

  String get habitTitle => _detail?.title ?? '';

  HabitQuitProgress? get _quit => _detail?.quit;

  bool get isQuit => _quit != null;

  bool get isQuitAchieved => _quit?.isAchieved ?? false;

  String get quitTitle => 'Quit Goal';

  String get quitDayLabel {
    final quit = _quit;
    return quit == null
        ? ''
        : HabitLabels.quitDay(quit.dayCount, quit.targetDays);
  }

  double get quitProgress => _quit?.progress ?? 0;

  String get quitSlipLabel {
    final quit = _quit;
    if (quit == null) return '';
    final last = quit.lastSlip;
    if (last == null) return 'No slips so far. Keep going.';
    return '${HabitLabels.slips(quit.slipCount)} noted · last on '
        '${AppDateUtils.shortMonthDay(last)}';
  }

  String get quitAchievedTitle =>
      'You\'ve achieved your goal to quit $habitTitle';

  String get quitAchievedMessage {
    final quit = _quit;
    if (quit == null) return '';
    final slips = quit.slipCount == 0
        ? 'without a single slip'
        : 'with ${HabitLabels.slips(quit.slipCount)} along the way';
    return '${HabitLabels.days(quit.targetDays)} done $slips.';
  }

  bool get slippedToday => (_todayHabit?.value ?? 0) > 0;

  String get slipActionLabel =>
      slippedToday ? 'Undo Today\'s Slip' : 'I Slipped Today';

  Future<void> toggleSlip() => logProgress(slippedToday ? 0 : 1);

  HabitNudgeItem? get nudge => _nudges.item;

  String get dismissNudgeLabel => 'Dismiss';

  Future<void> dismissNudge() => _nudges.dismiss();

  String get recoveryTitle => 'Recovery';

  String get recoveryRunsLabel => 'Clean runs over time';

  bool get hasRecoveryHistory => (_quit?.slipCount ?? 0) > 0;

  List<HabitStatItem> get recoveryStats {
    final quit = _quit;
    if (quit == null) return const [];
    final recent = quit.slipsSince(
      AppDateUtils.addDays(_today, -HabitNudgeEngine.relapseWindowDays + 1),
    );
    return [
      HabitStatItem(
        title: 'Clean Streak',
        value: '${quit.currentCleanDays}',
        unit: HabitLabels.quitUnit(quit.currentCleanDays),
        icon: HabitIconKind.flame,
      ),
      HabitStatItem(
        title: 'Best Streak',
        value: '${quit.bestCleanDays}',
        unit: HabitLabels.quitUnit(quit.bestCleanDays),
        icon: HabitIconKind.trophy,
      ),
      HabitStatItem(
        title: 'Slips (30 Days)',
        value: '$recent',
        unit: recent == 1 ? 'slip' : 'slips',
        icon: HabitIconKind.trend,
      ),
      HabitStatItem(
        title: 'Total Slips',
        value: '${quit.slipCount}',
        unit: quit.slipCount == 1 ? 'slip' : 'slips',
        icon: HabitIconKind.target,
      ),
    ];
  }

  List<HabitRunItem> get recoveryRuns {
    final quit = _quit;
    if (quit == null) return const [];
    final runs = [
      for (final run in quit.cleanRuns) (days: run, isCurrent: false),
      (days: quit.currentCleanDays, isCurrent: true),
    ];
    final shown = runs.length > _maxRuns
        ? runs.sublist(runs.length - _maxRuns)
        : runs;
    final longest = shown.fold<int>(
      1,
      (best, run) => run.days > best ? run.days : best,
    );
    return [
      for (final run in shown)
        HabitRunItem(
          days: run.days,
          ratio: run.days / longest,
          isCurrent: run.isCurrent,
        ),
    ];
  }

  String get recoveryMessage {
    final quit = _quit;
    if (quit == null || quit.slipCount == 0) return '';
    final best = quit.bestCleanDays;
    if (quit.currentCleanDays >= best && best > 0) {
      return 'Your current run is your best yet.';
    }
    return 'Your best run was ${HabitLabels.days(best)}. Every run before '
        'it still counts.';
  }

  String get habitDescription {
    final detail = _detail;
    if (detail == null) return '';
    final quit = detail.quit;
    if (quit != null) {
      final goal = _withDateRange(
        'Quit · ${HabitLabels.days(quit.targetDays)} goal',
      );
      if (detail.description.isEmpty) return goal;
      return '${detail.description}\n$goal';
    }
    final amount = HabitLabels.amount(detail.target, detail.metric);
    final goal = detail.goalType == HabitGoalType.limit
        ? 'Max $amount'
        : amount;
    final summary = '${HabitLabels.schedule(detail.schedule)} · $goal';
    final tag = HabitLabels.sourceTag(detail.source);
    final rules = _withDateRange(tag == null ? summary : '$summary · $tag');
    if (detail.description.isEmpty) return rules;
    return '${detail.description}\n$rules';
  }

  HabitIconKind get habitIcon => _detail?.icon ?? HabitIconKind.clipboard;

  String get editLabel => 'Edit';

  String get deleteLabel => 'Delete Habit';

  String get logLabel => 'Log Progress';

  String get progressTitle => 'Habit Progress';

  String get aboutTitle => 'About This Habit';

  String get aboutMessage => _detail?.about ?? '';

  String get logSheetTitle => 'Log Progress';

  String get logSheetSubtitle => 'Record what you have done today';

  String get logValueLabel => 'Today\'s Progress';

  String get logValueHint => 'e.g. 30';

  String get logSubmitLabel => 'Save Progress';

  String get todayProgressLabel {
    final habit = _todayHabit;
    return habit == null ? '' : HabitLabels.progress(habit);
  }

  String get initialLogValue => HabitLabels.decimal(_todayHabit?.value ?? 0);

  String get logUnitLabel =>
      HabitLabels.unit(_detail?.metric ?? HabitMetric.minutes);

  Habit? get _todayHabit => _snapshot
      .habitsFor(_today)
      .where((habit) => habit.id == _habitId)
      .firstOrNull;

  List<HabitPeriod> get periods => _calendar.periods;

  HabitPeriod get period => _calendar.period;

  String periodLabelOf(HabitPeriod period) => _calendar.labelOf(period);

  void selectPeriod(HabitPeriod period) {
    if (_calendar.select(period)) notifyListeners();
  }

  String get rangeTitle => _calendar.rangeTitle;

  String get rangeCaption => _calendar.rangeCaption;

  bool get movedBack => _calendar.movedBack;

  bool get canGoPrevious => _calendar.canGoPrevious;

  bool get canGoNext => _calendar.canGoNext;

  void goPrevious() {
    if (_calendar.previous()) notifyListeners();
  }

  void goNext() {
    if (_calendar.next()) notifyListeners();
  }

  HabitDotCalendarData get calendar => _calendar.data;

  List<HabitLegendItem> get legend => _calendar.legend;

  List<HabitStatItem> get stats {
    final detail = _detail;
    if (detail == null) return const [];
    return [
      HabitStatItem(
        title: 'Current Streak',
        value: '${detail.currentStreakDays}',
        unit: 'days',
        icon: HabitIconKind.flame,
      ),
      HabitStatItem(
        title: 'Longest Streak',
        value: '${detail.longestStreakDays}',
        unit: 'days',
        icon: HabitIconKind.trophy,
      ),
      HabitStatItem(
        title: 'Weekly Average',
        value: '${detail.weeklyAveragePercent}',
        unit: '%',
        icon: HabitIconKind.trend,
      ),
      HabitStatItem(
        title: 'Total Completions',
        value: '${detail.totalCompletions}',
        unit: 'days',
        icon: HabitIconKind.target,
      ),
    ];
  }

  String get editSheetTitle => 'Edit Habit';

  String get editSheetSubtitle => 'Fine-tune what you are tracking';

  String get nameLabel => 'Habit Name';

  String get nameHint => 'e.g. Morning Run, Cold Shower...';

  String get descriptionLabel => 'Description (optional)';

  String get descriptionHint => 'e.g. Run for at least 5km';

  String get targetLabel => 'Target & Unit';

  String get metricSheetSubtitle => 'Pick the unit you want to track in';

  String get targetHint => 'e.g. 10';

  String get submitLabel => 'Save Changes';

  String get initialName => _detail?.title ?? '';

  String get initialDescription => _detail?.description ?? '';

  String get initialTarget => HabitLabels.decimal(_detail?.target ?? 0);

  HabitMetric get initialMetric => _detail?.metric ?? HabitMetric.minutes;

  HabitGoalType get initialGoalType => _detail?.goalType ?? HabitGoalType.build;

  HabitSchedule get initialSchedule =>
      _detail?.schedule ?? const HabitSchedule.daily();

  HabitSource get initialSource => _detail?.source ?? HabitSource.manual;

  int? get initialReminderMinutes => _detail?.reminderMinutes;

  int? get initialQuitDays => _detail?.quit?.targetDays;

  DateTime? get initialStartsOn => _detail?.startsOn;

  DateTime? get initialStartDate => _detail?.startDate;

  DateTime? get initialEndDate => _detail?.endDate;

  String? get _dateRangeTag {
    final detail = _detail;
    if (detail == null) return null;
    final today = _today;
    final end = detail.endDate;
    if (detail.startsOn.isAfter(today)) {
      return 'Starts ${AppDateUtils.shortMonthDay(detail.startsOn)}';
    }
    if (end == null) return null;
    return end.isBefore(today)
        ? 'Ended ${AppDateUtils.shortMonthDay(end)}'
        : 'Until ${AppDateUtils.shortMonthDay(end)}';
  }

  String _withDateRange(String rules) {
    final tag = _dateRangeTag;
    return tag == null ? rules : '$rules · $tag';
  }

  Future<void> saveHabit(HabitDraft draft) =>
      _run(() => _service.updateHabit(_habitId, draft));

  Future<void> deleteHabit() => _run(() async {
    await _service.deleteHabit(_habitId);
    await _service.saveDay(_today, [
      for (final habit in _snapshot.habitsFor(_today))
        if (habit.id != _habitId) habit,
    ], changedIds: const {});
  });

  Future<void> logProgress(double value) => _run(() {
    final habits = [
      for (final habit in _snapshot.habitsFor(_today))
        if (habit.id == _habitId)
          habit.copyWith(value: value < 0 ? 0 : value)
        else
          habit,
    ];
    return _service.saveDay(_today, habits, changedIds: {_habitId});
  });

  Future<void> _run(Future<void> Function() action) async {
    _actionMessage = null;
    try {
      await action();
    } on HabitException catch (e) {
      _actionMessage = e.message;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _nudges.dispose();
    _subscription?.cancel();
    super.dispose();
  }
}
