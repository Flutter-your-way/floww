import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:floww/config/utils/notifications/notification_tones.dart';
import 'package:floww/config/entities/habit_day_log_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/dates/day_rollover_timer.dart';
import 'package:floww/config/utils/streams/combine_latest.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/data/habit_nudge_lines.dart';
import 'package:floww/core/habits/data/tracked_reminder_lines.dart';
import 'package:floww/core/habits/models/habit_definition.dart';
import 'package:floww/core/habits/models/habit_nudge.dart';
import 'package:floww/core/habits/models/habit_reminder.dart';
import 'package:floww/core/habits/models/tracked_reminder.dart';
import 'package:floww/core/habits/services/habit_nudge_engine.dart';
import 'package:floww/core/habits/services/habit_reminder_service.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';
import 'package:floww/core/settings/models/settings_view_data.dart';
import 'package:floww/core/settings/services/settings_service.dart';

class HabitReminderProvider {
  HabitReminderProvider({
    HabitService? habitService,
    SettingsService? settingsService,
    HabitReminderService? reminderService,
  }) : _habitService = habitService ?? HabitService(),
       _settingsService = settingsService ?? SettingsService(),
       _reminderService = reminderService ?? HabitReminderService();

  static const String notificationId = 'habit_reminder';
  static const String protectionId = 'habit_streak_protection';
  static const String comebackId = 'habit_comeback';
  static const String bundleId = 'habit_bundle';
  static const int _horizonDays = 15;
  static const int _historyDays = 120;
  static const int _maxScheduled = 48;
  static const int _maxPerDay = 4;
  static const int _protectionMinutes = 20 * Duration.minutesPerHour;
  static const int _protectionLeadMinutes = 2 * Duration.minutesPerHour;
  static const int _comebackMinutes = 10 * Duration.minutesPerHour;
  static const String _buildBody =
      'Hey, got a few minutes for this today? It all adds up.';
  static const String _limitBody =
      "Quick check-in. How's it going staying under your limit today?";
  static const String _quitBody =
      "You've got this. Every clean day counts, and today's one more.";

  final HabitService _habitService;
  final SettingsService _settingsService;
  final HabitReminderService _reminderService;

  StreamSubscription<String?>? _userWatch;
  StreamSubscription<List<Object?>>? _dataWatch;
  Future<void> _queue = Future.value();
  String? _lastSignature;
  List<HabitReminder> _lastReminders = const [];
  HabitRecords? _records;
  NotificationSettings? _settings;
  DayRolloverTimer? _dayRollover;
  AppLifecycleListener? _lifecycle;

  void start() {
    _dayRollover ??= DayRolloverTimer(_replan);
    _lifecycle ??= AppLifecycleListener(onResume: _onResume);
    NotificationTones.selected.addListener(_onToneChanged);
    _userWatch ??= _habitService.watchUserId().listen(
      _onUser,
      onError: (Object error) =>
          debugPrint('habit reminder user watch failed: $error'),
    );
  }

  void _onResume() {
    _dayRollover?.cancel();
    _dayRollover = DayRolloverTimer(_replan);
    _replan();
  }

  void _onToneChanged() {
    _lastSignature = null;
    _apply(_lastReminders);
  }

  void dispose() {
    NotificationTones.selected.removeListener(_onToneChanged);
    _userWatch?.cancel();
    _dataWatch?.cancel();
    _dayRollover?.cancel();
    _lifecycle?.dispose();
  }

  void _onUser(String? uid) {
    _dataWatch?.cancel();
    _dataWatch = null;
    _records = null;
    _settings = null;
    if (uid == null) {
      _apply(const []);
      return;
    }
    _dataWatch =
        combineLatest([
          _habitService.watchRecords(days: _historyDays),
          _settingsService.watchNotifications(),
        ]).listen(
          (values) {
            _records = values[0]! as HabitRecords;
            _settings = values[1]! as NotificationSettings;
            _replan();
          },
          onError: (Object error) =>
              debugPrint('habit reminder watch failed: $error'),
        );
  }

  void _replan() {
    final records = _records;
    final settings = _settings;
    if (records == null || settings == null) return;
    _apply(
      settings.master.isEnabled
          ? plan(
              records,
              DateTime.now(),
              reminders: _isEnabled(settings, notificationId),
              protection: _isEnabled(settings, protectionId),
              comeback: _isEnabled(settings, comebackId),
            )
          : const [],
    );
  }

  bool _isEnabled(NotificationSettings settings, String id) {
    for (final section in settings.sections) {
      for (final item in section.items) {
        if (item.id == id) return item.isEnabled;
      }
    }
    return true;
  }

  void _apply(List<HabitReminder> reminders) {
    final signature = [
      for (final reminder in reminders)
        '${reminder.habitId}|${reminder.title}|${reminder.body}|'
            '${reminder.at.millisecondsSinceEpoch}|'
            '${reminder.tracked?.toJson()}',
    ].join(',');
    _lastReminders = reminders;
    if (signature == _lastSignature) return;
    _lastSignature = signature;
    _queue = _queue.then((_) => _reminderService.replaceAll(reminders));
  }

