import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';

class CalSkill {
  const CalSkill({
    required this.id,
    required this.name,
    required this.tier,
    required this.stageCount,
    required this.levelsCovered,
    required this.prerequisite,
    required this.jointStress,
    required this.timeToMaster,
    required this.equipment,
    required this.guide,
    required this.notes,
  });

  final String id;
  final String name;
  final int tier;
  final int stageCount;
  final String levelsCovered;
  final String prerequisite;
  final String jointStress;
  final String timeToMaster;
  final String equipment;
  final String guide;
  final String notes;

  bool get hasFullGuide => guide.startsWith('Full guide');
}

class CalSkillStage {
  const CalSkillStage({
    required this.id,
    required this.skillId,
    required this.stage,
    required this.level,
    required this.exerciseId,
    required this.name,
    required this.sets,
    required this.min,
    required this.max,
    required this.unit,
    required this.rest,
    required this.perWeek,
    required this.advanceWhen,
    required this.cues,
    required this.errors,
  });

  final String id;
  final String skillId;
  final int stage;
  final CalLevel level;
  final String exerciseId;
  final String name;
  final int sets;
  final double min;
  final double max;
  final CalUnit unit;
  final int rest;
  final int perWeek;
  final String advanceWhen;
  final String cues;
  final String errors;

  String get prescription {
    final low = min.round();
    final high = max.round();
    return '$sets × ${low == high ? '$low' : '$low–$high'} ${unit.code}';
  }
}

class CalSkillLock {
  const CalSkillLock({
    required this.skillId,
    required this.screens,
    required this.behaviour,
  });

  final String skillId;
  final List<String> screens;
  final String behaviour;
}

class CalLoadTagRule {
  const CalLoadTagRule({
    required this.tag,
    required this.meaning,
    required this.examples,
    required this.minRest,
    required this.why,
  });

  final CalLoadTag tag;
  final String meaning;
  final String examples;
  final String minRest;
  final String why;
}

class CalLevelCaps {
  const CalLevelCaps({
    required this.level,
    required this.saDays,
    required this.seDays,
    required this.wrDays,
    required this.efDays,
    required this.straightArmPerDay,
    required this.skillBudgetMinutes,
  });

  final CalLevel level;
  final int saDays;
  final int seDays;
  final int wrDays;
  final int efDays;
  final int straightArmPerDay;
  final int skillBudgetMinutes;

  int daysFor(CalLoadTag tag) => switch (tag) {
    CalLoadTag.sa => saDays,
    CalLoadTag.se => seDays,
    CalLoadTag.wr => wrDays,
    CalLoadTag.ef => efDays,
    CalLoadTag.sd => DateTime.daysPerWeek,
  };
}

class CalSlotRule {
  const CalSlotRule({
    required this.type,
    required this.defaultRow,
    required this.tracks,
    required this.swapRule,
    required this.notes,
  });

  final CalSlotType type;
  final String defaultRow;
  final List<String> tracks;
  final String swapRule;
  final String notes;
}
