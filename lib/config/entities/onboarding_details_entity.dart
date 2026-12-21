import 'package:floww/core/calisthenics/services/calisthenics_profile_builder.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/providers/onboarding_provider.dart';
import 'package:floww/core/onboarding/services/onboarding_rules.dart';
import 'package:floww/core/safety/models/health_screening.dart';

double _numberOr(Object? value, double fallback) =>
    value is num ? value.toDouble() : fallback;

String _hhmmOr(Object? value, String fallback) =>
    value is DateTime ? _hhmm(value) : fallback;

String _hhmm(DateTime time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

List<String> _stringList(dynamic value) =>
    value == null ? const [] : List<String>.from(value as List);

String? _trimmedText(dynamic value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty ? null : text;
}

String _dietText(dynamic value) =>
    value is List ? List<String>.from(value).join(', ') : value.toString();

class OnboardingProfileDetails {
  const OnboardingProfileDetails({
    required this.name,
    required this.dateOfBirth,
    required this.biologicalSex,
    required this.unitSystem,
    required this.heightCm,
    required this.weightKg,
    this.whyText,
  });

  final String? whyText;
  final String name;
  final DateTime dateOfBirth;
  final String biologicalSex;
  final String unitSystem;
  final double heightCm;
  final double weightKg;

  factory OnboardingProfileDetails.fromJson(Map<String, dynamic> json) =>
      OnboardingProfileDetails(
        name: json['name'] as String,
        dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
        biologicalSex: json['biologicalSex'] as String,
        unitSystem: json['unitSystem'] as String,
        heightCm: (json['heightCm'] as num).toDouble(),
        weightKg: (json['weightKg'] as num).toDouble(),
        whyText: json['whyText'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'whyText': ?whyText,
    'name': name,
    'dateOfBirth': dateOfBirth.toIso8601String(),
    'biologicalSex': biologicalSex,
    'unitSystem': unitSystem,
    'heightCm': heightCm,
    'weightKg': weightKg,
  };
}

class OnboardingGoalsActivityDetails {
  const OnboardingGoalsActivityDetails({
    required this.primaryGoal,
    required this.targetWeightKg,
    required this.hasWeighingScale,
    required this.activityLevel,
    required this.sleepTime,
    required this.wakeTime,
    this.goalPace,
    this.goalPaceUnit,
    this.recentTraining,
    this.sport,
    this.sportDays = const [],
  });

  final String? recentTraining;
  final String? sport;
  final List<String> sportDays;
  final String primaryGoal;
  final double targetWeightKg;
  final bool hasWeighingScale;
  final String activityLevel;
  final String sleepTime;
  final String wakeTime;
  final double? goalPace;
  final String? goalPaceUnit;

  factory OnboardingGoalsActivityDetails.fromJson(Map<String, dynamic> json) =>
      OnboardingGoalsActivityDetails(
        primaryGoal: json['primaryGoal'] as String,
        targetWeightKg: (json['targetWeightKg'] as num).toDouble(),
        hasWeighingScale: json['hasWeighingScale'] as bool? ?? false,
        activityLevel: json['activityLevel'] as String,
        sleepTime: json['sleepTime'] as String,
        wakeTime: json['wakeTime'] as String,
        goalPace: (json['goalPace'] as num?)?.toDouble(),
        goalPaceUnit: json['goalPaceUnit'] as String?,
        recentTraining: json['recentTraining'] as String?,
        sport: json['sport'] as String?,
        sportDays: _stringList(json['sportDays']),
      );

  Map<String, dynamic> toJson() => {
    'primaryGoal': primaryGoal,
    'targetWeightKg': targetWeightKg,
    'hasWeighingScale': hasWeighingScale,
    'activityLevel': activityLevel,
    'sleepTime': sleepTime,
    'wakeTime': wakeTime,
    'goalPace': ?goalPace,
    'goalPaceUnit': ?goalPaceUnit,
    'recentTraining': ?recentTraining,
    'sport': ?sport,
    'sportDays': sportDays,
  };
}

class OnboardingHealthDietDetails {
  const OnboardingHealthDietDetails({
    required this.healthConditions,
    required this.preferredDiet,
    required this.foodAllergies,
    required this.dietaryRestrictions,
    required this.motivation,
    this.healthCheck = const {},
    this.foodAllergiesOther,
    this.eatingNow,
    this.injuries = const {},
    this.injuryOther = const {},
  });

  final String? eatingNow;
  final Map<String, double> injuries;
  final Map<String, double> injuryOther;

  static const List<String> healthCheckIds = [
    ...HealthScreening.partAIds,
    HealthScreening.heartTypeId,
    HealthScreening.bloodPressureId,
  ];

  final List<String> healthConditions;
  final String preferredDiet;
  final List<String> foodAllergies;
  final List<String> dietaryRestrictions;
  final String motivation;
  final Map<String, String> healthCheck;
  final String? foodAllergiesOther;

  static Map<String, String> healthCheckOf(Map<String, dynamic> answers) => {
    for (final id in healthCheckIds)
      if (answers[id] case final String value) id: value,
  };

  factory OnboardingHealthDietDetails.fromJson(Map<String, dynamic> json) =>
      OnboardingHealthDietDetails(
        healthConditions: _stringList(json['healthConditions']),
        preferredDiet: json['preferredDiet'] as String,
        foodAllergies: _stringList(json['foodAllergies']),
        dietaryRestrictions: _stringList(json['dietaryRestrictions']),
        motivation: json['motivation'] as String? ?? '',
        healthCheck: {
          if (json['healthCheck'] case final Map<String, dynamic> check)
            for (final entry in check.entries)
              if (entry.value is String) entry.key: entry.value as String,
        },
        foodAllergiesOther: json['foodAllergiesOther'] as String?,
        eatingNow: json['eatingNow'] as String?,
        injuries: {
          if (json['injuries'] case final Map<String, dynamic> map)
            for (final entry in map.entries)
              if (entry.value is num)
                entry.key: (entry.value as num).toDouble(),
        },
        injuryOther: OnboardingData.injuryOtherAreasOf({
          OnboardingData.injuryOtherAreasId: json['injuryOther'],
        }),
      );

  Map<String, dynamic> toJson() => {
    'healthConditions': healthConditions,
    'preferredDiet': preferredDiet,
    'foodAllergies': foodAllergies,
    'dietaryRestrictions': dietaryRestrictions,
    'motivation': motivation,
    'healthCheck': healthCheck,
    'foodAllergiesOther': foodAllergiesOther,
    'eatingNow': ?eatingNow,
    'injuries': injuries,
    if (injuryOther.isNotEmpty) 'injuryOther': injuryOther,
  };
}

class OnboardingTrainingSetupDetails {
  const OnboardingTrainingSetupDetails({
    required this.wantsPersonalizedPlan,
    required this.trainingType,
    this.trainingTypes = const [],
    this.experienceLevel,
    this.secondaryType,
    this.coachLed = false,
    this.historyBand,
    this.provisionalLevel,
    this.trainingDays = const [],
    this.optionalDays = const [],
    this.sessionMinutes,
    this.extraDaysOptional,
    this.gymPushups,
    this.recentLifts = const {},
    this.liftReps,
  });

  final bool wantsPersonalizedPlan;
  final String trainingType;
  final List<String> trainingTypes;
  final String? experienceLevel;
  final String? secondaryType;
  final bool coachLed;
  final String? historyBand;
  final String? provisionalLevel;
  final List<String> trainingDays;
  final List<String> optionalDays;
  final int? sessionMinutes;
  final bool? extraDaysOptional;
  final double? gymPushups;
  final Map<String, double> recentLifts;
  final double? liftReps;

  factory OnboardingTrainingSetupDetails.fromJson(Map<String, dynamic> json) =>
      OnboardingTrainingSetupDetails(
        wantsPersonalizedPlan: json['wantsPersonalizedPlan'] as bool,
        trainingType: json['trainingType'] as String,
        trainingTypes: _stringList(json['trainingTypes']),
        experienceLevel: json['experienceLevel'] as String?,
        secondaryType: json['secondaryType'] as String?,
        coachLed: json['coachLed'] as bool? ?? false,
        historyBand: json['historyBand'] as String?,
        provisionalLevel: json['provisionalLevel'] as String?,
        trainingDays: _stringList(json['trainingDays']),
        optionalDays: _stringList(json['optionalDays']),
        sessionMinutes: (json['sessionMinutes'] as num?)?.toInt(),
        extraDaysOptional: json['extraDaysOptional'] as bool?,
        gymPushups: (json['gymPushups'] as num?)?.toDouble(),
        recentLifts: {
          if (json['recentLifts'] case final Map<String, dynamic> lifts)
            for (final entry in lifts.entries)
              if (entry.value is num)
                entry.key: (entry.value as num).toDouble(),
        },
        liftReps: (json['liftReps'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
    'wantsPersonalizedPlan': wantsPersonalizedPlan,
    'trainingType': trainingType,
    'trainingTypes': trainingTypes.isEmpty ? [trainingType] : trainingTypes,
    'experienceLevel': experienceLevel,
    'secondaryType': ?secondaryType,
    'coachLed': coachLed,
    'historyBand': ?historyBand,
    'provisionalLevel': ?provisionalLevel,
    'trainingDays': trainingDays,
    'optionalDays': optionalDays,
    'sessionMinutes': ?sessionMinutes,
    'extraDaysOptional': ?extraDaysOptional,
    'gymPushups': ?gymPushups,
    'recentLifts': recentLifts,
    'liftReps': ?liftReps,
  };
}

class OnboardingGymDetails {
  const OnboardingGymDetails({
    required this.experienceLevel,
    required this.goals,
    required this.trainingDays,
    required this.workoutDuration,
    required this.equipment,
    required this.preferredSplit,
    required this.targetMuscleGroups,
    this.planLength = OnboardingData.oneMonthPlan,
    this.placedLevel,
    this.testedLevel,
  });

  static const String testedLevelKey = 'gym_tested_level';

  final String planLength;
  final String? placedLevel;
  final String? testedLevel;
  final String experienceLevel;
  final List<String> goals;
  final List<String> trainingDays;
  final String workoutDuration;
  final String equipment;
  final String preferredSplit;
  final List<String> targetMuscleGroups;

  factory OnboardingGymDetails.fromJson(Map<String, dynamic> json) =>
      OnboardingGymDetails(
        experienceLevel: json['experienceLevel'] as String,
        goals: _stringList(json['goals']),
        trainingDays: _stringList(json['trainingDays']),
        workoutDuration: json['workoutDuration'] as String,
        equipment: json['equipment'] as String,
        preferredSplit: json['preferredSplit'] as String,
        targetMuscleGroups: _stringList(json['targetMuscleGroups']),
        planLength:
            json['planLength'] as String? ?? OnboardingData.oneMonthPlan,
        placedLevel: json['placedLevel'] as String?,
        testedLevel: json['testedLevel'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'experienceLevel': experienceLevel,
    'placedLevel': ?placedLevel,
    'testedLevel': ?testedLevel,
    'goals': goals,
    'trainingDays': trainingDays,
    'workoutDuration': workoutDuration,
    'equipment': equipment,
    'preferredSplit': preferredSplit,
    'targetMuscleGroups': targetMuscleGroups,
    'planLength': planLength,
  };
}

class OnboardingCalisthenicsDetails {
  const OnboardingCalisthenicsDetails({
    required this.experienceLevel,
    required this.bodyweightKg,
    required this.maxPushups,
    required this.maxPullups,
    required this.maxDips,
    required this.currentSkills,
    required this.skillGoals,
    required this.equipment,
    required this.trainingDays,
    required this.workoutDuration,
    required this.preferredWorkoutTime,
    required this.injuries,
    this.gateResults = const {},
    this.placedLevel = 1,
    this.programId = '',
    this.healthFlags = const [],
    this.primarySkill,
    this.secondarySkill,
    this.holds = const {},
  });

  final Map<String, String> holds;

  factory OnboardingCalisthenicsDetails.fromAnswers(
    Map<String, dynamic> answers,
  ) {
    final profile = CalisthenicsProfileBuilder.profileOf(answers);
    final results = profile.results;
    final level = CalisthenicsPlacement.levelOfProfile(profile);
    final program = CalisthenicsPlacement.programFor(level);
    final primary = profile.primarySkill;
    final secondary = profile.secondarySkill;
    return OnboardingCalisthenicsDetails(
      experienceLevel: level.experience,
      bodyweightKg: profile.bodyweightKg ?? 0,
      maxPushups: results[CalisthenicsPlacement.pushUps] ?? 0,
      maxPullups: results[CalisthenicsPlacement.pullUps] ?? 0,
      maxDips: results[CalisthenicsPlacement.dips] ?? 0,
      currentSkills: _stringList(answers['cal_skills']),
      skillGoals: [?primary, ?secondary],
      equipment: _stringList(answers['cal_equipment']),
      trainingDays: _stringList(answers['cal_days']),
      workoutDuration:
          answers[OnboardingData.sessionLengthId] as String? ??
          '${program.minutes} min',
      preferredWorkoutTime: answers['cal_workout_time'] as String? ?? '',
      injuries: answers[OnboardingData.injuriesId] is List
          ? OnboardingDetailsEntity._injuryNames(answers)
          : _stringList(answers['cal_injuries']),
      gateResults: results,
      placedLevel: level.order,
      programId: program.id,
      healthFlags: _stringList(answers['cal_health']),
      primarySkill: primary,
      secondarySkill: secondary,
      holds: {
        for (final id in OnboardingData.calHolds.keys)
          if (answers[id] case final String band) id: band,
      },
    );
  }

  final String experienceLevel;
  final double bodyweightKg;
  final double maxPushups;
  final double maxPullups;
  final double maxDips;
  final List<String> currentSkills;
  final List<String> skillGoals;
  final List<String> equipment;
  final List<String> trainingDays;
  final String workoutDuration;
  final String preferredWorkoutTime;
  final List<String> injuries;
  final Map<String, double> gateResults;
  final int placedLevel;
  final String programId;
  final List<String> healthFlags;
  final String? primarySkill;
  final String? secondarySkill;

  factory OnboardingCalisthenicsDetails.fromJson(Map<String, dynamic> json) =>
      OnboardingCalisthenicsDetails(
        experienceLevel: json['experienceLevel'] as String,
        bodyweightKg: (json['bodyweightKg'] as num).toDouble(),
        maxPushups: (json['maxPushups'] as num).toDouble(),
        maxPullups: (json['maxPullups'] as num).toDouble(),
        maxDips: (json['maxDips'] as num).toDouble(),
        gateResults: {
          if (json['gateResults'] case final Map<String, dynamic> results)
            for (final entry in results.entries)
              if (entry.value is num)
                entry.key: (entry.value as num).toDouble(),
        },
        placedLevel: (json['placedLevel'] as num? ?? 1).toInt(),
        programId: json['programId'] as String? ?? '',
        healthFlags: _stringList(json['healthFlags']),
        primarySkill: json['primarySkill'] as String?,
        secondarySkill: json['secondarySkill'] as String?,
        holds: {
          if (json['holds'] case final Map<String, dynamic> map)
            for (final entry in map.entries)
              if (entry.value is String) entry.key: entry.value as String,
        },
        currentSkills: _stringList(json['currentSkills']),
        skillGoals: _stringList(json['skillGoals']),
        equipment: _stringList(json['equipment']),
        trainingDays: _stringList(json['trainingDays']),
        workoutDuration: json['workoutDuration'] as String,
        preferredWorkoutTime: json['preferredWorkoutTime'] as String,
        injuries: _stringList(json['injuries']),
      );

  Map<String, dynamic> toJson() => {
    'experienceLevel': experienceLevel,
    'bodyweightKg': bodyweightKg,
    'maxPushups': maxPushups,
    'maxPullups': maxPullups,
    'maxDips': maxDips,
    'currentSkills': currentSkills,
    'skillGoals': skillGoals,
    'equipment': equipment,
    'trainingDays': trainingDays,
    'workoutDuration': workoutDuration,
    'preferredWorkoutTime': preferredWorkoutTime,
    'injuries': injuries,
    'gateResults': gateResults,
    'placedLevel': placedLevel,
    'programId': programId,
    'healthFlags': healthFlags,
    'primarySkill': primarySkill,
    'secondarySkill': secondarySkill,
    'holds': holds,
  };
}

class OnboardingYogaDetails {
  const OnboardingYogaDetails({
    required this.experienceLevel,
    required this.preferredStyle,
    required this.primaryGoal,
    required this.wantsMeditation,
    required this.flexibilityLevel,
    required this.practiceDuration,
    required this.practiceDays,
    required this.preferredPracticeTime,
    required this.equipment,
    required this.injuries,
  });

  final String experienceLevel;
  final String preferredStyle;
  final String primaryGoal;
  final bool wantsMeditation;
  final String flexibilityLevel;
  final String practiceDuration;
  final List<String> practiceDays;
  final String preferredPracticeTime;
  final List<String> equipment;
  final List<String> injuries;

  factory OnboardingYogaDetails.fromJson(Map<String, dynamic> json) =>
      OnboardingYogaDetails(
        experienceLevel: json['experienceLevel'] as String,
        preferredStyle: json['preferredStyle'] as String,
        primaryGoal: json['primaryGoal'] as String,
        wantsMeditation: json['wantsMeditation'] as bool,
        flexibilityLevel: json['flexibilityLevel'] as String,
        practiceDuration: json['practiceDuration'] as String,
        practiceDays: _stringList(json['practiceDays']),
        preferredPracticeTime: json['preferredPracticeTime'] as String,
        equipment: _stringList(json['equipment']),
        injuries: _stringList(json['injuries']),
      );

  Map<String, dynamic> toJson() => {
    'experienceLevel': experienceLevel,
    'preferredStyle': preferredStyle,
    'primaryGoal': primaryGoal,
    'wantsMeditation': wantsMeditation,
    'flexibilityLevel': flexibilityLevel,
    'practiceDuration': practiceDuration,
    'practiceDays': practiceDays,
    'preferredPracticeTime': preferredPracticeTime,
    'equipment': equipment,
    'injuries': injuries,
  };
}

class OnboardingTargetsPermissionsDetails {
  const OnboardingTargetsPermissionsDetails({
    required this.stepsTarget,
    required this.sleepTargetHours,
    required this.waterTargetLiters,
    required this.wearablesConnected,
    required this.referralSource,
    this.wearableDevice,
    this.proposed = const {},
    this.healthAccess,
  });

  final Map<String, num> proposed;
  final String? healthAccess;
  final double stepsTarget;
  final double sleepTargetHours;
  final double waterTargetLiters;
  final bool wearablesConnected;
  final String referralSource;
  final String? wearableDevice;

  factory OnboardingTargetsPermissionsDetails.fromJson(
    Map<String, dynamic> json,
  ) => OnboardingTargetsPermissionsDetails(
    stepsTarget: (json['stepsTarget'] as num).toDouble(),
    sleepTargetHours: (json['sleepTargetHours'] as num).toDouble(),
    waterTargetLiters: (json['waterTargetLiters'] as num).toDouble(),
    wearablesConnected: json['wearablesConnected'] as bool,
    referralSource: json['referralSource'] as String? ?? '',
    wearableDevice: json['wearableDevice'] as String?,
    proposed: {
      if (json['proposed'] case final Map<String, dynamic> map)
        for (final entry in map.entries)
          if (entry.value is num) entry.key: entry.value as num,
    },
    healthAccess: json['healthAccess'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'stepsTarget': stepsTarget,
    'sleepTargetHours': sleepTargetHours,
    'waterTargetLiters': waterTargetLiters,
    'wearablesConnected': wearablesConnected,
    'referralSource': referralSource,
    if (wearableDevice != null) 'wearableDevice': wearableDevice,
    'proposed': proposed,
    'healthAccess': ?healthAccess,
  };
}

class OnboardingFloStateDetails {
  const OnboardingFloStateDetails({
    required this.morningEnergy,
    required this.recoverySpeed,
    required this.stressLevel,
    required this.sleepQuality,
    required this.missWorkoutReasons,
    required this.badDayBehaviour,
    required this.communicationStyle,
    required this.pushIntensity,
  });

  final String morningEnergy;
  final String recoverySpeed;
  final String stressLevel;
  final String sleepQuality;
  final List<String> missWorkoutReasons;
  final String badDayBehaviour;
  final String communicationStyle;
  final String pushIntensity;

  factory OnboardingFloStateDetails.fromJson(Map<String, dynamic> json) =>
      OnboardingFloStateDetails(
        morningEnergy: json['morningEnergy'] as String,
        recoverySpeed: json['recoverySpeed'] as String? ?? '',
        stressLevel: json['stressLevel'] as String,
        sleepQuality: json['sleepQuality'] as String? ?? '',
        missWorkoutReasons: _stringList(json['missWorkoutReasons']),
        badDayBehaviour: json['badDayBehaviour'] as String? ?? '',
        communicationStyle: json['communicationStyle'] as String,
        pushIntensity: json['pushIntensity'] as String,
      );

  Map<String, dynamic> toJson() => {
    'morningEnergy': morningEnergy,
    'recoverySpeed': recoverySpeed,
    'stressLevel': stressLevel,
    'sleepQuality': sleepQuality,
    'missWorkoutReasons': missWorkoutReasons,
    'badDayBehaviour': badDayBehaviour,
    'communicationStyle': communicationStyle,
    'pushIntensity': pushIntensity,
  };
}

class OnboardingDetailsEntity {
  const OnboardingDetailsEntity({
    required this.uid,
    this.profile,
    this.goalsActivity,
    this.healthDiet,
    this.trainingSetup,
    this.gymDetails,
    this.calisthenicsDetails,
    this.yogaDetails,
    this.targetsPermissions,
    this.floState,
    this.answerMeta = const {},
    this.pushbacks = const [],
    this.consent = const {},
    this.targetEdits = const {},
    required this.startedAt,
    this.completedAt,
    required this.updatedAt,
  });

  final String uid;
  final OnboardingProfileDetails? profile;
  final OnboardingGoalsActivityDetails? goalsActivity;
  final OnboardingHealthDietDetails? healthDiet;
  final OnboardingTrainingSetupDetails? trainingSetup;
  final OnboardingGymDetails? gymDetails;
  final OnboardingCalisthenicsDetails? calisthenicsDetails;
  final OnboardingYogaDetails? yogaDetails;
  final OnboardingTargetsPermissionsDetails? targetsPermissions;
  final OnboardingFloStateDetails? floState;
  final Map<String, dynamic> answerMeta;
  final List<Map<String, dynamic>> pushbacks;
  final Map<String, dynamic> consent;
  final Map<String, dynamic> targetEdits;
  final DateTime startedAt;
  final DateTime? completedAt;
  final DateTime updatedAt;

  factory OnboardingDetailsEntity.fromAnswers({
    required String uid,
    required Map<String, dynamic> answers,
    required DateTime startedAt,
    DateTime? completedAt,
    required DateTime updatedAt,
  }) {
    OnboardingProfileDetails? profile;
    if (answers['name'] != null && answers['dob'] is DateTime) {
      profile = OnboardingProfileDetails(
        name: answers['name'] as String,
        dateOfBirth: answers['dob'] as DateTime,
        biologicalSex: answers['biological_sex'] as String? ?? '',
        unitSystem: answers['unit_system'] as String? ?? 'Metric',
        heightCm: _numberOr(answers['height'], 0),
        weightKg: _numberOr(answers['weight'], 0),
        whyText: _trimmedText(answers[OnboardingData.whyId]),
      );
    }

    OnboardingGoalsActivityDetails? goalsActivity;
    if (answers['primary_goal'] != null) {
      goalsActivity = OnboardingGoalsActivityDetails(
        primaryGoal: answers['primary_goal'] as String,
        targetWeightKg: _numberOr(
          answers[OnboardingData.targetWeightId] ?? answers['weight'],
          0,
        ),
        hasWeighingScale: answers['weighing_scale'] == 'Yes',
        activityLevel: answers['activity_level'] as String? ?? '',
        sleepTime: _hhmmOr(answers['sleep_time'], '23:00'),
        wakeTime: _hhmmOr(answers['wake_time'], '07:00'),
        goalPace: (answers['goal_pace'] as num?)?.toDouble(),
        goalPaceUnit: answers['goal_pace_unit'] as String?,
        recentTraining: answers[OnboardingData.recentTrainingId] as String?,
        sport: OnboardingData.sportOf(answers),
        sportDays: _stringList(answers[OnboardingData.sportDaysId]),
      );
    }

    OnboardingHealthDietDetails? healthDiet;
    if (answers['preferred_diet'] != null ||
        answers[OnboardingData.eatingNowId] != null) {
      healthDiet = OnboardingHealthDietDetails(
        healthConditions: OnboardingData.withOtherEntries(
          answers,
          HealthScreening.conditionsId,
        ),
        preferredDiet: answers['preferred_diet'] == null
            ? ''
            : _dietText(answers['preferred_diet']),
        foodAllergies: _stringList(answers['food_allergies']),
        dietaryRestrictions: OnboardingData.withOtherEntries(
          answers,
          OnboardingData.dietaryRestrictionsId,
        ),
        motivation: answers['motivation'] as String? ?? '',
        healthCheck: OnboardingHealthDietDetails.healthCheckOf(answers),
        foodAllergiesOther: OnboardingData.otherEntriesText(
          answers,
          OnboardingData.foodAllergiesId,
        ),
        eatingNow: answers[OnboardingData.eatingNowId] as String?,
        injuries: _injuriesOf(answers),
        injuryOther: OnboardingData.injuryOtherAreasOf(answers),
      );
    }

    final primary = OnboardingData.primaryTypeOf(answers);
    final coachLed = primary == OnboardingData.coachLedType;
    final trainingTypes = OnboardingData.trainingTypesOf(answers);
    final level = OnboardingRules.provisionalLevel(answers);
    final cap = OnboardingRules.liftingCap(answers);
    final chosenDays = _orderedDays(answers[OnboardingData.trainingDaysId]);
    final optionalExtra =
        cap != null &&
        chosenDays.length > cap &&
        answers[OnboardingProvider.extraDaysOptionalId] == true;
    final liftingDays = optionalExtra
        ? chosenDays.take(cap).toList()
        : chosenDays;
    final optionalDays = optionalExtra
        ? chosenDays.skip(cap).toList()
        : const <String>[];
    final sessionMinutes = OnboardingData.sessionMinutesOf(
      answers[OnboardingData.sessionLengthId],
    );
    final sessionLabel =
        answers[OnboardingData.sessionLengthId] as String? ??
        answers['gym_duration'] as String? ??
        '60 min';

    OnboardingTrainingSetupDetails? trainingSetup;
    if (primary != null) {
      trainingSetup = OnboardingTrainingSetupDetails(
        wantsPersonalizedPlan: !coachLed,
        trainingType: primary,
        trainingTypes: coachLed ? const [] : trainingTypes,
        experienceLevel: switch (primary) {
          OnboardingData.yogaType => answers['yoga_experience'] as String?,
          _ => level?.experience ?? answers['gym_experience'] as String?,
        },
        secondaryType: switch (answers[OnboardingData.secondaryTypeId]) {
          final String value when value != OnboardingData.noSecondary => value,
          _ => null,
        },
        coachLed: coachLed,
        historyBand: answers[OnboardingData.trainingHistoryId] as String?,
        provisionalLevel: level?.code,
        trainingDays: liftingDays,
        optionalDays: optionalDays,
        sessionMinutes: sessionMinutes,
        extraDaysOptional: cap != null && chosenDays.length > cap
            ? optionalExtra
            : null,
        gymPushups: switch (answers[OnboardingData.gymPushupsId]) {
          final num value => value.toDouble(),
          _ => null,
        },
        recentLifts: {
          for (final id in OnboardingData.liftIds.keys)
            if (answers[id] case final num value when value > 0)
              id: value.toDouble(),
        },
        liftReps: (answers[OnboardingData.liftRepsId] as num?)?.toDouble(),
      );
    }

    OnboardingGymDetails? gymDetails;
    OnboardingCalisthenicsDetails? calisthenicsDetails;
    OnboardingYogaDetails? yogaDetails;
    if (trainingTypes.contains(OnboardingData.gymType)) {
      final tested = answers[OnboardingGymDetails.testedLevelKey] as String?;
      gymDetails = OnboardingGymDetails(
        experienceLevel:
            (primary == OnboardingData.gymType ? level?.experience : null) ??
            answers['gym_experience'] as String? ??
            'Beginner',
        goals: _gymGoalsOf(answers),
        trainingDays: liftingDays,
        workoutDuration: sessionLabel,
        equipment: answers['gym_equipment'] as String? ?? 'Full Gym',
        preferredSplit: answers['gym_split'] as String? ?? 'Recommended',
        targetMuscleGroups: _stringList(answers['gym_muscle_groups']),
        planLength:
            answers[OnboardingData.gymPlanLengthId] as String? ??
            OnboardingData.oneMonthPlan,
        placedLevel: primary == OnboardingData.gymType
            ? tested ?? level?.code
            : null,
        testedLevel: tested,
      );
    }
    if (trainingTypes.contains(OnboardingData.calisthenicsType)) {
      calisthenicsDetails = OnboardingCalisthenicsDetails.fromAnswers({
        ...answers,
        'cal_days': liftingDays,
      });
    }
    if (trainingTypes.contains(OnboardingData.yogaType)) {
      yogaDetails = OnboardingYogaDetails(
        experienceLevel: answers['yoga_experience'] as String? ?? 'Beginner',
        preferredStyle: answers['yoga_style'] as String? ?? 'Hatha',
        primaryGoal: answers['yoga_goal'] as String? ?? 'Mobility',
        wantsMeditation: answers['yoga_meditation'] == 'Yes',
        flexibilityLevel: answers['yoga_flexibility'] as String? ?? 'Moderate',
        practiceDuration: primary == OnboardingData.yogaType
            ? sessionLabel
            : '30 min',
        practiceDays: primary == OnboardingData.yogaType
            ? liftingDays
            : _stringList(answers['yoga_days']),
        preferredPracticeTime: answers['yoga_workout_time'] as String? ?? '',
        equipment: _stringList(answers['yoga_equipment']),
        injuries: _injuryNames(answers),
      );
    }

    OnboardingTargetsPermissionsDetails? targetsPermissions;
    if (answers['weight'] != null) {
      final steps = OnboardingTargetRules.stepsOf(
        answers,
        average: answers[OnboardingProvider.healthStepsAverageId] as num?,
      );
      final water = OnboardingTargetRules.waterLitersOf(answers['weight']);
      const sleep = OnboardingTargetRules.defaultSleepHours;
      targetsPermissions = OnboardingTargetsPermissionsDetails(
        stepsTarget: _numberOr(answers['steps_target'], steps.toDouble()),
        sleepTargetHours: _numberOr(answers['sleep_target'], sleep),
        waterTargetLiters: _numberOr(answers['water_target'], water),
        wearablesConnected:
            answers[OnboardingData.healthAccessId] ==
                OnboardingData.allowHealth ||
            answers['apple_health'] == true,
        referralSource: answers['referral'] as String? ?? '',
        wearableDevice: answers['wearable_device'] as String?,
        proposed: {
          'stepsTarget': steps,
          'sleepTargetHours': sleep,
          'waterTargetLiters': water,
        },
        healthAccess: answers[OnboardingData.healthAccessId] as String?,
      );
    }

    OnboardingFloStateDetails? floState;
    if (answers['morning_energy'] != null) {
      floState = OnboardingFloStateDetails(
        morningEnergy: answers['morning_energy'] as String,
        recoverySpeed: answers['recovery_speed'] as String? ?? '',
        stressLevel: answers['stress_level'] as String? ?? '',
        sleepQuality: answers[OnboardingData.sleepQualityId] as String? ?? '',
        missWorkoutReasons: _stringList(answers['miss_workouts']),
        badDayBehaviour: answers['training_behaviour'] as String? ?? '',
        communicationStyle:
            answers[OnboardingData.voiceStyleId] as String? ?? 'Supportive',
        pushIntensity:
            answers[OnboardingData.pushPreferenceId] as String? ?? 'Balanced',
      );
    }

    return OnboardingDetailsEntity(
      uid: uid,
      profile: profile,
      goalsActivity: goalsActivity,
      healthDiet: healthDiet,
      trainingSetup: trainingSetup,
      gymDetails: gymDetails,
      calisthenicsDetails: calisthenicsDetails,
      yogaDetails: yogaDetails,
      targetsPermissions: targetsPermissions,
      floState: floState,
      answerMeta: _mapOf(answers[OnboardingProvider.answerMetaKey]),
      pushbacks: [
        for (final item
            in answers[OnboardingProvider.pushbackLogKey] as List? ?? const [])
          if (item is Map) Map<String, dynamic>.from(item),
      ],
      consent: _mapOf(answers[OnboardingProvider.consentKey]),
      targetEdits: _mapOf(answers[targetEditsKey]),
      startedAt: startedAt,
      completedAt: completedAt,
      updatedAt: updatedAt,
    );
  }

  static const String targetEditsKey = 'target_edits';

  static Map<String, dynamic> _mapOf(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};

  static List<String> _orderedDays(Object? value) {
    final picked = _stringList(value);
    return [
      for (final day in OnboardingData.weekdays)
        if (picked.contains(day)) day,
    ];
  }

  static Map<String, double> _injuriesOf(Map<String, dynamic> answers) => {
    for (final joint in OnboardingData.injuredJointsOf(answers))
      joint: _numberOr(answers[OnboardingData.painIdOf(joint)], 0),
  };

  static List<String> _injuryNames(Map<String, dynamic> answers) {
    final joints = OnboardingData.injuredJointsOf(answers);
    return joints.isEmpty ? const ['None'] : joints;
  }

  static List<String> _gymGoalsOf(Map<String, dynamic> answers) {
    final stored = _stringList(answers['gym_goals']);
    if (stored.isNotEmpty) return stored;
    return switch (answers['primary_goal']) {
      OnboardingData.loseFat => const ['Fat Loss'],
      OnboardingData.gainMuscle => const ['Muscle Growth'],
      'Recomposition' => const ['Muscle Growth', 'Fat Loss'],
      _ => const ['Strength'],
    };
  }

  factory OnboardingDetailsEntity.fromJson(Map<String, dynamic> json) =>
      OnboardingDetailsEntity(
        uid: json['uid'] as String,
        profile: json['profile'] == null
            ? null
            : OnboardingProfileDetails.fromJson(
                json['profile'] as Map<String, dynamic>,
              ),
        goalsActivity: json['goalsActivity'] == null
            ? null
            : OnboardingGoalsActivityDetails.fromJson(
                json['goalsActivity'] as Map<String, dynamic>,
              ),
        healthDiet: json['healthDiet'] == null
            ? null
            : OnboardingHealthDietDetails.fromJson(
                json['healthDiet'] as Map<String, dynamic>,
              ),
        trainingSetup: json['trainingSetup'] == null
            ? null
            : OnboardingTrainingSetupDetails.fromJson(
                json['trainingSetup'] as Map<String, dynamic>,
              ),
        gymDetails: json['gymDetails'] == null
            ? null
            : OnboardingGymDetails.fromJson(
                json['gymDetails'] as Map<String, dynamic>,
              ),
        calisthenicsDetails: json['calisthenicsDetails'] == null
            ? null
            : OnboardingCalisthenicsDetails.fromJson(
                json['calisthenicsDetails'] as Map<String, dynamic>,
              ),
        yogaDetails: json['yogaDetails'] == null
            ? null
            : OnboardingYogaDetails.fromJson(
                json['yogaDetails'] as Map<String, dynamic>,
              ),
        targetsPermissions: json['targetsPermissions'] == null
            ? null
            : OnboardingTargetsPermissionsDetails.fromJson(
                json['targetsPermissions'] as Map<String, dynamic>,
              ),
        floState: json['floState'] == null
            ? null
            : OnboardingFloStateDetails.fromJson(
                json['floState'] as Map<String, dynamic>,
              ),
        answerMeta: _mapOf(json['answerMeta']),
        pushbacks: [
          for (final item in json['pushbacks'] as List? ?? const [])
            if (item is Map) Map<String, dynamic>.from(item),
        ],
        consent: _mapOf(json['consent']),
        targetEdits: _mapOf(json['targetEdits']),
        startedAt: DateTime.parse(json['startedAt'] as String),
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.parse(json['completedAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'profile': profile?.toJson(),
    'goalsActivity': goalsActivity?.toJson(),
    'healthDiet': healthDiet?.toJson(),
    'trainingSetup': trainingSetup?.toJson(),
    'gymDetails': gymDetails?.toJson(),
    'calisthenicsDetails': calisthenicsDetails?.toJson(),
    'yogaDetails': yogaDetails?.toJson(),
    'targetsPermissions': targetsPermissions?.toJson(),
    'floState': floState?.toJson(),
    'answerMeta': answerMeta,
    'pushbacks': pushbacks,
    'consent': consent,
    'targetEdits': targetEdits,
    'startedAt': startedAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}
