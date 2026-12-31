import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/dates/day_rollover_timer.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/health/models/health_day_totals.dart';
import 'package:floww/core/health/models/health_snapshot.dart';
import 'package:floww/core/health/providers/health_provider.dart';

class HabitSourceValues {
  const HabitSourceValues({this.steps = 0, this.sleepMinutes = 0});

  static const double _minutesPerHour = 60;
  static const Set<HabitSource> deviceSources = {
    HabitSource.steps,
    HabitSource.sleep,
  };

  factory HabitSourceValues.of({
    required DateTime day,
    required HealthSnapshot health,
  }) {
    final syncedAt = health.syncedAt;
    final hasHealth = syncedAt != null && AppDateUtils.isSameDay(syncedAt, day);

    return HabitSourceValues(
      steps: hasHealth ? health.steps.toDouble() : 0,
      sleepMinutes: hasHealth ? health.sleepMinutes.toDouble() : 0,
    );
  }

  factory HabitSourceValues.ofDay(HealthDayTotals day) => HabitSourceValues(
    steps: day.steps.toDouble(),
    sleepMinutes: day.sleepMinutes.toDouble(),
  );

  final double steps;
  final double sleepMinutes;

  double valueFor(HabitSource source, HabitMetric metric) => switch (source) {
    HabitSource.steps => steps,
    HabitSource.sleep =>
      metric == HabitMetric.minutes
          ? sleepMinutes
          : sleepMinutes / _minutesPerHour,
    _ => 0,
  };
}

class HabitSourceSync {
  HabitSourceSync(this._health, {HabitService? habitService})
    : _habitService = habitService ?? HabitService();

  static const double _tolerance = 0.01;
  static const int _catchUpDays = 14;

  final HealthProvider _health;
  final HabitService _habitService;

  DayRolloverTimer? _dayRollover;
  AppLifecycleListener? _lifecycle;
  StreamSubscription<HabitRecords>? _subscription;
  HabitRecords? _records;
  DateTime _day = AppDateUtils.dateOnly(DateTime.now());
  bool _isSaving = false;
  bool _hasPendingSync = false;
  DateTime? _caughtUpOn;

  void start() {
    _health.addListener(_onHealthChanged);
    _dayRollover = DayRolloverTimer(_onNewDay);
    _lifecycle = AppLifecycleListener(onResume: onResume);
    _subscribe();
  }

  @visibleForTesting
  void onResume() {
    _dayRollover?.cancel();
    _dayRollover = DayRolloverTimer(_onNewDay);
    if (!AppDateUtils.isSameDay(_day, DateTime.now())) {
      _onNewDay();
      return;
    }
    unawaited(_health.refresh());
  }

  void _subscribe() {
    _subscription?.cancel();
    _subscription = _habitService.watchRecords().listen(
      (records) {
        _records = records;
        unawaited(_sync());
      },
      onError: (Object error) => debugPrint('Habit source sync failed: $error'),
    );
  }

  void _onHealthChanged() => unawaited(_sync());

  void _onNewDay() {
    _day = AppDateUtils.dateOnly(DateTime.now());
    _records = null;
    _subscribe();
    unawaited(_health.refresh());
  }

  @visibleForTesting
  static ({List<Habit> updated, Set<String> changedIds}) applyTo(
    List<Habit> habits,
    HabitSourceValues values,
  ) {
    final changedIds = <String>{};
    final updated = <Habit>[];
    for (final habit in habits) {
      final isDeviceSource =
          HabitSourceValues.deviceSources.contains(habit.source) &&
          !habit.isLimit;
      final synced = isDeviceSource
          ? values.valueFor(habit.source, habit.metric)
          : 0.0;
      if (synced > habit.value + _tolerance) {
        changedIds.add(habit.id);
        updated.add(habit.copyWith(value: synced));
      } else {
        updated.add(habit);
      }
    }
    return (updated: updated, changedIds: changedIds);
  }

  Future<void> _catchUp(HabitRecords records) async {
    final uid = _habitService.userId;
    final snapshot = HabitSnapshot.of(records);
    final days = await _health.pastDays(_catchUpDays);
    if (days.isEmpty) _caughtUpOn = null;
    for (final day in days) {
      if (!day.hasData) continue;
      final (:updated, :changedIds) = applyTo(
        snapshot.habitsFor(day.date),
        HabitSourceValues.ofDay(day),
      );
      if (changedIds.isEmpty) continue;
      if (_habitService.userId != uid) return;
      try {
        await _habitService.raiseDay(day.date, updated, changedIds);
      } on HabitException catch (e) {
        debugPrint('Habit catch up failed: ${e.message}');
        _caughtUpOn = null;
        return;
      }
    }
  }

  Future<void> _sync() async {
    final records = _records;
    if (records == null) return;
    if (_isSaving) {
      _hasPendingSync = true;
      return;
    }

    final today = AppDateUtils.dateOnly(DateTime.now());
    if (_health.isConnected && _caughtUpOn != today) {
      _caughtUpOn = today;
      unawaited(_catchUp(records));
    }
    final values = HabitSourceValues.of(day: today, health: _health.snapshot);
    final (:updated, :changedIds) = applyTo(
      HabitSnapshot.of(records).habitsFor(today),
      values,
    );
    if (changedIds.isEmpty) return;

    _isSaving = true;
    try {
      await _habitService.saveDay(today, updated, changedIds: changedIds);
    } on HabitException catch (e) {
      debugPrint('Habit source save failed: ${e.message}');
    } finally {
      _isSaving = false;
    }

    if (_hasPendingSync) {
      _hasPendingSync = false;
      await _sync();
    }
  }

  void dispose() {
    _health.removeListener(_onHealthChanged);
    _dayRollover?.cancel();
    _lifecycle?.dispose();
    _subscription?.cancel();
  }
}
