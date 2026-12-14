import 'package:floww/core/achievements/models/streak_period_stats.dart';

class StreakMonthStat {
  const StreakMonthStat({required this.month, required this.stats});

  final DateTime month;
  final StreakPeriodStats stats;
}
