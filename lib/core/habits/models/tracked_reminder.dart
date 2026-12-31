import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/habits/models/habit.dart';

class ReminderCopy {
  const ReminderCopy({required this.title, required this.body});

  final String title;
  final String body;

  Map<String, dynamic> toJson() => {'title': title, 'body': body};
}

class TrackedReminder {
  const TrackedReminder({
    required this.habitId,
    required this.source,
    required this.metric,
    required this.goal,
    required this.logged,
    required this.isDaily,
    required this.idle,
    required this.progress,
    required this.done,
    this.until,
  });

  const TrackedReminder.recurring({
    required this.habitId,
    required ReminderCopy copy,
    this.until,
  }) : source = HabitSource.manual,
       metric = HabitMetric.sessions,
       goal = 0,
       logged = 0,
       isDaily = true,
       idle = copy,
       progress = copy,
       done = copy;

  static const String valueToken = '{value}';
  static const String leftToken = '{left}';
  static const int _tenths = 10;

  static bool supports(HabitSource source, HabitMetric metric) =>
      switch (source) {
        HabitSource.steps => metric == HabitMetric.steps,
        HabitSource.water => metric == HabitMetric.liters,
        HabitSource.sleep =>
          metric == HabitMetric.hours || metric == HabitMetric.minutes,
        HabitSource.workout =>
          metric == HabitMetric.hours ||
              metric == HabitMetric.minutes ||
              metric == HabitMetric.sessions,
        HabitSource.manual => false,
      };

  final String habitId;
  final HabitSource source;
  final HabitMetric metric;
  final double goal;
  final double logged;
  final bool isDaily;
  final ReminderCopy idle;
  final ReminderCopy progress;
  final ReminderCopy done;
  final DateTime? until;

  bool get isLive => supports(source, metric);

  bool get isDone => goal > 0 && logged >= goal;

  int get _decimals =>
      metric == HabitMetric.hours || metric == HabitMetric.liters ? 1 : 0;

  int get _readingsPerUnit =>
      metric == HabitMetric.hours ? Duration.minutesPerHour : 1;

  ReminderCopy get current {
    if (logged <= 0) return idle;
    final copy = isDone ? done : progress;
    return ReminderCopy(title: _fill(copy.title), body: _fill(copy.body));
  }

  String _fill(String template) {
    final shown = _floored(logged);
    final left = goal > shown ? goal - shown : 0.0;
    return template
        .replaceAll(valueToken, _format(shown))
        .replaceAll(leftToken, _format(left));
  }

  double _floored(double value) => _decimals == 0
      ? value.floorToDouble()
      : (value * _tenths).floorToDouble() / _tenths;

  String _format(double value) => _decimals == 0
      ? NumberFormatter.grouped(value.round())
      : NumberFormatter.trimmed(value);

  Map<String, dynamic> toJson() => {
    'habitId': habitId,
    'source': source.name,
    'goal': goal,
    'logged': logged,
    'readingsPerUnit': _readingsPerUnit,
    'decimals': _decimals,
    'isDaily': isDaily,
    'idle': idle.toJson(),
    'progress': progress.toJson(),
    'done': done.toJson(),
    if (until != null) 'until': AppDateUtils.dateKey(until!),
  };
}
