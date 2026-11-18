import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';

class CalExercise {
  const CalExercise({
    required this.id,
    required this.name,
    required this.category,
    required this.subPattern,
    required this.levels,
    required this.equipment,
    required this.muscles,
    required this.type,
    required this.dose,
    required this.unit,
    required this.rest,
    required this.cues,
    required this.errors,
    required this.caution,
    required this.shares,
    this.minLevel,
    this.skillId,
    this.stage,
    this.needs = const [],
    this.regressionId,
    this.progressionId,
    this.mediaUrl,
    this.tags = const [],
  });

  final String id;
  final String name;
  final CalCategory category;
  final String subPattern;
  final List<CalLevel> levels;
  final CalLevel? minLevel;
  final String? skillId;
  final int? stage;
  final List<String> equipment;
  final List<Set<CalGear>> needs;
  final String muscles;
  final Map<String, double> shares;
  final CalExerciseType type;
  final String dose;
  final CalUnit unit;
  final int rest;
  final String cues;
  final String errors;
  final String? regressionId;
  final String? progressionId;
  final String caution;
  final String? mediaUrl;
  final List<String> tags;

  bool get isTimed => unit.isDuration;

  bool fitsGear(Set<CalGear> owned) => CalGear.meets(needs, owned);
}
