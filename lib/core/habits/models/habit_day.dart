enum HabitDayStatus { completed, partial, missed, rest, upcoming }

class HabitDay {
  const HabitDay({
    required this.date,
    required this.completion,
    required this.status,
  });

  final DateTime date;
  final double completion;
  final HabitDayStatus status;
}

class HabitQuitProgress {
  const HabitQuitProgress({
    required this.dayCount,
    required this.targetDays,
    required this.slipDates,
    this.cleanRuns = const [],
    this.currentCleanDays = 0,
  });

  final int dayCount;
  final int targetDays;
  final List<DateTime> slipDates;
  final List<int> cleanRuns;
  final int currentCleanDays;

  int get slipCount => slipDates.length;

  DateTime? get lastSlip => slipDates.isEmpty ? null : slipDates.last;

  int get bestCleanDays =>
      cleanRuns.fold(currentCleanDays, (best, run) => run > best ? run : best);

  int? get previousCleanDays => cleanRuns.isEmpty ? null : cleanRuns.last;

  int slipsSince(DateTime from) =>
      slipDates.where((date) => !date.isBefore(from)).length;

  bool get isAchieved => dayCount >= targetDays;

  double get progress =>
      targetDays <= 0 ? 0 : (dayCount / targetDays).clamp(0.0, 1.0);
}

class HabitStreakState {
  const HabitStreakState({
    required this.currentDays,
    required this.daysBeforeToday,
    required this.isDoneToday,
    required this.isDueToday,
    required this.missedDays,
    required this.lostStreakDays,
  });

  final int currentDays;
  final int daysBeforeToday;
  final bool isDoneToday;
  final bool isDueToday;
  final int missedDays;
  final int lostStreakDays;

  bool get missedLastDueDay => missedDays > 0;
}

class HabitStreak {
  const HabitStreak({required this.title, required this.days});

  final String title;
  final int days;
}

class HabitStats {
  const HabitStats({
    required this.currentStreakDays,
    required this.longestStreakDays,
    required this.weeklyCompletionPercent,
  });

  final int currentStreakDays;
  final int longestStreakDays;
  final int weeklyCompletionPercent;
}
