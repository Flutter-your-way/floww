import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/progress_state_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/widgets/charts/app_line_chart_point_label.dart';
import 'package:floww/core/achievements/models/streak_summary.dart';
import 'package:floww/core/achievements/services/achievements_service.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/core/progress/models/progress_view_data.dart';
import 'package:floww/core/progress/services/progress_service.dart';
import 'package:floww/core/progress/services/flow_score_report_builder.dart';
import 'package:floww/core/progress/services/progress_snapshot_builder.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/progress/models/wave_accuracy.dart';
import 'package:floww/core/progress/services/wave_accuracy_calculator.dart';
import 'package:floww/core/progress/view_models/flow_score_period_copy.dart';
import 'package:floww/config/constants/app_icons.dart';

class ProgressViewModel extends ChangeNotifier {
  ProgressViewModel(
    this._service, {
    this._builder = const ProgressSnapshotBuilder(),
    this._reportBuilder = const FlowScoreReportBuilder(),
    this._accuracyCalculator = const WaveAccuracyCalculator(),
    AchievementsService? achievementsService,
    DateTime Function()? clock,
  }) : _achievementsService = achievementsService ?? AchievementsService(),
       _clock = clock ?? DateTime.now {
    start();
  }

  static const int _weightGridStep = 10;
  static const int _weightAxisLabelCount = 5;

  final ProgressService _service;
  final ProgressSnapshotBuilder _builder;
  final FlowScoreReportBuilder _reportBuilder;
  final WaveAccuracyCalculator _accuracyCalculator;
  final AchievementsService _achievementsService;
  final DateTime Function() _clock;

