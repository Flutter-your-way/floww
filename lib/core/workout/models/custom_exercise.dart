import 'package:floww/config/entities/workout_exercise_entity.dart';

class CustomExercise {
  const CustomExercise({
    required this.entry,
    required this.muscle,
    required this.variety,
    required this.isCompound,
  });

  final ExerciseCatalogEntry entry;
  final String muscle;
  final String variety;
  final bool isCompound;

  String get id => entry.id;
}
