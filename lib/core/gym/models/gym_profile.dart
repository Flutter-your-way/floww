import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';

enum GymSplitPreference {
  recommended('Recommended'),
  fullBody('Full Body'),
  upperLower('Upper Lower'),
  pushPullLegs('Push Pull Legs'),
  broSplit('Bro Split');

  const GymSplitPreference(this.answer);

  final String answer;

  static GymSplitPreference of(Object? answer) {
    for (final value in values) {
      if (value.answer == answer) return value;
    }
    return GymSplitPreference.recommended;
  }
}

class GymProfile {
  const GymProfile({
    this.level = CalLevel.ub,
    this.gymType = GymType.full,
    this.isFemale = false,
    this.bodyweightKg,
    this.heightCm,
    this.age,
    this.trainingDays = 3,
    this.sessionMinutes,
    this.painJoints = const {},
    this.screenedJoints = const {},
    this.failedScreens = const {},
    this.split = GymSplitPreference.recommended,
    this.targetMuscles = const [],
    this.holdsMaxEfforts = false,
    this.hasOsteoporosis = false,
    this.conditionNotes = const [],
  });

  static const GymProfile standard = GymProfile();
  static const int olderAge = 50;
  static const double highBmi = 30;
  static const int _cmPerMeter = 100;

  final CalLevel level;
  final GymType gymType;
  final bool isFemale;
  final double? bodyweightKg;
  final double? heightCm;
  final int? age;
  final int trainingDays;
  final int? sessionMinutes;
  final Set<GymJoint> painJoints;
  final Set<GymJoint> screenedJoints;
  final Set<GymScreen> failedScreens;
  final GymSplitPreference split;
  final List<String> targetMuscles;
  final bool holdsMaxEfforts;
  final bool hasOsteoporosis;
  final List<String> conditionNotes;

  bool get isOlder => (age ?? 0) >= olderAge;

  double? get bmi {
    final weight = bodyweightKg;
    final height = heightCm;
    if (weight == null || height == null || height <= 0) return null;
    final meters = height / _cmPerMeter;
    return weight / (meters * meters);
  }

  bool get isHighBmi => (bmi ?? 0) >= highBmi;

  Set<GymScreen> get lockedScreens => {
    ...failedScreens,
    if (holdsMaxEfforts) GymScreen.s11,
  };

  GymProfile copyWith({
    CalLevel? level,
    GymType? gymType,
    int? trainingDays,
    int? sessionMinutes,
    Set<GymJoint>? painJoints,
    Set<GymScreen>? failedScreens,
    GymSplitPreference? split,
    int? age,
    bool? holdsMaxEfforts,
  }) => GymProfile(
    level: level ?? this.level,
    gymType: gymType ?? this.gymType,
    isFemale: isFemale,
    bodyweightKg: bodyweightKg,
    heightCm: heightCm,
    age: age ?? this.age,
    trainingDays: trainingDays ?? this.trainingDays,
    sessionMinutes: sessionMinutes ?? this.sessionMinutes,
    painJoints: painJoints ?? this.painJoints,
    screenedJoints: screenedJoints,
    failedScreens: failedScreens ?? this.failedScreens,
    split: split ?? this.split,
    targetMuscles: targetMuscles,
    holdsMaxEfforts: holdsMaxEfforts ?? this.holdsMaxEfforts,
    hasOsteoporosis: hasOsteoporosis,
    conditionNotes: conditionNotes,
  );
}
