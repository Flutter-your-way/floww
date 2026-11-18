import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_schedule.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';

enum CalItemKind {
  warmUp('w'),
  main('m'),
  coolDown('c');

  const CalItemKind(this.code);

  final String code;

  static CalItemKind? fromCode(String code) {
    for (final kind in values) {
      if (kind.code == code) return kind;
    }
    return null;
  }
}

class CalSlotChoice {
  const CalSlotChoice({
    required this.exerciseId,
    required this.name,
    required this.sets,
    required this.min,
    required this.max,
    required this.unit,
    required this.rest,
    required this.tags,
    this.skillId,
    this.stage,
    this.note,
    this.isSwap = false,
    this.isDropped = false,
    this.volumeShare = 1,
    this.isLock = false,
  });

  final String exerciseId;
  final String name;
  final int sets;
  final int min;
  final int max;
  final CalUnit unit;
  final int rest;
  final List<CalLoadTag> tags;
  final String? skillId;
  final int? stage;
  final String? note;
  final bool isSwap;
  final bool isDropped;
  final double volumeShare;
  final bool isLock;
}

class CalPlannedItem {
  const CalPlannedItem({
    required this.kind,
    required this.programId,
    required this.day,
    required this.week,
    required this.seq,
    required this.exerciseId,
    required this.name,
    required this.sets,
    required this.min,
    required this.max,
    required this.unit,
    required this.rest,
    this.block,
    this.pattern,
    this.effort = '',
    this.note = '',
    this.caution = '',
    this.dose = '',
    this.purpose = '',
    this.tags = const [],
    this.slot,
    this.skillId,
    this.stage,
    this.defaultExerciseId,
    this.equipmentNeeded = false,
    this.swapReason,
    this.minutes = 0,
  });

  final CalItemKind kind;
  final String programId;
  final int day;
  final int week;
  final int seq;
  final String exerciseId;
  final String name;
  final int sets;
  final int min;
  final int max;
  final CalUnit unit;
  final int rest;
  final CalBlock? block;
  final CalPattern? pattern;
  final String effort;
  final String note;
  final String caution;
  final String dose;
  final String purpose;
  final List<CalLoadTag> tags;
  final String? slot;
  final String? skillId;
  final int? stage;
  final String? defaultExerciseId;
  final bool equipmentNeeded;
  final String? swapReason;
  final double minutes;

  bool get isMain => kind == CalItemKind.main;

  bool get isSkill => block == CalBlock.skill;

  int get hardSets => pattern?.isHardSet == true ? sets : 0;

  CalPlannedItem copyWith({int? sets, int? rest, String? note}) =>
      CalPlannedItem(
        kind: kind,
        programId: programId,
        day: day,
        week: week,
        seq: seq,
        exerciseId: exerciseId,
        name: name,
        sets: sets ?? this.sets,
        min: min,
        max: max,
        unit: unit,
        rest: rest ?? this.rest,
        block: block,
        pattern: pattern,
        effort: effort,
        note: note ?? this.note,
        caution: caution,
        dose: dose,
        purpose: purpose,
        tags: tags,
        slot: slot,
        skillId: skillId,
        stage: stage,
        defaultExerciseId: defaultExerciseId,
        equipmentNeeded: equipmentNeeded,
        swapReason: swapReason,
        minutes: minutes,
      );
}

class CalPlannedSession {
  const CalPlannedSession({
    required this.program,
    required this.day,
    required this.week,
    required this.items,
    required this.notes,
    required this.minutes,
    required this.budgetMinutes,
    this.addOn,
    this.isRestricted = false,
  });

  final CalProgram program;
  final CalProgramDay day;
  final CalPeriodWeek week;
  final List<CalPlannedItem> items;
  final List<String> notes;
  final int minutes;
  final int budgetMinutes;
  final CalProgram? addOn;
  final bool isRestricted;

  List<CalPlannedItem> get mainItems => [
    for (final item in items)
      if (item.isMain) item,
  ];

  int setsOf(CalPattern pattern) => [
    for (final item in mainItems)
      if (item.pattern == pattern) item.sets,
  ].fold(0, (sum, sets) => sum + sets);
}
