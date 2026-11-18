import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';

class CalisthenicsProfileBuilder {
  CalisthenicsProfileBuilder._();

  static const String equipmentKey = 'cal_equipment';
  static const String bodyweightKey = 'cal_bodyweight';
  static const String healthKey = 'cal_health';
  static const String painKey = 'cal_injuries';
  static const String primaryKey = 'cal_primary_skill';
  static const String secondaryKey = 'cal_secondary_skill';
  static const String noneOption = 'None';
  static const int teenMaxAge = 17;
  static const int olderMinAge = 50;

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

  static CalAgeBand ageBandOf(Object? dob, {DateTime? now}) {
    final born = dob is DateTime ? dob : DateTime.tryParse('$dob');
    if (born == null) return CalAgeBand.adult;
    final today = now ?? DateTime.now();
    var age = today.year - born.year;
    if (today.month < born.month ||
        (today.month == born.month && today.day < born.day)) {
      age--;
    }
    if (age <= teenMaxAge) return CalAgeBand.teen;
    if (age >= olderMinAge) return CalAgeBand.older;
    return CalAgeBand.adult;
  }

  static CalisthenicsProfile profileOf(Map<String, dynamic> answers) {
    final bodyweight = answers[bodyweightKey] ?? answers['weight'];
    final height = answers['height'];
    final health = answers[healthKey];
    final pain = answers[painKey];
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
      healthAnswered: health is List,
      painJoints: {
        for (final item in _listOf(pain))
          if (item != noneOption) item,
      },
      painAnswered: pain is List,
      primarySkill: primary,
      secondarySkill: secondary == primary ? null : secondary,
    );
    return profile.copyWith(results: CalisthenicsPlacement.resultsOf(answers));
  }

  static List<String> _listOf(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is String) item,
  ];
}
