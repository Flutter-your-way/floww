import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_plan_request.dart';

class PlanRequestFit {
  const PlanRequestFit._();

  static const int minutesSlack = 5;
  static const Map<String, String> _splitDays = {
    'Full Body': 'full',
    'Upper Lower': 'upper',
  };

  static WorkoutDiscipline styleOf(
    WorkoutPlanRequest request,
    WorkoutDiscipline saved,
  ) => request.namesTrainingType
      ? WorkoutDiscipline.values.firstWhere(
          (item) => item.label == request.trainingType,
          orElse: () => saved,
        )
      : saved;

  static bool isMetBy(
    WorkoutProgramEntity program,
    WorkoutPlanRequest request,
    WorkoutDiscipline saved,
  ) =>
      !request.describesSessions &&
      styleOf(request, saved) == saved &&
      !(saved == WorkoutDiscipline.gym && !_keepsSplit(program, request)) &&
      reasonAgainst(program, request) == null;

  static String? reasonAgainst(
    WorkoutProgramEntity program,
    WorkoutPlanRequest request,
  ) {
    final asked = request.requestedDays;
    final sessions = program.sessionsPerWeek;
    if (asked > 0 && asked != sessions) {
      return 'The program for your level has $sessions sessions a week, so '
          'WAVE built this one around the $asked you asked for.';
    }
    if (request.weekdays.isNotEmpty &&
        !program.days.every((day) => request.weekdays.contains(day.weekday))) {
      return 'The program for your level uses other days, so WAVE built this '
          'one around yours.';
    }
    if (request.planDays > program.runDays) {
      return 'The program for your level is shorter, so WAVE built this one '
          'to last the ${request.planDays} days you asked for.';
    }
    return null;
  }

  static bool _keepsSplit(
    WorkoutProgramEntity program,
    WorkoutPlanRequest request,
  ) {
    if (!request.namesSplit) return true;
    final name = _splitDays[request.split];
    return name != null &&
        program.days.any((day) => day.name.toLowerCase().contains(name));
  }

  static bool missesMinutes(
    WorkoutPlanRequest request,
    List<WorkoutPlanEntity> plans,
  ) =>
      request.sessionMinutes > 0 &&
      plans.any(
        (plan) =>
            plan.sessionId == null &&
            (plan.durationMinutes - request.sessionMinutes).abs() >
                minutesSlack,
      );

  static String minutesReason(WorkoutPlanRequest request) =>
      'The program for your level has a different session length, so WAVE '
      'built this one around your ${request.sessionMinutes} minutes.';
}
