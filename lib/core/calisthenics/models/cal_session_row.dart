import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';

class CalSessionRow {
  const CalSessionRow({
    required this.programId,
    required this.day,
    required this.block,
    required this.exerciseId,
    required this.name,
    required this.pattern,
    required this.sets,
    required this.min,
    required this.max,
    required this.unit,
    required this.rest,
    required this.effort,
    required this.note,
    required this.estMinutes,
    this.week,
    this.tags = const [],
    this.slot,
    this.mainLift,
  });

  final String programId;
  final int? week;
  final int day;
  final CalBlock block;
  final String exerciseId;
  final String name;
  final CalPattern pattern;
  final int sets;
  final double? min;
  final double? max;
  final CalUnit unit;
  final int rest;
  final String effort;
  final String note;
  final List<CalLoadTag> tags;
  final double estMinutes;
  final String? slot;
  final bool? mainLift;

  bool get isTemplate => week == null;

  bool get isMaxTest => min == null;

  bool get isSkillSlot => slot != null;

  int get minValue => (min ?? 1).round();

  int get maxValue => (max ?? min ?? 1).round();

  String get range => isMaxTest
      ? 'Max'
      : minValue == maxValue
      ? '$minValue'
      : '$minValue–$maxValue';

  String prescriptionFor(int setCount) => '$setCount × $range ${unit.code}';

  String get prescription => prescriptionFor(sets);
}
