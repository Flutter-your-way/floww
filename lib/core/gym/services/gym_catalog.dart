import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/data/generated/gym_programs_data.dart';
import 'package:floww/core/gym/models/gym_exercise.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_routine.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/workout/models/exercise.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/training_content/services/training_content.dart';

class GymCatalog {
  GymCatalog._();

  static const int _defaultSets = 3;
  static const int _defaultReps = 10;
  static const int _defaultSeconds = 30;
  static const int _defaultRest = 90;
  static const int _defaultReserve = 2;
  static const int _drillReserve = 4;
  static final RegExp _programCode = RegExp(r'G[A-Z]{2}-\d{2}');
  static final RegExp _nameSuffix = RegExp(r'\s*(\([^)]*\))?\s*(×\d+)?$');
  static final RegExp _dose = RegExp(r'(\d+)\s*×\s*(\d+)');

  static const Map<Equipment, double> _startLoads = {
    Equipment.barbell: 20,
    Equipment.dumbbell: 8,
    Equipment.machine: 15,
    Equipment.cable: 10,
    Equipment.kettlebell: 8,
  };

  static const Map<String, MuscleGroup> _groups = {
    'Chest': MuscleGroup.chest,
    'Back': MuscleGroup.back,
    'Rear delts': MuscleGroup.shoulders,
    'Shoulders': MuscleGroup.shoulders,
    'Biceps': MuscleGroup.arms,
    'Triceps': MuscleGroup.arms,
    'Forearms': MuscleGroup.arms,
    'Quads': MuscleGroup.legs,
    'Hamstrings & glutes': MuscleGroup.legs,
    'Calves': MuscleGroup.legs,
    'Lower back': MuscleGroup.back,
    'Core': MuscleGroup.core,
    'Conditioning': MuscleGroup.cardio,
  };

  static const Map<String, Map<String, double>> _shares = {
    'Chest': {'Chest': 0.7, 'Triceps': 0.2, 'Shoulders': 0.1},
    'Back': {'Back': 0.7, 'Biceps': 0.2, 'Shoulders': 0.1},
    'Rear delts': {'Shoulders': 0.7, 'Back': 0.3},
    'Shoulders': {'Shoulders': 0.8, 'Triceps': 0.2},
    'Biceps': {'Biceps': 0.8, 'Forearms': 0.2},
    'Triceps': {'Triceps': 1},
    'Forearms': {'Forearms': 1},
    'Quads': {'Quadriceps': 0.6, 'Glutes': 0.3, 'Hamstrings': 0.1},
    'Hamstrings & glutes': {'Hamstrings': 0.5, 'Glutes': 0.5},
    'Calves': {'Calves': 1},
    'Lower back': {'Back': 0.6, 'Glutes': 0.4},
    'Core': {'Core': 1},
  };

  static const Map<GymPattern, double> _mets = {
    GymPattern.push: 5,
    GymPattern.pull: 5,
    GymPattern.legs: 6,
    GymPattern.core: 3.8,
    GymPattern.grip: 4,
    GymPattern.power: 6,
    GymPattern.prep: 2.5,
    GymPattern.conditioning: 6,
    GymPattern.mobility: 2.3,
  };

  static final ContentCache<List<ExerciseCatalogEntry>> _entriesCache =
      ContentCache(
        () => [
          for (final exercise in GymLibrary.exercises) _entryOf(exercise),
          for (final drill in GymLibrary.drills) _drillOf(drill),
        ],
      );

  static List<ExerciseCatalogEntry> get entries => _entriesCache.value;

  static final ContentCache<Map<String, ExerciseCatalogEntry>> _byId =
      ContentCache(() => {for (final entry in entries) entry.id: entry});

  static ExerciseCatalogEntry? entryOf(String id) => _byId.value[id];

  static final ContentCache<List<WorkoutProgramEntity>> _programsCache =
      ContentCache(
        () => [for (final program in GymLibrary.programs) programOf(program)],
      );

  static List<WorkoutProgramEntity> get programs => _programsCache.value;

  static Equipment equipmentOf(GymExercise exercise) {
    final kit = exercise.equipment.toLowerCase();
    if (kit.contains('barbell') || kit.contains('trap bar')) {
      return Equipment.barbell;
    }
    if (kit.contains('machine') && !kit.contains(' or machine')) {
      return Equipment.machine;
    }
    if (kit.contains('cable') && !kit.contains('cable or')) {
      return Equipment.cable;
    }
    if (kit.contains('kettlebell') && !kit.contains('dumbbells or')) {
      return Equipment.kettlebell;
    }
    if (kit.contains('dumbbell')) return Equipment.dumbbell;
    if (kit.startsWith('band')) return Equipment.band;
    return Equipment.bodyweight;
  }

