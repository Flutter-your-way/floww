import 'package:floww/core/gym/models/gym_period_week.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';

enum GymItemKind {
  warmUp('w'),
  main('m'),
  coolDown('c');

  const GymItemKind(this.code);

  final String code;

  static GymItemKind? fromCode(String code) {
    for (final kind in values) {
      if (kind.code == code) return kind;
    }
    return null;
  }
}

class GymPlannedItem {
  const GymPlannedItem({
    required this.programId,
    required this.day,
    required this.week,
    required this.kind,
    required this.seq,
    required this.exerciseId,
    required this.name,
    required this.sets,
    required this.min,
    required this.max,
    required this.unit,
    required this.rest,
    required this.minutes,
    this.block,
    this.pattern,
    this.effort = '',
    this.loadGuide = '',
    this.rule = '',
    this.dose = '',
    this.purpose = '',
    this.muscle = '',
    this.tags = const [],
    this.isMainLift = false,
    this.defaultExerciseId,
    this.swapReason,
    this.caution = '',
  });

  final String programId;
  final int day;
  final int week;
  final GymItemKind kind;
  final int seq;
  final String exerciseId;
  final String name;
  final int sets;
  final int min;
  final int max;
  final GymUnit unit;
  final int rest;
  final double minutes;
  final GymBlock? block;
  final GymPattern? pattern;
  final String effort;
  final String loadGuide;
  final String rule;
  final String dose;
  final String purpose;
  final String muscle;
  final List<GymLoadTag> tags;
  final bool isMainLift;
  final String? defaultExerciseId;
  final String? swapReason;
  final String caution;

  bool get isMain => kind == GymItemKind.main;

  bool get isPrehab => block == GymBlock.prehab;

  GymPlannedItem copyWith({int? seq, int? sets, int? rest, String? effort}) =>
      GymPlannedItem(
        programId: programId,
        day: day,
        week: week,
        kind: kind,
        seq: seq ?? this.seq,
        exerciseId: exerciseId,
        name: name,
        sets: sets ?? this.sets,
        min: min,
        max: max,
        unit: unit,
        rest: rest ?? this.rest,
        minutes: minutes,
        block: block,
        pattern: pattern,
        effort: effort ?? this.effort,
        loadGuide: loadGuide,
        rule: rule,
        dose: dose,
        purpose: purpose,
        muscle: muscle,
        tags: tags,
        isMainLift: isMainLift,
        defaultExerciseId: defaultExerciseId,
        swapReason: swapReason,
        caution: caution,
      );
}

class GymPlannedSession {
  const GymPlannedSession({
    required this.program,
    required this.day,
    required this.period,
    required this.items,
    required this.minutes,
    required this.budget,
    required this.notes,
    this.floorMinutes,
  });

  final GymProgram program;
  final GymProgramDay day;
  final GymPeriodWeek period;
  final List<GymPlannedItem> items;
  final int minutes;
  final int budget;
  final List<String> notes;
  final double? floorMinutes;

  bool get overBudget => minutes > budget;

  List<GymPlannedItem> get mains => [
    for (final item in items)
      if (item.isMain) item,
  ];
}
