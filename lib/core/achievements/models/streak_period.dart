enum StreakPeriod {
  day,
  week,
  month,
  year;

  String get label => switch (this) {
    StreakPeriod.day => 'Day',
    StreakPeriod.week => 'Week',
    StreakPeriod.month => 'Month',
    StreakPeriod.year => 'Year',
  };
}
