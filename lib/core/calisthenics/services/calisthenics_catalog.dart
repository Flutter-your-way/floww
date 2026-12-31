import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/calisthenics/data/calisthenics_images_data.dart';
import 'package:floww/core/calisthenics/models/cal_exercise.dart';
import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_schedule.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_session_builder.dart';
import 'package:floww/core/workout/models/exercise.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/training_content/services/training_content.dart';

class CalisthenicsCatalog {
  CalisthenicsCatalog._();

  static const int _defaultSets = 3;
  static const int _defaultReps = 8;
  static const int _defaultSeconds = 20;
  static const int _defaultRest = 90;
  static const int _defaultReserve = 2;
  static const int _drillRest = 0;
  static const int _drillReserve = 4;

  static const Map<CalCategory, double> _mets = {
    CalCategory.push: 4.5,
    CalCategory.pull: 4.5,
    CalCategory.legs: 5,
    CalCategory.core: 3.8,
    CalCategory.skill: 4,
    CalCategory.prehab: 2.5,
    CalCategory.mobility: 2.3,
    CalCategory.conditioning: 5,
    CalCategory.assessment: 4,
    CalCategory.other: 3.5,
  };

  static const Map<String, MuscleGroup> _groups = {
    'Chest': MuscleGroup.chest,
    'Back': MuscleGroup.back,
    'Biceps': MuscleGroup.arms,
    'Triceps': MuscleGroup.arms,
    'Forearms': MuscleGroup.arms,
    'Shoulders': MuscleGroup.shoulders,
    'Core': MuscleGroup.core,
    'Quadriceps': MuscleGroup.legs,
    'Glutes': MuscleGroup.legs,
    'Hamstrings': MuscleGroup.legs,
    'Calves': MuscleGroup.legs,
  };

  static final ContentCache<List<ExerciseCatalogEntry>> _entriesCache =
      ContentCache(
        () => [
          for (final exercise in CalisthenicsLibrary.exercisesAll)
            _entryOf(exercise),
          for (final drill in CalisthenicsLibrary.drills) _drillOf(drill),
          _drillOf(CalisthenicsSessionBuilder.olderRaise),
        ],
      );

  static List<ExerciseCatalogEntry> get entries => _entriesCache.value;

  static final ContentCache<Map<String, ExerciseCatalogEntry>> _byId =
      ContentCache(() => {for (final entry in entries) entry.id: entry});

  static ExerciseCatalogEntry? entryOf(String id) => _byId.value[id];

  static List<CalProgram> get startablePrograms => [
    for (final program in CalisthenicsLibrary.programs)
      if (!program.isAddOn) program,
  ];

  static final ContentCache<List<WorkoutProgramEntity>> _programsCache =
      ContentCache(
        () => [for (final program in startablePrograms) programOf(program)],
      );

  static List<WorkoutProgramEntity> get programs => _programsCache.value;

  static WorkoutProgramEntity programOf(CalProgram program) {
    final days = CalisthenicsLibrary.trainingDaysOf(program.id);
    return WorkoutProgramEntity(
      id: program.courseId,
      goal: ProgramGoal.home,
      name: CalisthenicsCopy.programName(program),
      description:
          '${CalisthenicsCopy.levelName(program.level)} · ${program.weeks} weeks · '
          '${program.sessionsPerWeek} days/wk · ${program.sessionLength}. '
          '${program.tagline}. ${program.goal}',
      level: program.level.experience,
      weeks: program.weeks,
      lengthDays: program.lengthDays,
      course: program.courseId,
      days: [
        for (final day in days)
          ProgramDayEntry(
            weekday: day.weekday,
            name: day.name,
            focus: program.split,
            goal: program.goal,
            durationMinutes: program.minutes,
            exercises: _sampleOf(program, day),
          ),
      ],
    );
  }

  static List<ProgramExerciseEntry> _sampleOf(
    CalProgram program,
    CalProgramDay day,
  ) {
    final routine = CalisthenicsLibrary.routineOf(program.id, day.index);
    final rows = CalisthenicsLibrary.rowsOf(program.id, day.index, 1);
    return [
      for (final step in routine)
        if (step.phase.isWarmUp)
          ProgramExerciseEntry(
            exerciseId: step.drillId,
            section: WorkoutSectionKind.warmUp,
          ),
      for (final row in rows)
        ProgramExerciseEntry(
          exerciseId: row.exerciseId,
          section: WorkoutSectionKind.main,
          sets: row.sets,
          reps: row.minValue,
          restSeconds: row.rest,
        ),
      for (final step in routine)
        if (!step.phase.isWarmUp)
          ProgramExerciseEntry(
            exerciseId: step.drillId,
            section: WorkoutSectionKind.coolDown,
          ),
    ];
  }

  static MuscleGroup groupOf(CalExercise exercise) {
    if (exercise.category == CalCategory.conditioning) {
      return MuscleGroup.cardio;
    }
    if (exercise.shares.isEmpty) return MuscleGroup.other;
    return _groups[exercise.shares.keys.first] ?? MuscleGroup.other;
  }

  static ExerciseCatalogEntry _entryOf(CalExercise exercise) {
    final onlyBands =
        exercise.needs.length == 1 &&
        exercise.needs.first.length == 1 &&
        exercise.needs.first.contains(CalGear.bands);
    final seconds = exercise.unit == CalUnit.minutes
        ? exercise.unit.secondsOf(_defaultSeconds)
        : _defaultSeconds;
    return ExerciseCatalogEntry(
      id: exercise.id,
      name: exercise.name,
      group: groupOf(exercise),
      equipment: onlyBands ? Equipment.band : Equipment.bodyweight,
      met: _mets[exercise.category] ?? 4,
      muscleShares: exercise.shares,
      defaultSets: _defaultSets,
      defaultReps: exercise.isTimed ? seconds : _defaultReps,
      defaultRestSeconds: exercise.rest > 0 ? exercise.rest : _defaultRest,
      defaultRepsInReserve: _defaultReserve,
      trackingMode: exercise.isTimed
          ? TrackingMode.duration
          : TrackingMode.reps,
      imageUrl: CalisthenicsImagesData.of(exercise.id),
      isPool: true,
      mistakes: [
        if (exercise.errors.isNotEmpty) ExerciseCueEntry(text: exercise.errors),
      ],
      guidelines: [
        if (exercise.cues.isNotEmpty) ExerciseCueEntry(text: exercise.cues),
        ExerciseCueEntry(label: 'Typical dose', text: exercise.dose),
        if (exercise.caution.isNotEmpty)
          ExerciseCueEntry(label: 'Caution', text: exercise.caution),
      ],
      equipmentItems: [
        for (final item in exercise.equipment)
          ExerciseCueEntry(label: 'Kit', text: item),
      ],
    );
  }

  static ExerciseCatalogEntry _drillOf(CalDrill drill) => ExerciseCatalogEntry(
    id: drill.id,
    name: drill.name,
    group: MuscleGroup.other,
    equipment: Equipment.bodyweight,
    met: _mets[CalCategory.prehab]!,
    muscleShares: const {},
    defaultSets: 1,
    defaultReps: _defaultReps,
    defaultRestSeconds: _drillRest,
    defaultRepsInReserve: _drillReserve,
    trackingMode: TrackingMode.reps,
    imageUrl: CalisthenicsImagesData.of(drill.id),
    isPool: true,
    guidelines: [
      if (drill.purpose.isNotEmpty)
        ExerciseCueEntry(label: 'Purpose', text: drill.purpose),
    ],
  );
}