  @visibleForTesting
  static List<HabitReminder> plan(
    HabitRecords records,
    DateTime now, {
    bool reminders = true,
    bool protection = true,
    bool comeback = true,
  }) {
    final today = AppDateUtils.dateOnly(now);
    final todayLog = records.days
        .where((day) => AppDateUtils.isSameDay(day.date, today))
        .firstOrNull;
    final nudges = protection || comeback
        ? HabitNudgeEngine.detect(HabitSnapshot.of(records, today: today))
        : const <HabitNudge>[];
    final comebacks = {
      for (final nudge in nudges)
        if (comeback && nudge.kind == HabitNudgeKind.comeback)
          nudge.habitId: nudge,
    };
    final planned = <HabitReminder>[];
    final remindedToday = <String, DateTime>{};
    for (final habit in reminders ? records.habits : <HabitDefinition>[]) {
      final minutes = habit.reminderMinutes;
      if (minutes == null || habit.isArchived) continue;
      if (_isTracked(habit)) {
        final daily = _trackedPlan(habit, minutes, today, now, todayLog);
        planned.addAll(daily);
        for (final reminder in daily) {
          if (AppDateUtils.isSameDay(reminder.at, today)) {
            remindedToday[habit.id] = reminder.at;
          }
        }
        continue;
      }
      for (var offset = 0; offset < _horizonDays; offset++) {
        final day = AppDateUtils.addDays(today, offset);
        if (!habit.loggedWithin(day)) continue;
        if (!habit.schedule.isScheduledOn(day)) continue;
        if (offset == 0 && _isDone(habit, todayLog)) continue;
        final at = _at(day, minutes);
        if (!at.isAfter(now)) continue;
        final nudge = offset == 0 ? comebacks[habit.id] : null;
        if (offset == 0) remindedToday[habit.id] = at;
        final usual = ReminderCopy(title: habit.title, body: _bodyOf(habit));
        planned.add(
          HabitReminder(
            habitId: habit.id,
            title: nudge == null
                ? usual.title
                : HabitNudgeLines.comebackTitle([nudge]),
            body: nudge != null
                ? HabitNudgeLines.comebackBody([nudge])
                : offset == 0
                ? _todayBodyOf(habit, todayLog)
                : usual.body,
            at: at,
            tracked: TrackedReminder.recurring(
              habitId: habit.id,
              copy: usual,
              until: habit.endDate,
            ),
          ),
        );
      }
    }

    final bundled = _bundle(planned);

    final protectAt = _at(today, _protectionMinutes);
    final protectLead = protectAt.subtract(
      const Duration(minutes: _protectionLeadMinutes),
    );
    final atRisk = [
      for (final nudge in nudges)
        if (protection &&
            nudge.kind == HabitNudgeKind.protection &&
            !(remindedToday[nudge.habitId]?.isAfter(protectLead) ?? false))
          nudge,
    ];
    if (atRisk.isNotEmpty && protectAt.isAfter(now)) {
      bundled.add(_protection(atRisk, records.habits, todayLog, protectAt));
    }

    final silentComebacks = [
      for (final nudge in comebacks.values)
        if (!remindedToday.containsKey(nudge.habitId)) nudge,
    ];
    final comebackAt = _at(today, _comebackMinutes);
    if (silentComebacks.isNotEmpty && comebackAt.isAfter(now)) {
      bundled.add(
        HabitReminder(
          habitId: comebackId,
          title: HabitNudgeLines.comebackTitle(silentComebacks),
          body: HabitNudgeLines.comebackBody(silentComebacks),
          at: comebackAt,
        ),
      );
    }

    return _capPerDay(bundled).take(_maxScheduled).toList();
  }

  static bool _isTracked(HabitDefinition habit) =>
      habit.goalType == HabitGoalType.build &&
      TrackedReminder.supports(habit.source, habit.metric);

  static double _loggedOf(HabitDefinition habit, HabitDayLog? log) =>
      log?.entryOf(habit.id)?.value ?? 0;

  static List<HabitReminder> _trackedPlan(
    HabitDefinition habit,
    int minutes,
    DateTime today,
    DateTime now,
    HabitDayLog? todayLog,
  ) {
    final reminders = <HabitReminder>[];
    for (var offset = 0; offset < _horizonDays; offset++) {
      final day = AppDateUtils.addDays(today, offset);
      if (!habit.loggedWithin(day)) continue;
      if (!habit.schedule.isScheduledOn(day)) continue;
      final at = _at(day, minutes);
      if (!at.isAfter(now)) continue;
      reminders.add(
        HabitReminder.tracked(
          TrackedReminder(
            habitId: habit.id,
            source: habit.source,
            metric: habit.metric,
            goal: habit.target,
            logged: offset == 0 ? _loggedOf(habit, todayLog) : 0,
            isDaily: true,
            until: habit.endDate,
            idle: TrackedReminderLines.idle(
              habit.source,
              habit.metric,
              habit.target,
            ),
            progress: TrackedReminderLines.progress(
              habit.source,
              habit.metric,
              habit.target,
            ),
            done: TrackedReminderLines.done(
              habit.source,
              habit.metric,
              habit.target,
            ),
          ),
          habitId: habit.id,
          at: at,
        ),
      );
    }
    return reminders;
  }

