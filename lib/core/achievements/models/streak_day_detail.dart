import 'package:floww/core/achievements/models/streak_day_status.dart';

class StreakDayDetail {
  const StreakDayDetail({
    required this.date,
    required this.status,
    required this.score,
    required this.workoutScore,
    required this.habitScore,
    required this.nutritionScore,
    required this.isRestDay,
    required this.streakDays,
  });

  final DateTime date;
  final StreakDayStatus status;
  final int score;
  final int workoutScore;
  final int habitScore;
  final int nutritionScore;
  final bool isRestDay;
  final int streakDays;
}
