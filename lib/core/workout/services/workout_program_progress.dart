import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';

class ProgramPeriodTotals {
  const ProgramPeriodTotals({
    required this.done,
    required this.planned,
    required this.sets,
    required this.reps,
    required this.averageReserve,
  });

  final int done;
  final int planned;
  final int sets;
  final int reps;
  final double? averageReserve;

  bool get isEmpty => done == 0 && planned == 0 && sets == 0;

  double? get progress =>
      planned == 0 ? null : (done / planned).clamp(0, 1).toDouble();
}

class WorkoutProgramProgress {
  WorkoutProgramProgress._();

  static bool belongsTo(
    WorkoutSessionEntity session,
    ActiveProgramEntry active,
  ) =>
      (session.isCompleted || session.isInProgress) &&
      !session.isManual &&
      !session.isReplaced &&
      !session.date.isBefore(active.startDate);

  static ProgramPeriodTotals weekOf({
    required ActiveProgramEntry active,
    required WorkoutProgramEntity? program,
    required Iterable<WorkoutSessionEntity> sessions,
    required DateTime today,
  }) {
    final from = AppDateUtils.startOfWeek(today);
    return _totalsOf(
      active: active,
      program: program,
      sessions: sessions,
      from: from,
      until: AppDateUtils.addDays(from, DateTime.daysPerWeek),
    );
  }

  static ProgramPeriodTotals wholeOf({
    required ActiveProgramEntry active,
    required WorkoutProgramEntity? program,
    required Iterable<WorkoutSessionEntity> sessions,
  }) => _totalsOf(
    active: active,
    program: program,
    sessions: sessions,
    from: active.startDate,
    until: AppDateUtils.addDays(active.endDate, active.shiftDays),
  );

  static ProgramPeriodTotals _totalsOf({
    required ActiveProgramEntry active,
    required WorkoutProgramEntity? program,
    required Iterable<WorkoutSessionEntity> sessions,
    required DateTime from,
    required DateTime until,
  }) {
    var done = 0;
    var sets = 0;
    var reps = 0;
    var reserveTotal = 0;
    var reserveCount = 0;
    for (final session in sessions) {
      if (!belongsTo(session, active) || session.date.isBefore(from)) continue;
      if (session.isCompleted) done++;
      sets += session.totalSets;
      reps += session.totalReps;
      for (final entry in session.exercises) {
        for (final set in entry.workingSets) {
          final reserve = set.repsInReserve;
          if (reserve == null) continue;
          reserveTotal += reserve;
          reserveCount++;
        }
      }
    }
    return ProgramPeriodTotals(
      done: done,
      planned: _plannedBetween(active, program, from, until),
      sets: sets,
      reps: reps,
      averageReserve: reserveCount == 0 ? null : reserveTotal / reserveCount,
    );
  }

  static int _plannedBetween(
    ActiveProgramEntry active,
    WorkoutProgramEntity? program,
    DateTime from,
    DateTime until,
  ) {
    if (program == null) return 0;
    var planned = 0;
    for (
      var date = from;
      date.isBefore(until);
      date = AppDateUtils.addDays(date, 1)
    ) {
      if (active.isActiveOn(date) &&
          program.dayOn(active.programDateOf(date), active.weekdays) != null) {
        planned++;
      }
    }
    return planned;
  }
}
