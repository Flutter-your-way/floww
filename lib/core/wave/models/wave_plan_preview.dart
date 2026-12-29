import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_plan_proposal.dart';

typedef WavePlanExercise = ({String name, String dose});

typedef WavePlanStat = ({String value, String label});

class WavePlanPreviewDay {
  const WavePlanPreviewDay({
    required this.date,
    this.name = '',
    this.minutes = 0,
    this.exercises = const [],
    this.isKept = false,
  });

  factory WavePlanPreviewDay.fromJson(Map<String, dynamic> json) =>
      WavePlanPreviewDay(
        date: DateTime.parse(json['date'] as String),
        name: json['name'] as String? ?? '',
        minutes: (json['minutes'] as num? ?? 0).toInt(),
        exercises: [
          for (final item in (json['exercises'] as List? ?? const [])) '$item',
        ],
        isKept: json['isKept'] as bool? ?? false,
      );

  static const String restLabel = 'Rest day';
  static const String keptLabel = 'In progress, so it stays';
  static const String separator = ' · ';

  final DateTime date;
  final String name;
  final int minutes;
  final List<String> exercises;
  final bool isKept;

  bool get isRest => name.isEmpty;

  String get title => isRest ? restLabel : name;

  String get dateLabel => AppDateUtils.shortWeekday(date);

  String get dayLabel => '${date.day}';

  String get fullDateLabel => '$dateLabel, ${AppDateUtils.dayMonth(date)}';

  String get detail => isKept
      ? keptLabel
      : '$minutes min · ${exercises.length} '
            '${exercises.length == 1 ? 'exercise' : 'exercises'}';

  List<WavePlanExercise> get exerciseRows => [
    for (final exercise in exercises)
      switch (exercise.lastIndexOf(separator)) {
        -1 => (name: exercise, dose: ''),
        final split => (
          name: exercise.substring(0, split),
          dose: exercise.substring(split + separator.length),
        ),
      },
  ];

  Map<String, dynamic> toJson() => {
    'date': AppDateUtils.dateKey(date),
    'name': name,
    'minutes': minutes,
    'exercises': exercises,
    if (isKept) 'isKept': isKept,
  };
}

class WavePlanPreview {
  const WavePlanPreview({
    required this.proposal,
    required this.summary,
    required this.reasons,
    required this.notes,
    required this.days,
    this.startsLater = false,
  });

  static WavePlanPreview? fromJson(Object? value) {
    if (value is! Map || value['proposal'] is! Map) return null;
    return WavePlanPreview(
      proposal: WorkoutPlanProposal.fromJson(
        Map<String, dynamic>.from(value['proposal'] as Map),
      ),
      summary: value['summary'] as String? ?? '',
      reasons: _textsOf(value['reasons']),
      notes: _textsOf(value['notes']),
      startsLater: value['startsLater'] as bool? ?? false,
      days: [
        if (value['days'] case final List days)
          for (final day in days)
            if (day is Map)
              WavePlanPreviewDay.fromJson(Map<String, dynamic>.from(day)),
      ],
    );
  }

  final WorkoutPlanProposal proposal;
  final String summary;
  final List<String> reasons;
  final List<String> notes;
  final List<WavePlanPreviewDay> days;
  final bool startsLater;

  bool get showsWholePlan => days.length >= proposal.program.runDays;

  List<List<WavePlanPreviewDay>> get weeks => [
    for (var start = 0; start < days.length; start += DateTime.daysPerWeek)
      days.skip(start).take(DateTime.daysPerWeek).toList(),
  ];

  String get level => proposal.program.level;

  WorkoutDiscipline get discipline =>
      WorkoutDiscipline.ofProgram(proposal.program);

  List<WavePlanStat> get stats {
    final program = proposal.program;
    final minutes = [
      for (final day in days)
        if (!day.isRest && !day.isKept) day.minutes,
    ]..sort();
    return [
      (
        value: '${program.sessionsPerWeek}',
        label: program.sessionsPerWeek == 1 ? 'day a week' : 'days a week',
      ),
      if (minutes.isNotEmpty)
        (
          value: minutes.first == minutes.last
              ? '${minutes.first}'
              : '${minutes.first}-${minutes.last}',
          label: 'minutes',
        ),
      if (program.runsWholeWeeks)
        (
          value: '${program.weeks}',
          label: program.weeks == 1 ? 'week' : 'weeks',
        )
      else
        (value: '${program.runDays}', label: 'days'),
    ];
  }

  static String balanceOf(List<WavePlanPreviewDay> week) {
    final rest = week.where((day) => day.isRest).length;
    final workouts = week.length - rest;
    return '$workouts ${workouts == 1 ? 'workout' : 'workouts'}'
        '${rest == 0 ? '' : '${WavePlanPreviewDay.separator}$rest rest'}';
  }

  static String rangeOf(List<WavePlanPreviewDay> week) =>
      '${AppDateUtils.dayMonth(week.first.date)} to '
      '${AppDateUtils.dayMonth(week.last.date)}';

  static List<String> _textsOf(Object? value) => [
    if (value is List)
      for (final item in value) '$item',
  ];

  Map<String, dynamic> toJson() => {
    'proposal': proposal.toJson(),
    'summary': summary,
    'reasons': reasons,
    'notes': notes,
    if (startsLater) 'startsLater': startsLater,
    'days': [for (final day in days) day.toJson()],
  };
}
