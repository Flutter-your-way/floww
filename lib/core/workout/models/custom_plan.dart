import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';

class CustomPlan {
  const CustomPlan({
    required this.program,
    this.newExercises = const [],
    this.notes = const [],
    this.avoided = const [],
  });

  final WorkoutProgramEntity program;
  final List<ExerciseCatalogEntry> newExercises;
  final List<String> notes;
  final List<String> avoided;
}
