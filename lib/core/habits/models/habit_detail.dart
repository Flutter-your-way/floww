import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_day.dart';
import 'package:floww/core/habits/models/habit_schedule.dart';

class HabitDetail {
  const HabitDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.about,
    required this.target,
    required this.metric,
    required this.icon,
    required this.schedule,
    required this.goalType,
    required this.source,
    required this.reminderMinutes,
    required this.currentStreakDays,
    required this.longestStreakDays,
    required this.weeklyAveragePercent,
    required this.totalCompletions,
    required this.startsOn,
    this.startDate,
    this.endDate,
    this.quit,
    this.color,
    this.emoji,
  });

  final String id;
  final String title;
  final String description;
  final String about;
  final double target;
  final HabitMetric metric;
  final HabitIconKind icon;
  final HabitSchedule schedule;
  final HabitGoalType goalType;
  final HabitSource source;
  final int? reminderMinutes;
  final int currentStreakDays;
  final int longestStreakDays;
  final int weeklyAveragePercent;
  final int totalCompletions;
  final DateTime startsOn;
  final DateTime? startDate;
  final DateTime? endDate;
  final HabitQuitProgress? quit;
  final HabitColorKind? color;
  final String? emoji;
}
