import 'package:floww/core/workout/models/workout_day_focus.dart';
import 'package:floww/core/workout/models/workout_exercise_request.dart';

class WorkoutDayRequest {
  const WorkoutDayRequest(
    this.weekday,
    this.focus, {
    this.others = const [],
    this.minutes = 0,
    this.onlyThese = false,
    this.exercises = const [],
  });

  final int weekday;
  final WorkoutDayFocus focus;
  final List<WorkoutDayFocus> others;
  final int minutes;
  final bool onlyThese;
  final List<WorkoutExerciseRequest> exercises;

  List<WorkoutDayFocus> get focuses => [focus, ...others];

  bool get hasYoga => focuses.contains(WorkoutDayFocus.yoga);

  bool get isYoga => focuses.every((item) => item == WorkoutDayFocus.yoga);

  bool get isCalisthenics => focuses.contains(WorkoutDayFocus.calisthenics);

  String get label {
    final labels = [for (final item in focuses) item.label];
    return labels.length == 1
        ? labels.single
        : '${labels.sublist(0, labels.length - 1).join(', ')} & ${labels.last}';
  }

  List<String> get muscles {
    final lists = [
      for (final item in focuses)
        if (item.muscles.isNotEmpty) item.muscles,
    ];
    if (lists.length < 2) return lists.firstOrNull ?? const [];
    final longest = lists.fold(
      0,
      (length, list) => list.length > length ? list.length : length,
    );
    return [
      for (var index = 0; index < longest; index++)
        for (final list in lists) list[index % list.length],
    ];
  }

  WorkoutDayRequest _joinedWith(WorkoutDayRequest other) => WorkoutDayRequest(
    weekday,
    focus,
    others: [...others, if (!focuses.contains(other.focus)) other.focus],
    minutes: minutes > 0 ? minutes : other.minutes,
    onlyThese: onlyThese || other.onlyThese,
    exercises: [...exercises, ...other.exercises],
  );

  static List<WorkoutDayRequest> listOf(Object? value) {
    if (value is! List) return const [];
    final days = <int, WorkoutDayRequest>{};
    for (final item in value) {
      if (item is! Map) continue;
      final weekday = item['weekday'];
      final focus = WorkoutDayFocus.of(item['focus']);
      if (weekday is! num || focus == null) continue;
      final day = weekday.toInt();
      if (day < DateTime.monday || day > DateTime.sunday) continue;
      final request = WorkoutDayRequest(
        day,
        focus,
        minutes: (item['minutes'] as num? ?? 0).toInt(),
        onlyThese: item['onlyThese'] as bool? ?? false,
        exercises: WorkoutExerciseRequest.listOf(item['exercises']),
      );
      days[day] = days[day]?._joinedWith(request) ?? request;
    }
    return [...days.values]..sort((a, b) => a.weekday.compareTo(b.weekday));
  }

  List<Map<String, dynamic>> toJson() => [
    for (final (index, item) in focuses.indexed)
      {
        'weekday': weekday,
        'focus': item.label,
        'minutes': minutes,
        'onlyThese': index == 0 && onlyThese,
        'exercises': [
          if (index == 0)
            for (final exercise in exercises) exercise.toJson(),
        ],
      },
  ];
}
