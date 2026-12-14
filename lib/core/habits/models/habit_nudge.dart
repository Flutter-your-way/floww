import 'package:floww/config/utils/dates/app_date_utils.dart';

enum HabitNudgeKind { relapse, milestone, comeback, protection }

class HabitNudge {
  const HabitNudge({
    required this.kind,
    required this.habitId,
    required this.habitTitle,
    required this.date,
    required this.streakDays,
    this.previousStreakDays = 0,
    this.missedDays = 0,
    this.recentSlips = 0,
    this.isQuit = false,
  });

  final HabitNudgeKind kind;
  final String habitId;
  final String habitTitle;
  final DateTime date;
  final int streakDays;
  final int previousStreakDays;
  final int missedDays;
  final int recentSlips;
  final bool isQuit;

  String get key =>
      '${AppDateUtils.dateKey(date)}|${kind.name}|$habitId|$streakDays';
}