  StreamSubscription<ProgressRecords>? _subscription;
  ProgressRecords _records = ProgressRecords.empty;
  ProgressSnapshot _snapshot = ProgressSnapshot.empty;
  List<DailyFlowEntry> _flowHistory = const [];
  Map<String, DailyFlowEntry> _flowDays = const {};
  FlowScorePeriod _flowPeriod = FlowScorePeriod.week;
  FlowScoreReport? _flowReport;
  bool _isLoading = true;
  String? _errorMessage;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  void start() {
    _subscription?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    _subscription = _service.watchRecords().listen(
      _onRecords,
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load your progress. Pull to try again.';
        notifyListeners();
      },
    );
  }

  Future<void> retry() async => start();

  void _onRecords(ProgressRecords records) {
    _records = records;
    final result = _builder.build(records);
    _snapshot = result.snapshot;
    _flowHistory = result.flowHistory;
    _flowDays = result.displayFlow;
    _flowReport = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  String get eyebrow => 'Your';

  String get title => 'Progress';

  int get streakDays => _snapshot.streakDays;

  StreakSummary get streakSummary =>
      _achievementsService.streakSummaryOf(_flowHistory);

  bool get isNewUser => !_snapshot.flowScore.hasScores;

  List<ProgressOverviewStat> get overviewStats => [
    ProgressOverviewStat(
      icon: AppIcons.bolt,
      label: 'AVERAGE FLOWW',
      value: '${_snapshot.averageFlow}',
      tone: ProgressTone.primary,
    ),
    ProgressOverviewStat(
      icon: AppIcons.streak,
      label: 'CURRENT STREAK',
      value: '${_snapshot.streakDays}d',
      tone: ProgressTone.accent,
    ),
    ProgressOverviewStat(
      icon: AppIcons.trendUp,
      label: 'COMPLETED WORKOUTS',
      value: '${_snapshot.completedWorkouts}',
      tone: ProgressTone.neutral,
    ),
  ];

  bool get showChecklist => _checklist.isNotEmpty;

  List<ProgressChecklistItem> get _checklist => _snapshot.checklist;

  List<ProgressChecklistItem> get checklist => List.unmodifiable(_checklist);

  int get completedChecklistCount =>
      _checklist.where((item) => item.isCompleted).length;

  String get checklistProgressLabel =>
      '$completedChecklistCount/${_checklist.length} completed';

  double get checklistProgress =>
      _checklist.isEmpty ? 0 : completedChecklistCount / _checklist.length;

  String get welcomeTitle => 'Welcome to your Progress hub';

  String get welcomeMessage =>
      'This is where all your hard work shows up. Log workouts, track habits '
      'and weigh in, and your charts will fill in as you go.';

  String get encouragementTitle => 'Every expert was once a beginner';

  String get encouragementMessage =>
      'Your progress charts will look amazing once you get going. Start small '
      'with one workout, one habit, one meal, and watch this page transform.';

  FlowScoreSummary get flowScore => _snapshot.flowScore;

  String get flowScoreTitle => 'FLOWW Score';

  String get weeklyRangeLabel => 'This Week';

  String get monthlyRangeLabel => 'Monthly';

  DateTime get today => _clock();

  Map<String, DailyFlowEntry> get flowDays => _flowDays;

  List<FlowScorePeriod> get flowPeriods => FlowScorePeriodCopy.periods;

  FlowScorePeriod get flowPeriod => _flowPeriod;

  String flowPeriodLabel(FlowScorePeriod period) =>
      FlowScorePeriodCopy.chipLabel(period);

  void selectFlowPeriod(FlowScorePeriod period) {
    if (period == _flowPeriod) return;
    _flowPeriod = period;
    _flowReport = null;
    notifyListeners();
  }

  FlowScoreReport get flowReport => _flowReport ??= _reportBuilder.build(
    flow: _flowDays,
    period: _flowPeriod,
    today: today,
  );

  String get flowRangeLabel => switch (_flowPeriod) {
    FlowScorePeriod.week => weeklyRangeLabel,
    FlowScorePeriod.month => AppDateUtils.monthName(flowReport.start),
    FlowScorePeriod.year => '${flowReport.start.year}',
  };

  String get flowScoreValueLabel => '${_snapshot.flowScore.score}';

  String get flowScoreDeltaLabel =>
      '${FlowScorePeriodCopy.signed(flowReport.delta)} this '
      '${FlowScorePeriodCopy.unit(_flowPeriod)}';

  bool get isFlowScoreImproving => flowReport.isImproving;

  String get flowBestLabel => FlowScorePeriodCopy.bestLabel(_flowPeriod);

  String get flowWorstLabel => FlowScorePeriodCopy.worstLabel(_flowPeriod);

  String get flowAverageLabel => FlowScorePeriodCopy.averageLabel();

  String get flowAverageCaption =>
      FlowScorePeriodCopy.relativeLabel(_flowPeriod, 0);

  String get flowReportLinkLabel => 'View full report';

  String get flowScoreEmptyTitle => 'No scores yet';

  String get flowScoreEmptyMessage => isNewUser
      ? 'Complete workouts and habits daily to earn your FLOWW Score. It '
            'updates every day.'
      : 'No scores this ${FlowScorePeriodCopy.unit(_flowPeriod)} yet. Log a '
            'workout, meal or habit to get on the board.';

  String get startWorkoutLabel => 'START A WORKOUT';

  WaveInsights? get insights => _snapshot.insights;

  String get insightsTitle => 'WAVE Insights';

  WaveAccuracy get accuracy => _accuracyCalculator.weekOf(
    sessions: _records.sessions,
    flowDays: _flowDays,
    weekStart: AppDateUtils.startOfWeek(_clock()),
  );

  bool get showAccuracy => accuracy.hasAnswers;

  String get accuracyTitle => 'WAVE Accuracy';

  String get accuracyValueLabel => _percentOf(accuracy.overall.share);

  String get accuracyCaption {
    final overall = accuracy.overall;
    final verdict = accuracy.meetsTarget
        ? 'On target'
        : 'Target ${_percentOf(WaveAccuracy.target)}';
    return '${overall.right} of ${overall.answered} days right · $verdict';
  }

  List<AccuracyRow> get accuracyRows => [
    for (final state in AppThemeMode.values)
      if (accuracy.of(state).answered > 0)
        AccuracyRow(
          label: state.name.toUpperCase(),
          value: '${accuracy.of(state).right}/${accuracy.of(state).answered}',
          progress: accuracy.of(state).share ?? 0,
        ),
  ];

  static String _percentOf(double? share) =>
      share == null ? '—' : '${(share * 100).round()}%';

  String get improvementLabel => 'Biggest improvement';

  String get weaknessLabel => 'Biggest weakness';

  WeightTracking get weight => _snapshot.weight;

  String get weightTitle => 'Weight Tracking';

  String get addWeightLabel => '+ Add New';

  String get unlogWeightLabel => 'Unlog';

  String get weightUnit => 'kg';

  String get weightValueLabel => weight.currentWeight.toStringAsFixed(2);

  String get weightChangeLabel =>
      '${weight.totalChange.abs().toStringAsFixed(1)} $weightUnit';

  bool get isLosingWeight => weight.totalChange <= 0;

  String get weightTargetLabel => 'Target';

  String get weightTargetValueLabel =>
      '${weight.targetWeight.toStringAsFixed(0)} $weightUnit';

  String get weightPaceLabel {
    final change = weight.weeklyChange;
    if (change == 0) {
      return 'Log another weigh-in this week to see your pace.';
    }
    final pace = change.abs().toStringAsFixed(1);
    final direction = change < 0 ? 'losing' : 'gaining';
    return 'You\'re $direction $pace$weightUnit/week · Keep it steady.';
  }

  String get weightEmptyTitle => 'Start logging your weight';

  String get weightEmptyMessage =>
      'Track your weight over time to see trends and measure progress toward '
      'your goal.';

  String get logWeightLabel => 'LOG FIRST WEIGHT';

  String get weightTargetPillLabel =>
      'Target weight: ${weight.targetWeight.toStringAsFixed(0)} $weightUnit';

  double get weightGoalProgress {
    if (!weight.hasEntries) return 0;
    final total = weight.startWeight - weight.targetWeight;
    if (total == 0) return 1;
    final achieved = weight.startWeight - weight.currentWeight;
    return (achieved / total).clamp(0.0, 1.0);
  }

  String get weightGoalProgressLabel =>
      '${(weightGoalProgress * 100).round()}%';

  List<double> get weightSamples => [
    for (final entry in weight.entries) entry.weight,
  ];

  List<AppLineChartPointLabel> get weightPointLabels => [
    for (final entry in weight.entries)
      AppLineChartPointLabel(
        value: '${entry.weight.toStringAsFixed(1)} $weightUnit',
        caption: AppDateUtils.monthDayYear(entry.date),
      ),
  ];

  double get weightAxisMin {
    if (!weight.hasEntries) return 0;
    final lowest = weightSamples.reduce(math.min);
    return ((lowest - _weightGridStep) / _weightGridStep).floor() *
        _weightGridStep.toDouble();
  }

  double get weightAxisMax {
    if (!weight.hasEntries) return 0;
    final highest = weightSamples.reduce(math.max);
    return ((highest + _weightGridStep) / _weightGridStep).ceil() *
        _weightGridStep.toDouble();
  }

  List<String> get weightAxisLabels {
    if (!weight.hasEntries) return const [];
    return [
      for (
        var value = weightAxisMax;
        value >= weightAxisMin;
        value -= _weightGridStep
      )
        value.toStringAsFixed(0),
    ];
  }

  List<String> get weightDateLabels {
    final entries = weight.entries;
    if (entries.isEmpty) return const [];
    final step = math.max(1, (entries.length / _weightAxisLabelCount).round());
    return [
      for (var index = 0; index < entries.length; index += step)
        AppDateUtils.shortMonthDay(entries[index].date),
    ];
  }

  WorkoutVolume get volume => _snapshot.volume;

  String get volumeTitle => 'Workout Volume';

  String get volumeSummaryLabel =>
      '${_snapshot.volume.sessionCount} sessions this week · '
      '${_snapshot.volume.totalSets} sets total';

  String get volumeEmptyTitle => 'No workouts logged yet';

  String get volumeEmptyMessage =>
      'Every session you complete will appear here as a volume bar, building '
      'your weekly picture.';

  String get logWorkoutLabel => 'LOG A WORKOUT';

  List<HabitConsistencyItem> get habits => _snapshot.habits;

  String get habitsTitle => 'Habit Consistency';

  String get habitsPeriodLabel => 'This week';

  List<String> get habitDayLabels => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  String habitCountLabel(int done, int total) => '$done/$total';

  int get habitTodayIndex => DateTime.now().weekday - 1;

  double get habitWeekProgress {
    final target = _snapshot.habits.fold<int>(
      0,
      (sum, habit) => sum + habit.targetDays,
    );
    if (target == 0) return 0;
    final done = _snapshot.habits.fold<int>(
      0,
      (sum, habit) => sum + habit.completedDays,
    );
    return (done / target).clamp(0.0, 1.0);
  }

  String get habitWeekPercentLabel => '${(habitWeekProgress * 100).round()}%';

  String get habitWeekCaption => 'Weekly goal';

  bool get hasHabitData =>
      _snapshot.habits.any((habit) => habit.completedDays > 0);

  String get strongestHabitLabel => 'Strongest';

  String get weakestHabitLabel => 'Needs focus';

  String? get strongestHabit => hasHabitData
      ? _snapshot.habits
            .reduce(
              (best, habit) =>
                  habit.completedDays > best.completedDays ? habit : best,
            )
            .label
      : null;

  String? get weakestHabit => hasHabitData
      ? _snapshot.habits
            .reduce(
              (worst, habit) =>
                  habit.completedDays < worst.completedDays ? habit : worst,
            )
            .label
      : null;

  List<PersonalRecord> get records => _snapshot.records;

  String get recordsTitle => 'Personal Records';

  bool get showRecords => _snapshot.records.isNotEmpty;

  String get logWeightTitle => 'Log Weight';

  String get logWeightHint => 'Enter weight in $weightUnit';

  String get saveWeightLabel => 'Save Changes';

  bool canLogWeight(String input) {
    final weight = double.tryParse(input.trim());
    return weight != null && weight > 0;
  }

  Future<String?> logWeight(String input) async {
    final weight = double.tryParse(input.trim());
    if (weight == null || weight <= 0) return 'Enter a valid weight.';
    try {
      await _service.addWeightLog(weight, DateTime.now());
      return null;
    } on ProgressException catch (e) {
      return e.message;
    }
  }

  String get unlogWeightTitle => 'Unlog Weight';

  String get unlogWeightSubtitle =>
      'Remove a weigh-in you logged by mistake. This cannot be undone.';

  String get unlogWeightEmptyMessage => 'You have no weigh-ins to remove yet.';

  String get unlogWeightConfirmTitle => 'Remove this weigh-in?';

  String unlogWeightConfirmMessage(WeightHistoryItem item) =>
      'This deletes your ${item.valueLabel} entry from ${item.dateLabel}. '
      'Your other weigh-ins stay in your history.';

  String get unlogWeightConfirmLabel => 'Remove';

  String get unlogWeightCancelLabel => 'Keep';

  bool get canUnlogWeight => weight.hasEntries;

  List<WeightHistoryItem> get weightHistory {
    final entries = weight.entries;
    return [
      for (var index = entries.length - 1; index >= 0; index -= 1)
        WeightHistoryItem(
          id: entries[index].id,
          valueLabel: '${entries[index].weight.toStringAsFixed(1)} $weightUnit',
          dateLabel: AppDateUtils.monthDay(entries[index].date),
          isLatest: index == entries.length - 1,
        ),
    ];
  }

  Future<String?> unlogWeight(String id) async {
    try {
      await _service.deleteWeightLog(id);
      return null;
    } on ProgressException catch (e) {
      return e.message;
    }
  }

  Future<void> toggleChecklistItem(String id) async {
    final item = _checklist.where((item) => item.id == id).firstOrNull;
    if (item == null) return;
    final completed = {..._records.state.completedChecklistIds};
    if (item.isCompleted) {
      completed.remove(id);
    } else {
      completed.add(id);
    }
    await _saveState(
      ProgressState(
        completedChecklistIds: completed,
        isChecklistDismissed: _records.state.isChecklistDismissed,
      ),
    );
  }

  Future<void> dismissChecklist() async {
    if (_records.state.isChecklistDismissed) return;
    await _saveState(
      ProgressState(
        completedChecklistIds: _records.state.completedChecklistIds,
        isChecklistDismissed: true,
      ),
    );
  }

  Future<void> _saveState(ProgressState state) async {
    _records = ProgressRecords(
      weights: _records.weights,
      sessions: _records.sessions,
      habitDays: _records.habitDays,
      storedFlow: _records.storedFlow,
      nutrition: _records.nutrition,
      state: state,
      goals: _records.goals,
    );
    _snapshot = _builder.build(_records).snapshot;
    notifyListeners();
    await _service.saveState(state);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
