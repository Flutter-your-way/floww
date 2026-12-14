import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/workout/models/start_dose.dart';
import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/models/cal_user_state.dart';
import 'package:floww/core/safety/models/health_screening.dart';

enum CalAgeBand { adult, older }

class CalisthenicsProfile {
  const CalisthenicsProfile({
    this.gear = const {},
    this.results = const {},
    this.bodyweightKg,
    this.heightCm,
    this.ageBand = CalAgeBand.adult,
    this.healthFlags = const [],
    this.healthAnswered = false,
    this.risksAnswered = false,
    this.screening = HealthScreening.empty,
    this.painJoints = const {},
    this.pastPainJoints = const {},
    this.painAnswered = false,
    this.primarySkill,
    this.secondarySkill,
    this.state = CalUserState.empty,
    this.startDose = StartDose.none,
    this.sessionMinutes,
    this.provisionalLevel,
  });

  static const CalisthenicsProfile standard = CalisthenicsProfile();

  static const double heavyBmi = 30;
  static const String pregnancyFlag = 'Pregnant or postpartum';

  final Set<CalGear> gear;
  final Map<String, double> results;
  final double? bodyweightKg;
  final double? heightCm;
  final CalAgeBand ageBand;
  final List<String> healthFlags;
  final bool healthAnswered;
  final bool risksAnswered;
  final HealthScreening screening;
  final Set<String> painJoints;
  final Set<String> pastPainJoints;
  final bool painAnswered;
  final String? primarySkill;
  final String? secondarySkill;
  final CalUserState state;

  bool owns(CalGear item) => gear.contains(item);

  bool get hasPullUpBar => owns(CalGear.pullUpBar) || owns(CalGear.rings);

  double? get bmi {
    final weight = bodyweightKg;
    final height = heightCm;
    if (weight == null || height == null || height <= 0) return null;
    final meters = height / 100;
    return weight / (meters * meters);
  }

  bool get isHeavy => (bmi ?? 0) >= heavyBmi;

  bool get usesAltGates => isHeavy || !hasPullUpBar;

  bool get isHealthCleared => !screening.needsClearance;

  bool get isPregnant =>
      screening.pregnant || healthFlags.contains(pregnancyFlag);

  bool get hasInversionRisk => screening.inversionRisk;

  bool get hasNeckRisk => screening.neckRisk;

  bool get limitsEffort => screening.limitsEffort;

  bool get isOlder => ageBand == CalAgeBand.older;

  bool get hasKneePain => painJoints.contains('Knee');

  String? get activePrimary =>
      state.hasSkillGoals ? state.primarySkill : primarySkill;

  String? get activeSecondary =>
      state.hasSkillGoals ? state.secondarySkill : secondarySkill;

  Map<String, double> get latestResults => {...results, ...state.retest};

  final StartDose startDose;
  final int? sessionMinutes;
  final CalLevel? provisionalLevel;

  CalisthenicsProfile copyWith({
    CalUserState? state,
    Map<String, double>? results,
    StartDose? startDose,
    int? sessionMinutes,
    CalLevel? provisionalLevel,
  }) => CalisthenicsProfile(
    gear: gear,
    results: results ?? this.results,
    bodyweightKg: bodyweightKg,
    heightCm: heightCm,
    ageBand: ageBand,
    healthFlags: healthFlags,
    healthAnswered: healthAnswered,
    risksAnswered: risksAnswered,
    screening: screening,
    painJoints: painJoints,
    pastPainJoints: pastPainJoints,
    painAnswered: painAnswered,
    primarySkill: primarySkill,
    secondarySkill: secondarySkill,
    state: state ?? this.state,
    startDose: startDose ?? this.startDose,
    sessionMinutes: sessionMinutes ?? this.sessionMinutes,
    provisionalLevel: provisionalLevel ?? this.provisionalLevel,
  );
}
