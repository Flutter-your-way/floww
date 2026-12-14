import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/config/entities/onboarding_details_entity.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/services/onboarding_rules.dart';
import 'package:floww/core/safety/models/health_screening.dart';
import 'package:floww/core/safety/services/age_policy.dart';

class GymProfileBuilder {
  GymProfileBuilder._();

  static const String placedLevelKey = 'gym_placed_level';
  static const String equipmentKey = 'gym_equipment';
  static const String splitKey = 'gym_split';
  static const String musclesKey = 'gym_muscle_groups';
  static const String extraDaysKey = 'extra_days_optional';
  static const String legacyExperienceKey = 'gym_experience';
  static const int painFlagLevel = 3;
  static const int defaultDays = 3;

  static const Map<String, CalLevel> _legacyLevels = {
    'Beginner': CalLevel.bg,
    'Intermediate': CalLevel.bi,
    'Advanced': CalLevel.ia,
  };

  static CalLevel levelOf(Map<String, dynamic> answers) {
    final placed =
        CalLevel.fromCode(
          answers[OnboardingGymDetails.testedLevelKey] as String?,
        ) ??
        CalLevel.fromCode(answers[placedLevelKey] as String?);
    if (placed != null) return placed;
    if (answers[OnboardingData.trainingHistoryId] != null) {
      return OnboardingRules.gymProvisionalLevel(answers);
    }
    return _legacyLevels[answers[legacyExperienceKey]] ?? CalLevel.ub;
  }

  static int trainingDaysOf(Map<String, dynamic> answers, CalLevel level) {
    final days = answers[OnboardingData.trainingDaysId] ?? answers['gym_days'];
    final count = days is List ? days.length : defaultDays;
    final cap = OnboardingRules.gymLiftingCaps[level];
    if (cap != null && count > cap && answers[extraDaysKey] == true) {
      return cap;
    }
    return count;
  }

  static Set<GymJoint> painJointsOf(Map<String, dynamic> answers) => {
    for (final joint in OnboardingData.injuredJointsOf(answers))
      if (_flags(answers, joint)) ?GymJoint.of(joint),
  };

  static Set<GymJoint> screenedJointsOf(Map<String, dynamic> answers) => {
    for (final joint in OnboardingData.injuredJointsOf(answers))
      if (!_flags(answers, joint)) ?GymJoint.of(joint),
  };

  static bool _flags(Map<String, dynamic> answers, String joint) {
    final level = answers[OnboardingData.painIdOf(joint)];
    return level is! num || level >= painFlagLevel;
  }

  static GymProfile profileOf(Map<String, dynamic> answers) {
    final level = levelOf(answers);
    final screening = HealthScreening.fromAnswers(answers);
    final weight = answers['weight'];
    final height = answers['height'];
    final muscles = answers[musclesKey];
    return GymProfile(
      level: level,
      gymType: GymType.of(answers[equipmentKey]),
      isFemale: answers['biological_sex'] == 'Female',
      bodyweightKg: weight is num ? weight.toDouble() : null,
      heightCm: height is num ? height.toDouble() : null,
      age: AgePolicy.ageOf(answers['dob']),
      trainingDays: trainingDaysOf(answers, level),
      sessionMinutes: OnboardingData.sessionMinutesOf(
        answers[OnboardingData.sessionLengthId] ?? answers['gym_duration'],
      ),
      painJoints: painJointsOf(answers),
      screenedJoints: screenedJointsOf(answers),
      split: GymSplitPreference.of(answers[splitKey]),
      targetMuscles: [
        if (muscles is List)
          for (final item in muscles)
            if (item is String) item,
      ],
      holdsMaxEfforts: screening.holdsMaxEfforts,
      hasOsteoporosis: screening.hasOsteoporosis,
      conditionNotes: screening.sessionNotes,
    );
  }
}
