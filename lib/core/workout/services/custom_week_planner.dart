import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/workout/models/workout_day_focus.dart';
import 'package:floww/core/workout/models/workout_day_request.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_plan_request.dart';

class CustomWeekPlanner {
  const CustomWeekPlanner._();

  static const List<int> _fillOrder = [1, 3, 5, 6, 2, 4, 7];
  static const Map<String, List<WorkoutDayFocus>> _splits = {
    'Full Body': [WorkoutDayFocus.fullBody],
    'Upper Lower': [WorkoutDayFocus.upper, WorkoutDayFocus.lower],
    'Push Pull Legs': [
      WorkoutDayFocus.push,
      WorkoutDayFocus.pull,
      WorkoutDayFocus.legs,
    ],
    'Bro Split': [
      WorkoutDayFocus.chest,
      WorkoutDayFocus.back,
      WorkoutDayFocus.legs,
      WorkoutDayFocus.shoulders,
      WorkoutDayFocus.arms,
      WorkoutDayFocus.core,
    ],
  };
  static const Map<int, List<WorkoutDayFocus>> _byCount = {
    4: [
      WorkoutDayFocus.upper,
      WorkoutDayFocus.lower,
      WorkoutDayFocus.upper,
      WorkoutDayFocus.lower,
    ],
    5: [
      WorkoutDayFocus.push,
      WorkoutDayFocus.pull,
      WorkoutDayFocus.legs,
      WorkoutDayFocus.upper,
      WorkoutDayFocus.lower,
    ],
    6: [
      WorkoutDayFocus.push,
      WorkoutDayFocus.pull,
      WorkoutDayFocus.legs,
      WorkoutDayFocus.push,
      WorkoutDayFocus.pull,
      WorkoutDayFocus.legs,
    ],
    7: [
      WorkoutDayFocus.push,
      WorkoutDayFocus.pull,
      WorkoutDayFocus.legs,
      WorkoutDayFocus.push,
      WorkoutDayFocus.pull,
      WorkoutDayFocus.legs,
      WorkoutDayFocus.mobility,
    ],
  };

  static List<WorkoutDayRequest> daysOf({
    required WorkoutPlanRequest request,
    required WorkoutProgramEntity base,
    required Map<String, dynamic> answers,
    required WorkoutDiscipline style,
  }) {
    if (request.dayFocus.isNotEmpty) return request.dayFocus;
    final weekdays = _weekdaysOf(request, base, answers);
    final rotation = style == WorkoutDiscipline.yoga
        ? const [WorkoutDayFocus.yoga]
        : _splits[request.split] ??
              _byCount[weekdays.length] ??
              const [WorkoutDayFocus.fullBody];
    return [
      for (final (index, weekday) in weekdays.indexed)
        WorkoutDayRequest(weekday, rotation[index % rotation.length]),
    ];
  }

  static List<int> _weekdaysOf(
    WorkoutPlanRequest request,
    WorkoutProgramEntity base,
    Map<String, dynamic> answers,
  ) {
    if (request.weekdays.isNotEmpty) return [...request.weekdays]..sort();
    final planned = [for (final day in base.days) day.weekday]..sort();
    final count = request.daysPerWeek > 0
        ? request.daysPerWeek
        : planned.length;
    if (planned.length == count) return planned;
    final saved = [
      if (answers[OnboardingData.trainingDaysId] case final List names)
        for (final name in names)
          if (OnboardingData.weekdays.indexOf('$name') case final index
              when index >= 0)
            index + 1,
    ]..sort();
    if (saved.length == count) return saved;
    return [..._fillOrder.take(count)]..sort();
  }
}