  static ProgramGoal goalOf(GymProgram program) =>
      program.level == CalLevel.ub || program.level == CalLevel.bg
      ? ProgramGoal.strength
      : program.split.toLowerCase().contains('hyp')
      ? ProgramGoal.muscle
      : ProgramGoal.strength;

  static String goalTextOf(GymProgram program) =>
      program.goal.replaceAllMapped(_programCode, (match) {
        final id = match[0]!;
        for (final other in GymProgramsData.all) {
          if (other.id == id) return other.name.replaceFirst(_nameSuffix, '');
        }
        return id;
      });

  static WorkoutProgramEntity programOf(GymProgram program) =>
      WorkoutProgramEntity(
        id: program.courseId,
        goal: goalOf(program),
        name: program.name,
        description:
            '${program.level.title} · ${program.weeks} weeks · '
            '${program.daysPerWeek} days/wk · ${program.sessionLength}. '
            '${program.tagline}. ${goalTextOf(program)}',
        level: program.level.experience,
        weeks: program.weeks,
        lengthDays: program.lengthDays,
        course: program.courseId,
        days: [
          for (final day in program.trainingDays)
            ProgramDayEntry(
              weekday: day.weekday,
              name: day.name,
              focus: program.split,
              goal: goalTextOf(program),
              durationMinutes: day.totalMinutes.round(),
              exercises: [
                for (final row in GymLibrary.rowsOf(program.id, day.index))
                  ProgramExerciseEntry(
                    exerciseId: row.exerciseId,
                    section: WorkoutSectionKind.main,
                    sets: row.sets,
                    reps: row.unit.secondsOf(row.min),
                    restSeconds: row.rest,
                  ),
              ],
            ),
        ],
      );

  static (int, int) _doseOf(GymExercise exercise) {
    final match = _dose.firstMatch(exercise.dose);
    if (match == null) {
      return (
        _defaultSets,
        exercise.unit.isDuration ? _defaultSeconds : _defaultReps,
      );
    }
    return (
      int.parse(match.group(1)!),
      exercise.unit.secondsOf(int.parse(match.group(2)!)),
    );
  }

  static ExerciseCatalogEntry _entryOf(GymExercise exercise) {
    final (sets, reps) = _doseOf(exercise);
    final equipment = equipmentOf(exercise);
    return ExerciseCatalogEntry(
      id: exercise.id,
      name: exercise.name,
      group: _groups[exercise.muscle] ?? MuscleGroup.other,
      equipment: equipment,
      met: _mets[exercise.pattern] ?? 4,
      muscleShares: _shares[exercise.muscle] ?? const {},
      defaultSets: sets,
      defaultReps: reps,
      defaultRestSeconds: exercise.rest > 0 ? exercise.rest : _defaultRest,
      defaultRepsInReserve: _defaultReserve,
      defaultWeightKg: _startLoads[equipment],
      trackingMode: exercise.unit.isDuration
          ? TrackingMode.duration
          : TrackingMode.reps,
      isPool: true,
      mistakes: [
        if (exercise.errors.isNotEmpty) ExerciseCueEntry(text: exercise.errors),
      ],
      guidelines: [
        if (exercise.cues.isNotEmpty) ExerciseCueEntry(text: exercise.cues),
        ExerciseCueEntry(label: 'Typical dose', text: exercise.dose),
        if (exercise.increment.isNotEmpty)
          ExerciseCueEntry(label: 'Load step', text: exercise.increment),
        if (exercise.caution.isNotEmpty)
          ExerciseCueEntry(label: 'Caution', text: exercise.caution),
      ],
      equipmentItems: [
        for (final item in exercise.equipment.split(', '))
          if (item.isNotEmpty && item != 'None')
            ExerciseCueEntry(label: 'Kit', text: item),
      ],
    );
  }

  static ExerciseCatalogEntry _drillOf(GymDrill drill) => ExerciseCatalogEntry(
    id: drill.id,
    name: drill.name,
    group: MuscleGroup.other,
    equipment: Equipment.bodyweight,
    met: _mets[GymPattern.prep]!,
    muscleShares: const {},
    defaultSets: 1,
    defaultReps: _defaultReps,
    defaultRestSeconds: 0,
    defaultRepsInReserve: _drillReserve,
    trackingMode: TrackingMode.reps,
    isPool: true,
    guidelines: [
      if (drill.purpose.isNotEmpty)
        ExerciseCueEntry(label: 'Purpose', text: drill.purpose),
    ],
  );
}
