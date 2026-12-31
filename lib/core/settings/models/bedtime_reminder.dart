import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';

class BedtimeReminder {
  const BedtimeReminder({required this.bedtimeMinutes, this.sleepGoalHours});

  static const int leadMinutes = 30;

  final int bedtimeMinutes;
  final double? sleepGoalHours;

  int get minutes =>
      (bedtimeMinutes - leadMinutes + Duration.minutesPerDay) %
      Duration.minutesPerDay;

  String get title =>
      'Bedtime at ${AppDateUtils.time(_at(DateTime.now(), bedtimeMinutes))}';

  String get body {
    final goal = sleepGoalHours;
    return goal == null || goal <= 0
        ? 'Time to start winding down. A steady bedtime helps you recover.'
        : 'Start winding down now so you can get your '
              '${NumberFormatter.trimmed(goal)}h of sleep.';
  }

  DateTime nextAfter(DateTime now) {
    final today = _at(now, minutes);
    return today.isAfter(now)
        ? today
        : _at(AppDateUtils.addDays(AppDateUtils.dateOnly(now), 1), minutes);
  }

  static DateTime _at(DateTime day, int minutes) => DateTime(
    day.year,
    day.month,
    day.day,
    minutes ~/ Duration.minutesPerHour,
    minutes % Duration.minutesPerHour,
  );
}
