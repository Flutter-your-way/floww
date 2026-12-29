import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/core/wave/models/wave_logged_exercise.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/services/exercise_name_matcher.dart';

class WaveWorkoutLog {
  const WaveWorkoutLog({
    required this.name,
    required this.minutes,
    required this.exercises,
    required this.unknown,
  });

  final String name;
  final int minutes;
  final List<WorkoutEntryEntity> exercises;
  final List<String> unknown;
}

class WaveWorkoutLogBuilder {
  const WaveWorkoutLogBuilder._();

  static const String defaultName = 'Logged Workout';
  static const int _minutesPerSet = 3;
  static const int _minMinutes = 5;
  static const int _secondsPerMinute = 60;

  static WaveWorkoutLog build({
    required String name,
    required int minutes,
    required List<WaveLoggedExercise> logged,
    required List<ExerciseCatalogEntry> catalog,
  }) {
    final entries = <WorkoutEntryEntity>[];
    final unknown = <String>[];
    for (final (index, item) in logged.indexed) {
      final exercise = match(catalog, item.name);
      if (exercise == null) {
        unknown.add(item.name);
        continue;
      }
      entries.add(_entryOf(exercise, item, index));
    }
    final sets = logged.fold(0, (total, item) => total + item.sets);
    final estimated = sets * _minutesPerSet;
    return WaveWorkoutLog(
      name: name.trim().isEmpty ? defaultName : name.trim(),
      minutes: minutes > 0
          ? minutes
          : estimated < _minMinutes
          ? _minMinutes
          : estimated,
      exercises: entries,
      unknown: unknown,
    );
  }

  static ExerciseCatalogEntry? match(
    List<ExerciseCatalogEntry> catalog,
    String name,
  ) => ExerciseNameMatcher.match(catalog, name);

  static WorkoutEntryEntity _entryOf(
    ExerciseCatalogEntry exercise,
    WaveLoggedExercise item,
    int index,
  ) {
    final isTimed = exercise.trackingMode == TrackingMode.duration;
    final amount = isTimed ? item.seconds : item.reps;
    final entry = WorkoutEntryEntity.fromCatalog(
      exercise,
      id: '${exercise.id}-$index',
      section: WorkoutSectionKind.main,
      sets: item.sets,
      reps: amount > 0 ? amount : null,
      weightKg: item.weightKg > 0 ? item.weightKg : null,
    );
    return entry.copyWith(clearWeight: item.weightKg <= 0);
  }

  static int secondsOf(WaveWorkoutLog log) => log.minutes * _secondsPerMinute;
}
