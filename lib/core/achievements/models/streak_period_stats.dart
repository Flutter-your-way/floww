class StreakPeriodStats {
  const StreakPeriodStats({
    required this.trackedDays,
    required this.completedDays,
    required this.partialDays,
    required this.missedDays,
    required this.averageScore,
    required this.longestStreak,
    required this.endStreak,
  });

  static const empty = StreakPeriodStats(
    trackedDays: 0,
    completedDays: 0,
    partialDays: 0,
    missedDays: 0,
    averageScore: 0,
    longestStreak: 0,
    endStreak: 0,
  );

  final int trackedDays;
  final int completedDays;
  final int partialDays;
  final int missedDays;
  final int averageScore;
  final int longestStreak;
  final int endStreak;

  int get activeDays => completedDays + partialDays;

  bool get hasTrackedDays => trackedDays > 0;

  int get consistencyPercent => _percentOf(activeDays);

  int get completionPercent => _percentOf(completedDays);

  double get consistencyFraction =>
      hasTrackedDays ? activeDays / trackedDays : 0;

  int _percentOf(int days) =>
      hasTrackedDays ? (days * 100 / trackedDays).round() : 0;
}
