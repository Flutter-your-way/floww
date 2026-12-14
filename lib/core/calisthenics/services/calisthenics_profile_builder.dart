import 'package:floww/core/workout/models/start_dose.dart';
import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/safety/models/health_screening.dart';
import 'package:floww/core/safety/services/age_policy.dart';

class CalisthenicsProfileBuilder {
  CalisthenicsProfileBuilder._();

  static const String equipmentKey = 'cal_equipment';
  static const String bodyweightKey = 'cal_bodyweight';
  static const String healthKey = 'cal_health';
  static const String painKey = 'cal_injuries';
  static const String sharedPainKey = 'injuries';
  static const String painLevelPrefix = 'pain_';
  static const int painFlagLevel = 3;
  static const String primaryKey = 'cal_primary_skill';
  static const String secondaryKey = 'cal_secondary_skill';
  static const String noneOption = 'None';

  static const Map<String, String> _legacySkills = {
    'L-Sit': 'SK-LS',
    'Handstand': 'SK-HS2',
    'Muscle-Up': 'SK-MU',
    'Front Lever': 'SK-FL',
    'Planche': 'SK-PL',
    'Human Flag': 'SK-HF',
  };

  static String? skillIdOf(Object? value) {
    if (value is! String || value.isEmpty || value == noneOption) return null;
    if (CalisthenicsLibrary.skill(value) != null) return value;
    for (final skill in CalisthenicsLibrary.skills) {
      if (skill.name == value) return skill.id;
    }
    return _legacySkills[value];
  }

  static CalAgeBand ageBandOf(Object? dob, {DateTime? now}) =>
      AgePolicy.isOlderAdult(dob, now: now)
      ? CalAgeBand.older
      : CalAgeBand.adult;

  static CalisthenicsProfile profileOf(Map<String, dynamic> answers) {
    final bodyweight = answers[bodyweightKey] ?? answers['weight'];
    final height = answers['height'];
    final health = answers[healthKey];
    final screening = HealthScreening.fromAnswers(answers);
    final pain = answers[sharedPainKey] ?? answers[painKey];
    final goals = _listOf(answers['cal_skill_goals']);
    final primary =
        skillIdOf(answers[primaryKey]) ??
        (goals.isEmpty ? null : skillIdOf(goals.first));
    final secondary =
        skillIdOf(answers[secondaryKey]) ??
        (answers[primaryKey] == null && goals.length > 1
            ? skillIdOf(goals[1])
            : null);
    final profile = CalisthenicsProfile(
      gear: CalGear.fromLabels(_listOf(answers[equipmentKey])),
      bodyweightKg: bodyweight is num ? bodyweight.toDouble() : null,
      heightCm: height is num ? height.toDouble() : null,
      ageBand: ageBandOf(answers['dob']),
      healthFlags: [
        for (final item in _listOf(health))
          if (item != noneOption) item,
      ],
      healthAnswered: screening.isComplete || health is List,
      risksAnswered: screening.isComplete && health is List,
      screening: screening,
      painJoints: {
        for (final item in _listOf(pain))
          if (item != noneOption && _flagsPain(answers, item)) item,
      },
      pastPainJoints: {
        for (final item in _listOf(pain))
          if (item != noneOption && !_flagsPain(answers, item)) item,
      },
      painAnswered: pain is List,
      primarySkill: primary,
      secondarySkill: secondary == primary ? null : secondary,
    );
    return profile.copyWith(
      results: CalisthenicsPlacement.resultsOf(answers),
      startDose: StartDose.fromAnswers(answers),
      sessionMinutes: _sessionMinutesOf(answers['session_length']),
      provisionalLevel: _selfReported(answers)
          ? CalisthenicsPlacement.provisionalLevelOf(answers)
          : null,
    );
  }

  static bool _selfReported(Map<String, dynamic> answers) {
    if (!answers.containsKey(CalisthenicsPlacement.pushUps)) return false;
    return !CalisthenicsPlacement.gates.any(
      (gate) =>
          !CalisthenicsPlacement.selfReportIds.contains(gate.id) &&
          answers[gate.id] is num,
    );
  }

  static int? _sessionMinutesOf(Object? value) {
    if (value is! String) return null;
    return int.tryParse(value.split(' ').first.replaceAll('+', ''));
  }

  static bool _flagsPain(Map<String, dynamic> answers, String joint) {
    final level = answers['$painLevelPrefix${joint.toLowerCase()}'];
    return level is! num || level >= painFlagLevel;
  }

  static List<String> _listOf(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is String) item,
  ];
}
