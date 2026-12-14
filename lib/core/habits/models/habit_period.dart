enum HabitPeriod {
  week,
  month,
  year;

  String get label => switch (this) {
    HabitPeriod.week => 'Week',
    HabitPeriod.month => 'Month',
    HabitPeriod.year => 'Year',
  };
}
