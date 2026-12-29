import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';

class WorkoutPlanProposal {
  const WorkoutPlanProposal({
    required this.program,
    this.changes = const {},
    this.newExercises = const [],
  });

  factory WorkoutPlanProposal.fromJson(Map<String, dynamic> json) =>
      WorkoutPlanProposal(
        program: WorkoutProgramEntity.fromJson(
          Map<String, dynamic>.from(json['program'] as Map),
        ),
        changes: sectionsOf(json['changes']),
        newExercises: [
          if (json['newExercises'] case final List items)
            for (final item in items)
              if (item is Map)
                ExerciseCatalogEntry.fromJson(Map<String, dynamic>.from(item)),
        ],
      );

  final WorkoutProgramEntity program;
  final Map<String, Map<String, dynamic>> changes;
  final List<ExerciseCatalogEntry> newExercises;

  WorkoutPlanProposal withProgram(
    WorkoutProgramEntity program, {
    List<ExerciseCatalogEntry>? newExercises,
  }) => WorkoutPlanProposal(
    program: program,
    changes: changes,
    newExercises: newExercises ?? this.newExercises,
  );

  static Map<String, Map<String, dynamic>> sectionsOf(Object? value) => {
    if (value is Map)
      for (final entry in value.entries)
        if (entry.value is Map)
          '${entry.key}': Map<String, dynamic>.from(entry.value as Map),
  };

  Map<String, dynamic> appliedTo(Map<String, dynamic> details) => {
    ...details,
    for (final section in changes.entries)
      section.key: {
        if (details[section.key] case final Map<dynamic, dynamic> saved)
          ...Map<String, dynamic>.from(saved),
        ...section.value,
      },
  };

  Map<String, Map<String, dynamic>> replacedIn(Map<String, dynamic> details) =>
      {
        for (final section in changes.entries)
          section.key: {
            for (final field in section.value.keys)
              field: switch (details[section.key]) {
                final Map<dynamic, dynamic> saved => saved[field],
                _ => null,
              },
          },
      };

  Map<String, dynamic> toJson() => {
    'program': program.toJson(),
    'changes': changes,
    if (newExercises.isNotEmpty)
      'newExercises': [for (final item in newExercises) item.toJson()],
  };
}
