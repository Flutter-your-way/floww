import 'package:floww/core/gym/data/generated/gym_exercises_data.dart';
import 'package:floww/core/gym/data/generated/gym_periodization_data.dart';
import 'package:floww/core/gym/data/generated/gym_programs_data.dart';
import 'package:floww/core/gym/data/generated/gym_routines_data.dart';
import 'package:floww/core/gym/data/generated/gym_sessions_data.dart';
import 'package:floww/core/gym/models/gym_exercise.dart';
import 'package:floww/core/gym/models/gym_period_week.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_routine.dart';
import 'package:floww/core/gym/models/gym_session_row.dart';
import 'package:floww/core/training_content/data/generated/training_codecs.dart';
import 'package:floww/core/training_content/models/content_reader.dart';
import 'package:floww/core/training_content/services/training_content.dart';

class GymLibrary {
  GymLibrary._();

  static final ContentCache<List<GymProgram>> _programs = ContentCache(() {
    final merged = TrainingContent.merged(
      domain: TrainingContent.gym,
      collection: TrainingContent.programs,
      base: GymProgramsData.all,
      keyOf: (program) => program.id,
      toJson: gymProgramTo,
      fromJson: gymProgramFrom,
    );
    return [
      for (final program in merged)
        if (TrainingContent.patchOf(
              TrainingContent.gym,
              TrainingContent.days,
              program.id,
            )?[TrainingContent.rowsField]
            case final List rows)
          gymProgramFrom(
            ContentReader({
              'days': [
                for (final row in rows)
                  if (row is Map) {...row, 'programId': program.id},
              ],
            }, gymProgramTo(program)),
          )
        else
          program,
    ];
  });

  static List<GymProgram> get programs => _programs.value;

  static final ContentCache<List<GymExercise>> _allExercises = ContentCache(
    () => TrainingContent.merged(
      domain: TrainingContent.gym,
      collection: TrainingContent.exercises,
      base: GymExercisesData.all,
      keyOf: (exercise) => exercise.id,
      toJson: gymExerciseTo,
      fromJson: gymExerciseFrom,
    ),
  );

  static List<GymExercise> get exercises => _allExercises.value;

  static final ContentCache<List<GymDrill>> _allDrills = ContentCache(
    () => TrainingContent.merged(
      domain: TrainingContent.gym,
      collection: TrainingContent.drills,
      base: GymRoutinesData.drills,
      keyOf: (drill) => drill.id,
      toJson: gymDrillTo,
      fromJson: gymDrillFrom,
    ),
  );

  static List<GymDrill> get drills => _allDrills.value;

  static final ContentCache<Map<String, GymProgram>> _byId = ContentCache(
    () => {for (final program in programs) program.id: program},
  );

  static final ContentCache<Map<String, GymProgram>> _byCourse = ContentCache(
    () => {for (final program in programs) program.courseId: program},
  );

  static final ContentCache<Map<String, GymProgram>> _byCode = ContentCache(
    () => {for (final program in programs) program.code: program},
  );

  static final ContentCache<Map<String, GymExercise>> _exercises = ContentCache(
    () => {for (final exercise in exercises) exercise.id: exercise},
  );

  static final ContentCache<Map<String, GymDrill>> _drills = ContentCache(
    () => {for (final drill in drills) drill.id: drill},
  );

  static Map<String, dynamic> _dayIdentity(String group) {
    final [programId, day] = group.split('|');
    return {'programId': programId, 'day': int.parse(day)};
  }

  static final ContentCache<Map<String, List<GymSessionRow>>> _rows =
      ContentCache(() {
        final names = TrainingContent.renamed(
          domain: TrainingContent.gym,
          collection: TrainingContent.exercises,
          base: GymExercisesData.all,
          keyOf: (exercise) => exercise.id,
          nameOf: (exercise) => exercise.name,
        );
        final rows = <String, List<GymSessionRow>>{};
        for (final row in TrainingContent.replacedRows(
          domain: TrainingContent.gym,
          collection: TrainingContent.sessions,
          base: GymSessionsData.rows,
          groupOf: (row) => '${row.programId}|${row.day}',
          identityOf: _dayIdentity,
          fromJson: gymSessionRowFrom,
        )) {
          final name = names[row.exerciseId];
          rows
              .putIfAbsent('${row.programId}|${row.day}', () => [])
              .add(
                name == null
                    ? row
                    : gymSessionRowFrom(
                        ContentReader({
                          TrainingContent.nameField: name,
                        }, gymSessionRowTo(row)),
                      ),
              );
        }
        return rows;
      });

  static final ContentCache<Map<String, List<GymRoutineStep>>> _steps =
      ContentCache(() {
        final steps = <String, List<GymRoutineStep>>{};
        for (final step in TrainingContent.replacedRows(
          domain: TrainingContent.gym,
          collection: TrainingContent.routines,
          base: GymRoutinesData.steps,
          groupOf: (step) => '${step.programId}|${step.day}',
          identityOf: _dayIdentity,
          fromJson: gymRoutineStepFrom,
        )) {
          steps
              .putIfAbsent('${step.programId}|${step.day}', () => [])
              .add(step);
        }
        return steps;
      });

  static final ContentCache<List<GymPeriodWeek>> _weeks = ContentCache(
    () => TrainingContent.replacedRows(
      domain: TrainingContent.gym,
      collection: TrainingContent.weeks,
      base: GymPeriodizationData.weeks,
      groupOf: (week) => week.programId,
      identityOf: (group) => {'programId': group},
      fromJson: gymPeriodWeekFrom,
    ),
  );

  static bool isCourse(String? course) => _byCourse.value.containsKey(course);

  static GymProgram? program(String? id) => _byId.value[id];

  static GymProgram? programOfCourse(String? course) => _byCourse.value[course];

  static GymProgram? programOfCode(String code) => _byCode.value[code];

  static GymExercise? exercise(String id) => _exercises.value[id];

  static GymDrill? drill(String id) => _drills.value[id];

  static List<GymSessionRow> rowsOf(String programId, int day) =>
      _rows.value['$programId|$day'] ?? const [];

  static List<GymRoutineStep> routineOf(String programId, int day) =>
      _steps.value['$programId|$day'] ?? const [];

  static GymPeriodWeek periodWeekOf(String programId, int week) {
    GymPeriodWeek? last;
    for (final period in _weeks.value) {
      if (period.programId != programId) continue;
      if (period.week == week) return period;
      last = period;
    }
    return last ??
        GymPeriodWeek(
          programId: programId,
          week: week,
          phase: '',
          multiplier: 1,
          effort: '',
          note: '',
        );
  }

  static List<GymPeriodWeek> periodsOf(String programId) => [
    for (final period in _weeks.value)
      if (period.programId == programId) period,
  ];
}
