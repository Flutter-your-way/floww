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

class GymLibrary {
  GymLibrary._();

  static List<GymProgram> get programs => GymProgramsData.all;

  static List<GymExercise> get exercises => GymExercisesData.all;

  static List<GymDrill> get drills => GymRoutinesData.drills;

  static final Map<String, GymProgram> _byId = {
    for (final program in GymProgramsData.all) program.id: program,
  };

  static final Map<String, GymProgram> _byCourse = {
    for (final program in GymProgramsData.all) program.courseId: program,
  };

  static final Map<String, GymProgram> _byCode = {
    for (final program in GymProgramsData.all) program.code: program,
  };

  static final Map<String, GymExercise> _exercises = {
    for (final exercise in GymExercisesData.all) exercise.id: exercise,
  };

  static final Map<String, GymDrill> _drills = {
    for (final drill in GymRoutinesData.drills) drill.id: drill,
  };

  static final Map<String, List<GymSessionRow>> _rows = () {
    final rows = <String, List<GymSessionRow>>{};
    for (final row in GymSessionsData.rows) {
      rows.putIfAbsent('${row.programId}|${row.day}', () => []).add(row);
    }
    return rows;
  }();

  static final Map<String, List<GymRoutineStep>> _steps = () {
    final steps = <String, List<GymRoutineStep>>{};
    for (final step in GymRoutinesData.steps) {
      steps.putIfAbsent('${step.programId}|${step.day}', () => []).add(step);
    }
    return steps;
  }();

  static bool isCourse(String? course) => _byCourse.containsKey(course);

  static GymProgram? program(String? id) => _byId[id];

  static GymProgram? programOfCourse(String? course) => _byCourse[course];

  static GymProgram? programOfCode(String code) => _byCode[code];

  static GymExercise? exercise(String id) => _exercises[id];

  static GymDrill? drill(String id) => _drills[id];

  static List<GymSessionRow> rowsOf(String programId, int day) =>
      _rows['$programId|$day'] ?? const [];

  static List<GymRoutineStep> routineOf(String programId, int day) =>
      _steps['$programId|$day'] ?? const [];

  static GymPeriodWeek periodWeekOf(String programId, int week) {
    GymPeriodWeek? last;
    for (final period in GymPeriodizationData.weeks) {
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
    for (final period in GymPeriodizationData.weeks)
      if (period.programId == programId) period,
  ];
}
