import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/core/habits/models/habit_period.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/habits/view_models/habit_period_calendar.dart';

class HabitCalendarViewModel extends ChangeNotifier {
  HabitCalendarViewModel(this._service, DateTime date)
    : _calendar = HabitPeriodCalendar(focus: date) {
    start();
  }

  final HabitService _service;
  final HabitPeriodCalendar _calendar;

  StreamSubscription<HabitRecords>? _subscription;
  HabitSnapshot _snapshot = HabitSnapshot.empty;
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
      (records) {
        _snapshot = HabitSnapshot.of(records);
        _calendar.update(_snapshot);
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load your calendar. Please try again.';
        notifyListeners();
      },
    );
  }

  Future<void> retry() async => start();

  String get title => 'Habit Calendar';

  String get progressTitle => 'Habit Progress';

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

  String get bestStreakValue => '${_snapshot.stats.longestStreakDays}';

  String get bestStreakUnit => 'days';

  String get topHabitTitle {
    final streaks = _snapshot.habitStreaks();
    if (streaks.isEmpty) return '—';
    return streaks
        .reduce((best, streak) => streak.days > best.days ? streak : best)
        .title;
  }

  List<HabitStreakItem> get streaks => [
    for (final streak in _snapshot.habitStreaks())
      HabitStreakItem(title: streak.title, daysLabel: '${streak.days}'),
  ];

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
