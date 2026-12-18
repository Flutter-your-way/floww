enum WorkoutPlanBuildStep {
  library(
    label: 'Setting up your exercise library',
    start: 0,
    end: 0.4,
    expected: Duration(seconds: 8),
  ),
  generating(
    label: 'Matching exercises to your answers',
    start: 0.4,
    end: 0.85,
    expected: Duration(seconds: 12),
  ),
  scheduling(
    label: 'Scheduling your sessions',
    start: 0.85,
    end: 1,
    expected: Duration(seconds: 4),
  );

  const WorkoutPlanBuildStep({
    required this.label,
    required this.start,
    required this.end,
    required this.expected,
  });

  final String label;
  final double start;
  final double end;
  final Duration expected;

  int get number => index + 1;

  static int get count => values.length;
}
