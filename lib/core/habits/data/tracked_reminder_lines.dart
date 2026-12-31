import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/habits/data/habit_nudge_lines.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_nudge.dart';
import 'package:floww/core/habits/models/tracked_reminder.dart';

class TrackedReminderLines {
  TrackedReminderLines._();

  static const String _value = TrackedReminder.valueToken;
  static const String _left = TrackedReminder.leftToken;

  static ReminderCopy idle(
    HabitSource source,
    HabitMetric metric,
    double goal,
  ) {
    final target = _goal(metric, goal);
    return switch (source) {
      HabitSource.sleep => ReminderCopy(
        title: 'Your sleep goal',
        body:
            'You are aiming for $target a night. Open FLOWW to see last '
            'night.',
      ),
      HabitSource.water => ReminderCopy(
        title: 'Water today',
        body: 'Your goal is $target. Log each glass as you go.',
      ),
      HabitSource.workout => ReminderCopy(
        title: 'Your workout today',
        body: 'Your goal is $target. Ready whenever you are.',
      ),
      _ => ReminderCopy(
        title: 'Your steps today',
        body: 'Your goal is $target. Open FLOWW to see your live count.',
      ),
    };
  }

  static ReminderCopy progress(
    HabitSource source,
    HabitMetric metric,
    double goal,
  ) {
    final target = _goal(metric, goal);
    final unit = _unit(metric);
    return switch (source) {
      HabitSource.sleep => ReminderCopy(
        title: '$_value$unit of sleep last night',
        body:
            '$_left$unit short of your $target goal. An earlier night will '
            'help.',
      ),
      HabitSource.water => ReminderCopy(
        title: '$_value$unit of water so far today',
        body: '$_left$unit to go for your $target goal. Got a glass nearby?',
      ),
      HabitSource.workout => ReminderCopy(
        title: metric == HabitMetric.sessions
            ? '$_value of $target done today'
            : '$_value$unit of training so far today',
        body: '$_left to go for your goal of $target. Finish strong.',
      ),
      _ => ReminderCopy(
        title: '$_value steps so far today',
        body:
            '$_left to go for your goal of $target at last check. Got time '
            'for a short walk?',
      ),
    };
  }

  static ReminderCopy done(
    HabitSource source,
    HabitMetric metric,
    double goal,
  ) {
    final target = _goal(metric, goal);
    final unit = _unit(metric);
    return switch (source) {
      HabitSource.sleep => ReminderCopy(
        title: '$_value$unit of sleep last night',
        body: 'You hit your $target goal. Keep the same bedtime tonight.',
      ),
      HabitSource.water => ReminderCopy(
        title: '$_value$unit of water today',
        body: 'You hit your $target goal. Nice work today.',
      ),
      HabitSource.workout => ReminderCopy(
        title: 'Workout done today',
        body: 'You hit your goal of $target. Now recover well.',
      ),
      _ => ReminderCopy(
        title: '$_value steps today',
        body: 'You hit your goal of $target. Nice work today.',
      ),
    };
  }

  static ReminderCopy streakIdle(HabitNudge nudge) => ReminderCopy(
    title: HabitNudgeLines.protectionTitle([nudge]),
    body: HabitNudgeLines.protectionBody([nudge]),
  );

  static ReminderCopy streakProgress(
    HabitNudge nudge,
    HabitSource source,
    HabitMetric metric,
  ) => ReminderCopy(
    title: HabitNudgeLines.protectionTitle([nudge]),
    body: switch (source) {
      HabitSource.steps =>
        '$_left steps to go at last check. A short walk keeps the run going.',
      HabitSource.water =>
        '$_left${_unit(metric)} of water to go. A few glasses keep the run '
            'going.',
      _ => HabitNudgeLines.protectionBody([nudge]),
    },
  );

  static String partial(HabitMetric metric, double value, double goal) =>
      '${_amount(metric, value)}${_unit(metric)} of ${_goal(metric, goal)} '
      'done so far today. Finish it off when you can.';

  static String _unit(HabitMetric metric) => switch (metric) {
    HabitMetric.hours => 'h',
    HabitMetric.liters => 'L',
    HabitMetric.minutes => ' min',
    HabitMetric.steps => ' steps',
    HabitMetric.sessions => '',
  };

  static String _amount(HabitMetric metric, double value) => switch (metric) {
    HabitMetric.steps ||
    HabitMetric.minutes => NumberFormatter.grouped(value.round()),
    _ => NumberFormatter.trimmed(value),
  };

  static String _goal(HabitMetric metric, double goal) {
    final amount = _amount(metric, goal);
    if (metric != HabitMetric.sessions) return '$amount${_unit(metric)}';
    return '$amount ${goal == 1 ? 'session' : 'sessions'}';
  }
}
