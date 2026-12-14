import 'package:floww/core/gym/models/gym_taxonomy.dart';

class GymSessionRow {
  const GymSessionRow({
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
    required this.loadGuide,
    required this.rule,
    required this.estMinutes,
    required this.muscle,
    this.tags = const [],
    this.isMainLift = false,
  });

  final String programId;
  final int day;
  final GymBlock block;
  final String exerciseId;
  final String name;
  final GymPattern pattern;
  final int sets;
  final int min;
  final int max;
  final GymUnit unit;
  final int rest;
  final String effort;
  final String loadGuide;
  final String rule;
  final List<GymLoadTag> tags;
  final bool isMainLift;
  final double estMinutes;
  final String muscle;

  bool get isPrehab => block == GymBlock.prehab;

  bool get isHard => pattern.isHard;

  String get range => min == max ? '$min' : '$min–$max';

  String prescriptionFor(int setCount) => '$setCount × $range ${unit.code}';
}
