class CalWeekProgress {
  const CalWeekProgress({
    required this.week,
    this.repeats = 0,
    this.testFails = 0,
    this.regressSteps = 0,
    this.note,
  });

  static const CalWeekProgress start = CalWeekProgress(week: 1);

  final int week;
  final int repeats;
  final int testFails;
  final int regressSteps;
  final String? note;
}
