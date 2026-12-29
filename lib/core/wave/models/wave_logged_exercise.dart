class WaveLoggedExercise {
  const WaveLoggedExercise({
    required this.name,
    this.sets = 1,
    this.reps = 0,
    this.seconds = 0,
    this.weightKg = 0,
  });

  static List<WaveLoggedExercise> listOf(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is Map)
          if ('${item['name'] ?? ''}'.trim() case final name
              when name.isNotEmpty)
            WaveLoggedExercise(
              name: name,
              sets: (item['sets'] as num? ?? 1).toInt(),
              reps: (item['reps'] as num? ?? 0).toInt(),
              seconds: (item['seconds'] as num? ?? 0).toInt(),
              weightKg: (item['weightKg'] as num? ?? 0).toDouble(),
            ),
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
