class HealthDayTotals {
  const HealthDayTotals({
    required this.date,
    this.steps = 0,
    this.sleepMinutes = 0,
  });

  final DateTime date;
  final int steps;
  final int sleepMinutes;

  bool get hasData => steps > 0 || sleepMinutes > 0;
}
