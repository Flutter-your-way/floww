import 'package:floww/core/achievements/models/streak_day_status.dart';

class StreakDay {
  const StreakDay({
    required this.label,
    required this.status,
    this.date,
    this.score = 0,
  });

  final String label;
  final StreakDayStatus status;
  final DateTime? date;
  final int score;

  bool get isActive =>
      status == StreakDayStatus.completed || status == StreakDayStatus.partial;
}
