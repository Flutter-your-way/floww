class WorkoutExerciseRequest {
  const WorkoutExerciseRequest(
    this.name, {
    this.sets = 0,
    this.reps = 0,
    this.seconds = 0,
    this.weightKg = 0,
  });

  factory WorkoutExerciseRequest.fromJson(Map<dynamic, dynamic> json) =>
      WorkoutExerciseRequest(
        json['name'] as String? ?? '',
        sets: (json['sets'] as num? ?? 0).toInt(),
        reps: (json['reps'] as num? ?? 0).toInt(),
        seconds: (json['seconds'] as num? ?? 0).toInt(),
        weightKg: (json['weightKg'] as num? ?? 0).toDouble(),
      );

  static List<WorkoutExerciseRequest> listOf(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is Map)
          if (WorkoutExerciseRequest.fromJson(item) case final exercise
              when exercise.name.trim().isNotEmpty)
            exercise,
  ];

  final String name;
  final int sets;
  final int reps;
  final int seconds;
  final double weightKg;

  Map<String, dynamic> toJson() => {
    'name': name,
    'sets': sets,
    'reps': reps,
    'seconds': seconds,
    'weightKg': weightKg,
  };
}
