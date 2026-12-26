enum AchievementCategory {
  streaks,
  fitness,
  habits,
  performance,
  nutrition;

  String get label => switch (this) {
    AchievementCategory.streaks => 'Streaks',
    AchievementCategory.fitness => 'Fitness',
    AchievementCategory.habits => 'Habits',
    AchievementCategory.performance => 'Performance',
    AchievementCategory.nutrition => 'Nutrition',
  };

  String get praise => switch (this) {
    AchievementCategory.streaks => 'You kept showing up, day after day.',
    AchievementCategory.fitness => 'You put in the work, and it paid off.',
    AchievementCategory.habits => 'Small steps, done for real. Be proud.',
    AchievementCategory.performance => 'You just reached a new level.',
    AchievementCategory.nutrition => 'You took good care of yourself.',
  };
}
