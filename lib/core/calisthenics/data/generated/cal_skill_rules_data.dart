import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_skill.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';

class CalSkillRulesData {
  CalSkillRulesData._();

  static const String intro =
      'Replaces the old stacked skill-day plans. Sessions holds the scheduled skill rows; this sheet holds the tags, weekly caps and swap rules. Skill minutes are part of the session length, never on top of it.';

  static const List<CalLoadTagRule> tags = [
    CalLoadTagRule(
      tag: CalLoadTag.sa,
      meaning: 'Straight-arm tendon load (biceps tendon, anterior shoulder)',
      examples:
          'Front lever, planche, planche lean, pseudo planche push-up, human flag, FL raises',
      minRest:
          '48 h for the SAME skill; different straight-arm skills may fall on consecutive days, each day counts toward the weekly SA cap',
      why: 'Tendons adapt slower than muscle',
    ),
    CalLoadTagRule(
      tag: CalLoadTag.se,
      meaning: 'Shoulder-extension load at end range',
      examples: 'Back lever, skin the cat, German hang',
      minRest: '48 h (and never two days in a row)',
      why:
          'Highest anterior-shoulder and biceps-tendon demand; needs screen S3',
    ),
    CalLoadTagRule(
      tag: CalLoadTag.wr,
      meaning: 'High wrist-extension load',
      examples:
          'Handstand work, HSPU, pike push-ups, crow, planche, elbow lever',
      minRest: 'None (weekly cap)',
      why: 'Wrists tolerate frequent low load but not stacked heavy days',
    ),
    CalLoadTagRule(
      tag: CalLoadTag.ef,
      meaning: 'Heavy elbow-flexor loading',
      examples:
          'Weighted pull-ups/chin-ups, one-arm chin-up work, muscle-up, front lever rows, archer pull-ups',
      minRest: '48 h between heavy days (never two days in a row)',
      why: 'Elbow tendinopathy risk when pulling is stacked',
    ),
    CalLoadTagRule(
      tag: CalLoadTag.sd,
      meaning: 'Shoulder depression / support (not capped)',
      examples: 'L-sit, support holds, ring support',
      minRest: 'None',
      why: 'Low risk; tracked for completeness',
    ),
  ];

  static const List<CalLevelCaps> caps = [
    CalLevelCaps(
      level: CalLevel.ub,
      saDays: 0,
      seDays: 0,
      wrDays: 3,
      efDays: 2,
      straightArmPerDay: 0,
      skillBudgetMinutes: 8,
    ),
    CalLevelCaps(
      level: CalLevel.bg,
      saDays: 1,
      seDays: 0,
      wrDays: 3,
      efDays: 2,
      straightArmPerDay: 1,
      skillBudgetMinutes: 10,
    ),
    CalLevelCaps(
      level: CalLevel.bi,
      saDays: 3,
      seDays: 1,
      wrDays: 3,
      efDays: 3,
      straightArmPerDay: 2,
      skillBudgetMinutes: 12,
    ),
    CalLevelCaps(
      level: CalLevel.ia,
      saDays: 3,
      seDays: 2,
      wrDays: 4,
      efDays: 3,
      straightArmPerDay: 2,
      skillBudgetMinutes: 25,
    ),
    CalLevelCaps(
      level: CalLevel.ad,
      saDays: 3,
      seDays: 2,
      wrDays: 4,
      efDays: 3,
      straightArmPerDay: 2,
      skillBudgetMinutes: 30,
    ),
  ];

  static const String capsNote =
      'Caps are coaching heuristics (tunable defaults), not research thresholds. Tune them with user injury and retention data. The Weekly Calendar sheet checks every program against them.';

  static const List<CalSlotRule> slots = [
    CalSlotRule(
      type: CalSlotType.sa,
      defaultRow: 'Defined per program in Sessions col S',
      tracks: ['SK-FL', 'SK-PL', 'SK-PP', 'SK-HF'],
      swapRule:
          'User primary/secondary skill replaces the default at their current stage; blocked if the weekly SA cap would be exceeded',
      notes:
          'Primary skill gets 2 SA slots/week, secondary 1; rotate each 6-week block',
    ),
    CalSlotRule(
      type: CalSlotType.se,
      defaultRow: 'Back lever / German hang row',
      tracks: ['SK-BL'],
      swapRule: 'Only if screen S3 is passed and the user chose back lever',
      notes: 'Counts toward SE cap',
    ),
    CalSlotRule(
      type: CalSlotType.wr,
      defaultRow: 'Handstand row',
      tracks: [
        'SK-HS1',
        'SK-HS2',
        'SK-HS3',
        'SK-HS4',
        'SK-CR',
        'SK-FS',
        'SK-EL',
        'SK-PH',
      ],
      swapRule:
          'Swap freely inside the WR cap; press-to-handstand needs a 30 s wall handstand',
      notes: 'Wrist screen S1 must pass',
    ),
    CalSlotRule(
      type: CalSlotType.ef,
      defaultRow: 'Muscle-up row',
      tracks: ['SK-MU', 'SK-OC'],
      swapRule:
          'Swap inside the EF cap; never on the same day as weighted pulls above +25% BW',
      notes: 'Needs 10 strict pull-ups and screens S1 and S3',
    ),
    CalSlotRule(
      type: CalSlotType.sd,
      defaultRow: 'L-sit / support row',
      tracks: ['SK-LS'],
      swapRule: 'Swap freely',
      notes: 'Low risk',
    ),
    CalSlotRule(
      type: CalSlotType.nl,
      defaultRow: 'No-load swing / roll prep',
      tracks: ['SK-IH', 'SK-BS', 'SK-RL'],
      swapRule: 'Swap freely',
      notes: 'Beginners only',
    ),
  ];

  static const List<String> priorityModel = [
    'The user picks ONE primary and optionally ONE secondary skill. All other tracks stay in maintenance (one light exposure per week or none).',
    'Primary gets two slots a week, secondary one. Both must respect the caps in table B.',
    'Stage advances follow Skill Stages "Advance when…"; progress is by stage, never by calendar.',
    'Skill rows come early in the session and are fresh and submaximal (Science & Safety).',
    'If a session runs over its time budget (Weekly Calendar), the app drops accessory and core sets first. Prehab rows are never dropped.',
  ];
}
