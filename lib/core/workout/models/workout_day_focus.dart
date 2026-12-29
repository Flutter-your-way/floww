enum WorkoutDayFocus {
  fullBody('Full Body', [
    'Quads',
    'Chest',
    'Back',
    'Hamstrings & glutes',
    'Shoulders',
    'Core',
  ]),
  upper('Upper Body', [
    'Chest',
    'Back',
    'Shoulders',
    'Back',
    'Biceps',
    'Triceps',
  ]),
  lower('Lower Body', _legs),
  legs('Legs', _legs),
  push('Push', [
    'Chest',
    'Shoulders',
    'Chest',
    'Triceps',
    'Shoulders',
    'Triceps',
  ]),
  pull('Pull', ['Back', 'Back', 'Rear delts', 'Biceps', 'Back', 'Biceps']),
  chest('Chest', ['Chest', 'Chest', 'Chest', 'Triceps', 'Triceps', 'Core']),
  back('Back', ['Back', 'Back', 'Back', 'Rear delts', 'Biceps', 'Lower back']),
  shoulders('Shoulders', [
    'Shoulders',
    'Shoulders',
    'Rear delts',
    'Shoulders',
    'Rear delts',
    'Core',
  ]),
  arms('Arms', ['Biceps', 'Triceps', 'Biceps', 'Triceps', 'Forearms', 'Core']),
  glutes('Glutes', [
    'Hamstrings & glutes',
    'Quads',
    'Hamstrings & glutes',
    'Hamstrings & glutes',
    'Calves',
    'Core',
  ]),
  core('Core', ['Core', 'Core', 'Core', 'Lower back', 'Core', 'Conditioning']),
  cardio('Cardio', [
    'Conditioning',
    'Core',
    'Conditioning',
    'Core',
    'Conditioning',
    'Core',
  ]),
  biceps('Biceps', ['Biceps', 'Biceps', 'Biceps', 'Forearms']),
  triceps('Triceps', ['Triceps', 'Triceps', 'Triceps', 'Chest']),
  forearms('Forearms', ['Forearms', 'Forearms', 'Biceps']),
  quads('Quads', ['Quads', 'Quads', 'Quads', 'Calves']),
  hamstrings('Hamstrings', [
    'Hamstrings & glutes',
    'Hamstrings & glutes',
    'Lower back',
  ]),
  calves('Calves', ['Calves', 'Calves', 'Quads']),
  mobility('Mobility', ['Mobility', 'Mobility', 'Mobility', 'Core']),
  yoga('Yoga', []),
  calisthenics('Calisthenics', [
    'Chest',
    'Back',
    'Quads',
    'Core',
    'Shoulders',
    'Hamstrings & glutes',
  ]);

  const WorkoutDayFocus(this.label, this.muscles);

  static const List<String> _legs = [
    'Quads',
    'Hamstrings & glutes',
    'Quads',
    'Hamstrings & glutes',
    'Calves',
    'Core',
  ];

  final String label;
  final List<String> muscles;

  static WorkoutDayFocus? of(Object? label) {
    for (final focus in values) {
      if (focus.label == label) return focus;
    }
    return null;
  }
}
