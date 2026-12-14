import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/core/gym/models/gym_entry_key.dart';
import 'package:floww/core/gym/models/gym_plan.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/workout/services/session_dose.dart';

class GymWeeks {
  const GymWeeks._();

  static bool isProgramSession(
    WorkoutSessionEntity session,
    GymProgram program,
  ) => session.exercises.any((entry) {
    final key = GymEntryKey.parse(entry.id);
    return key != null &&
        key.kind == GymItemKind.main &&
        key.programCode == program.code;
  });

  static int doneOf(
    GymProgram program,
    List<WorkoutSessionEntity> history, {
    DateTime? since,
  }) => [
    for (final session in history)
      if (session.isCompleted &&
          (since == null || !session.startedAt.isBefore(since)) &&
          isProgramSession(session, program))
        session,
  ].length;

  static int weekOf(
    GymProgram program,
    List<WorkoutSessionEntity> history, {
    DateTime? since,
  }) {
    final days = program.trainingDays.length;
    if (days == 0) return 1;
    final week = 1 + doneOf(program, history, since: since) ~/ days;
    return week.clamp(1, program.weeks);
  }

  static int? weekOfPlan(WorkoutPlanEntity plan) {
    for (final entry in plan.exercises) {
      if (SessionDose.isExcludedFromProgression(entry.id)) continue;
      final key = GymEntryKey.parse(entry.id);
      if (key != null) return key.week;
    }
    return null;
  }
}
