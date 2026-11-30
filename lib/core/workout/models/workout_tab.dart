enum WorkoutTab {
  overview('Today'),
  programs('Programs'),
  exercises('Exercises'),
  history('History');

  const WorkoutTab(this.label);

  final String label;
}
