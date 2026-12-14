import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';

class GymExercise {
  const GymExercise({
    required this.id,
    required this.name,
    required this.pattern,
    required this.subPattern,
    required this.muscle,
    required this.primaryMuscles,
    required this.minLevel,
    required this.equipment,
    required this.isCompound,
    required this.dose,
    required this.unit,
    required this.rest,
    required this.increment,
    required this.cues,
    required this.errors,
    required this.caution,
    this.basicOk = true,
    this.homeOk = true,
    this.tags = const [],
    this.regressionId,
    this.progressionId,
    this.basicSwapId,
    this.homeSwapId,
  });

  final String id;
  final String name;
  final GymPattern pattern;
  final String subPattern;
  final String muscle;
  final String primaryMuscles;
  final CalLevel minLevel;
  final String equipment;
  final bool basicOk;
  final bool homeOk;
  final bool isCompound;
  final String dose;
  final GymUnit unit;
  final int rest;
  final String increment;
  final List<GymLoadTag> tags;
  final String cues;
  final String errors;
  final String? regressionId;
  final String? progressionId;
  final String? basicSwapId;
  final String? homeSwapId;
  final String caution;

  bool fits(GymType type) => switch (type) {
    GymType.full => true,
    GymType.basic => basicOk,
    GymType.home => homeOk,
  };

  String? swapFor(GymType type) => switch (type) {
    GymType.full => null,
    GymType.basic => basicOk ? null : basicSwapId,
    GymType.home => homeOk ? null : homeSwapId,
  };
}
