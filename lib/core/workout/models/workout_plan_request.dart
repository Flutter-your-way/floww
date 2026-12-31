import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/workout_day_request.dart';

class WorkoutPlanRequest {
  const WorkoutPlanRequest({
    this.weekdays = const [],
    this.daysPerWeek = 0,
    this.dayFocus = const [],
    this.sessionMinutes = 0,
    this.equipment = keep,
    this.split = keep,
    this.trainingType = keep,
    this.level = keep,
    this.goal = keep,
    this.avoid = const [],
    this.exercisesPerDay = 0,
    this.sets = 0,
    this.reps = 0,
    this.startDate = '',
    this.planDays = 0,
    this.previewDays = 0,
  });

  factory WorkoutPlanRequest.fromJson(Object? value) {
    if (value is! Map) return const WorkoutPlanRequest();
    int whole(String key) => (value[key] as num? ?? 0).toInt();
    String choice(String key) => value[key] as String? ?? keep;
    return WorkoutPlanRequest(
      weekdays: [
        if (value['weekdays'] case final List days)
          for (final day in days)
            if (day is num) day.toInt(),
      ],
      dayFocus: WorkoutDayRequest.listOf(value['dayFocus']),
      daysPerWeek: whole('daysPerWeek'),
      sessionMinutes: whole('sessionMinutes'),
      equipment: choice('equipment'),
      split: choice('split'),
      trainingType: choice('trainingType'),
      level: choice('level'),
      goal: choice('goal'),
      avoid: [
        if (value['avoid'] case final List items)
          for (final item in items)
            if (item is String && item.trim().isNotEmpty) item.trim(),
      ],
      exercisesPerDay: whole('exercisesPerDay'),
      sets: whole('sets'),
      reps: whole('reps'),
      startDate: value['startDate'] as String? ?? '',
      planDays: whole('planDays'),
      previewDays: whole('previewDays'),
    );
  }

  static const String keep = 'keep';
  static const String recommendedSplit = 'Recommended';
  static const String noEquipment = 'None';
  static const Map<String, CalLevel> _levels = {
    'Beginner': CalLevel.bg,
    'Intermediate': CalLevel.bi,
    'Advanced': CalLevel.ad,
  };
  static const Map<String, ProgramGoal> _goals = {
    'Strength': ProgramGoal.strength,
    'Muscle': ProgramGoal.muscle,
    'Fat Loss': ProgramGoal.fatLoss,
    'Endurance': ProgramGoal.cardio,
  };

  final List<int> weekdays;
  final int daysPerWeek;
  final List<WorkoutDayRequest> dayFocus;
  final int sessionMinutes;
  final String equipment;
  final String split;
  final String trainingType;
  final String level;
  final String goal;
  final List<String> avoid;
  final int exercisesPerDay;
  final int sets;
  final int reps;
  final String startDate;
  final int planDays;
  final int previewDays;

  int get requestedDays => weekdays.isEmpty ? daysPerWeek : weekdays.length;

  bool get namesSplit => split != keep && split != recommendedSplit;

  bool get hasNoEquipment => equipment == noEquipment;

  bool get namesTrainingType => trainingType != keep;

  CalLevel? get wantedLevel => _levels[level];

  ProgramGoal? get wantedGoal => _goals[goal];

  bool get describesSessions =>
      dayFocus.isNotEmpty ||
      hasNoEquipment ||
      avoid.isNotEmpty ||
      exercisesPerDay > 0 ||
      sets > 0 ||
      reps > 0 ||
      wantedLevel != null ||
      wantedGoal != null;

  DateTime startOn(DateTime today) {
    final wanted = DateTime.tryParse(startDate);
    if (wanted == null) return today;
    final date = AppDateUtils.dateOnly(wanted);
    return date.isBefore(today) ? today : date;
  }

  Map<String, dynamic> toJson() => {
    'weekdays': weekdays,
    'daysPerWeek': daysPerWeek,
    'dayFocus': [for (final day in dayFocus) ...day.toJson()],
    'sessionMinutes': sessionMinutes,
    'equipment': equipment,
    'split': split,
    'trainingType': trainingType,
    'level': level,
    'goal': goal,
    'avoid': avoid,
    'exercisesPerDay': exercisesPerDay,
    'sets': sets,
    'reps': reps,
    'startDate': startDate,
    'planDays': planDays,
    'previewDays': previewDays,
  };
}