  static HabitReminder _protection(
    List<HabitNudge> atRisk,
    List<HabitDefinition> habits,
    HabitDayLog? todayLog,
    DateTime at,
  ) {
    final trackedById = {
      for (final habit in habits)
        if (_isTracked(habit)) habit.id: habit,
    };
    final manual = [
      for (final nudge in atRisk)
        if (!trackedById.containsKey(nudge.habitId)) nudge,
    ];
    if (manual.isNotEmpty) {
      return HabitReminder(
        habitId: protectionId,
        title: HabitNudgeLines.protectionTitle(manual),
        body: HabitNudgeLines.protectionBody(manual),
        at: at,
      );
    }
    final nudge = atRisk.first;
    final habit = trackedById[nudge.habitId]!;
    final idle = TrackedReminderLines.streakIdle(nudge);
    return HabitReminder.tracked(
      TrackedReminder(
        habitId: habit.id,
        source: habit.source,
        metric: habit.metric,
        goal: habit.target,
        logged: _loggedOf(habit, todayLog),
        isDaily: false,
        idle: idle,
        progress: TrackedReminderLines.streakProgress(
          nudge,
          habit.source,
          habit.metric,
        ),
        done: idle,
      ),
      habitId: protectionId,
      at: at,
    );
  }

  static DateTime _at(DateTime day, int minutes) => DateTime(
    day.year,
    day.month,
    day.day,
    minutes ~/ Duration.minutesPerHour,
    minutes % Duration.minutesPerHour,
  );

  static List<HabitReminder> _bundle(List<HabitReminder> reminders) {
    final byTime = <DateTime, List<HabitReminder>>{};
    for (final reminder in reminders) {
      if (_isLive(reminder)) continue;
      byTime.putIfAbsent(reminder.at, () => []).add(reminder);
    }
    return [
      for (final reminder in reminders)
        if (_isLive(reminder)) reminder,
      for (final entry in byTime.entries)
        if (entry.value.length == 1)
          entry.value.single
        else
          _bundleOf(entry.key, entry.value),
    ];
  }

  static HabitReminder _bundleOf(DateTime at, List<HabitReminder> reminders) {
    final ends = [for (final reminder in reminders) ?reminder.tracked?.until]
      ..sort();
    return HabitReminder(
      habitId: bundleId,
      title: HabitNudgeLines.bundleTitle(reminders.length),
      body: HabitNudgeLines.bundleBody([
        for (final reminder in reminders) reminder.title,
      ]),
      at: at,
      tracked: TrackedReminder.recurring(
        habitId: '${bundleId}_${at.hour}_${at.minute}',
        copy: ReminderCopy(
          title: HabitNudgeLines.bundleTitle(reminders.length),
          body: HabitNudgeLines.bundleBody([
            for (final reminder in reminders)
              reminder.tracked?.idle.title ?? reminder.title,
          ]),
        ),
        until: ends.firstOrNull,
      ),
    );
  }

  static bool _isLive(HabitReminder reminder) =>
      reminder.tracked?.isLive ?? false;

  static List<HabitReminder> _capPerDay(List<HabitReminder> reminders) {
    final byDay = <String, List<HabitReminder>>{};
    for (final reminder in reminders) {
      byDay
          .putIfAbsent(AppDateUtils.dateKey(reminder.at), () => [])
          .add(reminder);
    }
    final kept = <HabitReminder>[];
    for (final day in byDay.values) {
      final ranked = [...day]
        ..sort((a, b) {
          final byPriority = _priorityOf(a).compareTo(_priorityOf(b));
          return byPriority != 0 ? byPriority : a.at.compareTo(b.at);
        });
      kept.addAll(ranked.take(_maxPerDay));
    }
    return kept..sort((a, b) => a.at.compareTo(b.at));
  }

  static int _priorityOf(HabitReminder reminder) => switch (reminder.habitId) {
    protectionId => 0,
    comebackId => 1,
    _ => _isLive(reminder) ? 2 : 3,
  };

  static bool _isDone(HabitDefinition habit, HabitDayLog? todayLog) {
    if (habit.goalType == HabitGoalType.limit) return false;
    return todayLog?.entryOf(habit.id)?.isCompleted ?? false;
  }

  static String _todayBodyOf(HabitDefinition habit, HabitDayLog? todayLog) {
    final value = _loggedOf(habit, todayLog);
    return habit.goalType == HabitGoalType.build && value > 0
        ? TrackedReminderLines.partial(habit.metric, value, habit.target)
        : _bodyOf(habit);
  }

  static String _bodyOf(HabitDefinition habit) {
    final description = habit.description?.trim();
    if (description != null && description.isNotEmpty) return description;
    if (habit.isQuit) return _quitBody;
    return habit.goalType == HabitGoalType.limit ? _limitBody : _buildBody;
  }
}
