import 'package:floww/core/calisthenics/models/cal_skill.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/services/calisthenics_profile_builder.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/calisthenics/services/calisthenics_skill_slots.dart';
import 'package:floww/core/safety/models/health_screening.dart';
import 'package:flutter/foundation.dart';

import '../models/onboarding_models.dart';
import 'wearable_guides.dart';
import 'package:floww/config/constants/app_features.dart';
import 'package:floww/config/constants/app_icons.dart';

class OnboardingData {
  static const List<String> chapterTitles = [
    'Meet WAVE',
    'Your body',
    'Your days',
    'Your training',
    'Fuel & health',
    'How you tick',
  ];

  static const int meetChapter = 0;
  static const int bodyChapter = 1;
  static const int daysChapter = 2;
  static const int trainingChapter = 3;
  static const int fuelChapter = 4;
  static const int tickChapter = 5;

  static const Set<String> trainingPhaseIds = {
    trainingPhaseId,
    'gym_phase',
    'calisthenics_phase',
    'yoga_phase',
    schedulePhaseId,
  };

  static List<OnboardingPhase> activePhasesFor(Map<String, dynamic> answers) {
    final primary = primaryTypeOf(answers);
    return [
      ...corePhasesFor(answers),
      if (primary == gymType) gymPhaseFor(answers),
      if (primary == calisthenicsType) calisthenicsPhaseFor(answers),
      if (primary == yogaType) yogaPhase,
      schedulePhaseFor(answers),
      healthPhaseFor(answers),
      ...finalPhasesFor(answers),
    ];
  }

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static const String trainingTypeId = 'training_type';
  static const String secondaryTypeId = 'secondary_type';
  static const String gymPlanLengthId = 'gym_plan_length';
  static const String gymType = 'Gym';
  static const String calisthenicsType = 'Calisthenics';
  static const String yogaType = 'Yoga';
  static const String coachLedType = 'My own program';
  static const String noSecondary = 'None';
  static const String oneMonthPlan = '1 month';
  static const String threeMonthPlan = '3 months';
  static const List<String> trainingTypes = [
    gymType,
    calisthenicsType,
    yogaType,
  ];

  static String? primaryTypeOf(Map<String, dynamic> answers) {
    final value = answers[trainingTypeId];
    final first = switch (value) {
      List(isNotEmpty: true) => value.first.toString(),
      String() => value,
      _ => null,
    };
    if (first == null) return null;
    if (first == coachLedType) return coachLedType;
    for (final type in trainingTypes) {
      if (type.toLowerCase() == first.trim().toLowerCase()) return type;
    }
    return null;
  }

  static bool isCoachLed(Map<String, dynamic> answers) =>
      primaryTypeOf(answers) == coachLedType;

  static bool hasLibrary(Map<String, dynamic> answers) {
    final primary = primaryTypeOf(answers);
    return primary == gymType || primary == calisthenicsType;
  }

  static List<String> trainingTypesOf(Map<String, dynamic> answers) {
    final value = answers[trainingTypeId];
    final chosen = <String>[
      ...switch (value) {
        List() => [for (final item in value) item.toString()],
        String() => [value],
        _ => const <String>[],
      },
      if (answers[secondaryTypeId] case final String secondary) secondary,
    ];
    final types = <String>[];
    for (final item in chosen) {
      for (final type in trainingTypes) {
        if (type.toLowerCase() == item.trim().toLowerCase() &&
            !types.contains(type)) {
          types.add(type);
        }
      }
    }
    return types;
  }

  static List<OnboardingPhase> get corePhases => corePhasesFor(const {});

  static List<OnboardingPhase> corePhasesFor(Map<String, dynamic> answers) => [
    _meetPhase,
    bodyPhaseFor(answers),
    daysPhaseFor(answers),
    trainingPhaseFor(answers),
  ];

  static const String healthPhaseId = 'phase_3';
  static const String healthCheckGroupId = 'health_check_a';
  static const String healthCheckGroupTwoId = 'health_check_b';
  static const String foodAllergiesId = 'food_allergies';
  static const String allergyOtherId = 'food_allergies_other';
  static const String eatingNowId = 'eating_now';
  static const String skipMealsOption = 'I often skip meals or eat very little';
  static const String otherOption = 'Other';

  static const String dietaryRestrictionsId = 'dietary_restrictions';
  static const String dietaryOtherId = 'dietary_restrictions_other';
  static const String sportOtherId = 'sport_other';
  static const String conditionsOtherId = 'health_conditions_other';

  static const List<String> foodAllergyOptions = [
    'None',
    'Nuts',
    'Dairy',
    'Gluten',
    'Eggs',
    'Seafood',
    'Soy',
    otherOption,
  ];

  static const List<String> dietaryRestrictionOptions = [
    'None',
    'Halal',
    'Kosher',
    'Jain',
    'Lactose Free',
    'Gluten Free',
    otherOption,
  ];

  static const Map<String, String> otherEntryIds = {
    foodAllergiesId: allergyOtherId,
    dietaryRestrictionsId: dietaryOtherId,
    sportId: sportOtherId,
    HealthScreening.conditionsId: conditionsOtherId,
  };

  static const Map<String, String> otherEntryHints = {
    injuriesId: 'Add an area, like Hip',
    foodAllergiesId: 'Add a food, like Kiwi',
    dietaryRestrictionsId: 'Add something you avoid',
    sportId: 'Add your sport',
    HealthScreening.conditionsId: 'Add a condition',
  };

  static const Map<String, List<String>> _storedOptions = {
    dietaryRestrictionsId: dietaryRestrictionOptions,
    HealthScreening.conditionsId: HealthScreening.conditionOptions,
    sportId: [noSport, ...sports],
  };

  static bool takesOtherEntries(String questionId) =>
      otherEntryHints.containsKey(questionId);

  static bool picksOther(Map<String, dynamic> answers, String questionId) {
    final value = answers[questionId];
    return value == otherOption ||
        (value is List && value.contains(otherOption));
  }

  static List<String> entryListOf(Object? value) => [
    for (final item in switch (value) {
      List() => value,
      String() => value.split(','),
      _ => const [],
    })
      if ('$item'.trim().isNotEmpty) '$item'.trim(),
  ];

  static List<String> otherEntriesOf(
    Map<String, dynamic> answers,
    String questionId,
  ) {
    if (questionId == injuriesId) {
      return injuryOtherAreasOf(answers).keys.toList();
    }
    final id = otherEntryIds[questionId];
    return id == null ? const [] : entryListOf(answers[id]);
  }

  static List<String> withOtherEntries(
    Map<String, dynamic> answers,
    String questionId,
  ) {
    final value = answers[questionId];
    final picked = [
      if (value is List)
        for (final item in value) '$item',
    ];
    if (!picksOther(answers, questionId)) return picked;
    return [
      ...picked,
      for (final entry in otherEntriesOf(answers, questionId))
        if (!picked.contains(entry)) entry,
    ];
  }

  static String? otherEntriesText(
    Map<String, dynamic> answers,
    String questionId,
  ) {
    if (!picksOther(answers, questionId)) return null;
    final entries = otherEntriesOf(answers, questionId);
    return entries.isEmpty ? null : entries.join(', ');
  }

  static String? sportOf(Map<String, dynamic> answers) {
    final sport = answers[sportId];
    if (sport is! String) return null;
    return otherEntriesText(answers, sportId) ?? sport;
  }

  static void restoreOtherEntries(Map<String, dynamic> answers) {
    final allergies = entryListOf(answers[allergyOtherId]);
    if (allergies.isEmpty) {
      answers.remove(allergyOtherId);
    } else {
      answers[allergyOtherId] = allergies;
    }
    for (final entry in _storedOptions.entries) {
      final value = answers[entry.key];
      final stored = switch (value) {
        List() => [for (final item in value) '$item'],
        String() => [value],
        _ => const <String>[],
      };
      final custom = [
        for (final item in stored)
          if (!entry.value.contains(item)) ...entryListOf(item),
      ];
      if (custom.isEmpty) continue;
      final known = [
        for (final item in stored)
          if (entry.value.contains(item)) item,
      ];
      answers[entry.key] = value is String
          ? otherOption
          : [...known, if (!known.contains(otherOption)) otherOption];
      answers[otherEntryIds[entry.key]!] = custom;
    }
  }

  static OnboardingPhase healthPhaseFor(Map<String, dynamic> answers) {
    return OnboardingPhase(
      id: healthPhaseId,
      title: _healthPhaseTitle,
      chapter: fuelChapter,
      questions: [
        if (AppFeatures.dietPlan) ..._dietQuestions,
        eatingNowQuestion,
        healthCheckOne,
        healthCheckTwo,
        if (HealthScreening.asksHeartType(answers)) heartTypeQuestion,
        if (HealthScreening.asksBloodPressure(answers)) bloodPressureQuestion,
        if (HealthScreening.asksConditions(answers)) conditionsQuestion,
        if (primaryTypeOf(answers) == calisthenicsType) _calHealth,
      ],
    );
  }

  static const OnboardingQuestion eatingNowQuestion = OnboardingQuestion(
    id: eatingNowId,
    title: 'How is your eating right now?',
    subtitle: 'Honest is best. This sets where Fuel starts.',
    inputType: InputType.singleSelect,
    options: [
      QuestionOption(title: 'On track', description: 'Regular, balanced meals'),
      QuestionOption(
        title: 'Mostly okay',
        description: 'A few gaps here and there',
      ),
      QuestionOption(
        title: 'All over the place',
        description: 'No real pattern yet',
      ),
      QuestionOption(
        title: skipMealsOption,
        description: 'WAVE keeps you at maintenance for 2 weeks first',
      ),
    ],
  );

  static const String _healthPhaseTitle = 'Health & Diet';

  static const String consentLine =
      'I use your health answers, and any sleep and wearable data you '
      'connect, only to keep your plan safe. Details are in the Privacy '
      'Policy in Settings.';

  static const OnboardingQuestion healthCheckOne = OnboardingQuestion(
    id: healthCheckGroupId,
    title: 'Quick health check',
    subtitle: consentLine,
    inputType: InputType.multiQuestion,
    subQuestions: [
      OnboardingQuestion(
        id: HealthScreening.heartId,
        title:
            'Has a doctor ever said you have a heart condition or high '
            'blood pressure?',
        inputType: InputType.yesNo,
      ),
      OnboardingQuestion(
        id: HealthScreening.chestPainId,
        title: 'Do you get chest pain at rest, in daily life or when active?',
        inputType: InputType.yesNo,
      ),
      OnboardingQuestion(
        id: HealthScreening.dizzyId,
        title:
            'Have you had dizziness, lost your balance or fainted in the '
            'last 12 months?',
        inputType: InputType.yesNo,
      ),
      OnboardingQuestion(
        id: HealthScreening.chronicId,
        title:
            'Do you have another long-term condition, or take medicine '
            'for one?',
        inputType: InputType.yesNo,
      ),
    ],
  );

  static const OnboardingQuestion healthCheckTwo = OnboardingQuestion(
    id: healthCheckGroupTwoId,
    title: 'Four more',
    subtitle: 'Then WAVE knows how hard it can safely push you.',
    inputType: InputType.multiQuestion,
    subQuestions: [
      OnboardingQuestion(
        id: HealthScreening.jointId,
        title:
            'Do you have a bone, joint or muscle problem that activity '
            'makes worse?',
        inputType: InputType.yesNo,
      ),
      OnboardingQuestion(
        id: HealthScreening.supervisedId,
        title:
            'Has a doctor said you should only exercise under '
            'supervision?',
        inputType: InputType.yesNo,
      ),
      OnboardingQuestion(
        id: HealthScreening.surgeryId,
        title: 'Have you had surgery in the last 6 months?',
        inputType: InputType.yesNo,
      ),
      OnboardingQuestion(
        id: HealthScreening.pregnantId,
        title: 'Are you pregnant, or did you give birth in the last 6 months?',
        inputType: InputType.yesNo,
      ),
    ],
  );

  static final OnboardingQuestion heartTypeQuestion = OnboardingQuestion(
    id: HealthScreening.heartTypeId,
    title: 'Which one was it?',
    subtitle: 'This decides whether you need a doctor\'s go-ahead first.',
    inputType: InputType.singleSelect,
    options: [
      for (final option in HealthScreening.heartTypeOptions)
        QuestionOption(title: option),
    ],
  );

  static const OnboardingQuestion bloodPressureQuestion = OnboardingQuestion(
    id: HealthScreening.bloodPressureId,
    title: 'Is your blood pressure controlled?',
    subtitle: 'Controlled means readings usually under 160/90.',
    inputType: InputType.singleSelect,
    options: [
      QuestionOption(
        title: HealthScreening.controlledOption,
        description: 'Readings are usually under 160/90',
      ),
      QuestionOption(
        title: HealthScreening.uncontrolledOption,
        description: 'Readings are often higher',
      ),
      QuestionOption(
        title: HealthScreening.unsureOption,
        description: "I haven't checked recently",
      ),
    ],
  );

  static final OnboardingQuestion conditionsQuestion = OnboardingQuestion(
    id: HealthScreening.conditionsId,
    title: 'Which conditions?',
    subtitle: 'Optional. Pick any that apply so WAVE can adjust your plan.',
    inputType: InputType.multiSelect,
    minSelections: 0,
    options: [
      for (final option in HealthScreening.conditionOptions)
        QuestionOption(title: option),
    ],
  );

  static const String whyId = 'why_start';
  static const String healthAccessId = 'health_access';
  static const String allowHealth = 'Allow';
  static const String skipHealth = 'Not now';
  static const String targetWeightId = 'target_weight';
  static const String recentTrainingId = 'recent_training';
  static const String sportId = 'sport';
  static const String sportDaysId = 'sport_days';
  static const String noSport = 'No';
  static const String trainingHistoryId = 'training_history';
  static const String gymPushupsId = 'gym_pushups';
  static const String gymLiftsGroupId = 'gym_lifts';
  static const String liftRepsId = 'lift_reps';
  static const String trainingDaysId = 'training_days';
  static const String sessionLengthId = 'session_length';
  static const String injuriesId = 'injuries';
  static const String painPrefix = 'pain_';
  static const String injuryOtherJoint = otherOption;
  static const String injuryOtherAreasId = '${painPrefix}other_areas';
  static const String sleepQualityId = 'sleep_quality';
  static const String sleepNightsId = 'health_sleep_nights';
  static const int sleepHistoryNights = 14;
  static const String loseFat = 'Lose Fat';
  static const String gainMuscle = 'Gain Muscle';

  static const List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> historyBands = [
    'Not yet',
    'Under 2 months',
    '2–6 months',
    '6–18 months',
    '18–36 months',
    '3+ years',
  ];

  static const List<String> recentTrainingBands = [
    '0 days',
    '1–4 days',
    '5–12 days',
    '13+ days',
  ];

  static const List<String> sports = [
    'Football',
    'Padel',
    'Tennis',
    'Badminton',
    'Basketball',
    'Running',
    'Cycling',
    'Swimming',
    otherOption,
  ];

  static const List<String> injuryJoints = [
    'Knee',
    'Back',
    'Shoulder',
    'Elbow',
    'Wrist',
    'Neck',
    injuryOtherJoint,
  ];

  static const Map<String, String> liftIds = {
    'lift_squat': 'Squat',
    'lift_bench': 'Bench press',
    'lift_deadlift': 'Deadlift',
    'lift_ohp': 'Overhead press',
  };

  static const List<int> sessionLengths = [30, 45, 60, 75, 90, 105];

  static String sessionLengthLabel(int minutes) =>
      minutes == sessionLengths.last ? '$minutes+ min' : '$minutes min';

  static int? sessionMinutesOf(Object? value) {
    if (value is! String) return null;
    return int.tryParse(value.split(' ').first.replaceAll('+', ''));
  }

  static String painIdOf(String joint) => '$painPrefix${joint.toLowerCase()}';

  static Map<String, double> injuryOtherAreasOf(Map<String, dynamic> answers) {
    final value = answers[injuryOtherAreasId];
    if (value is! Map) return const {};
    return {
      for (final entry in value.entries)
        if (entry.value is num && '${entry.key}'.trim().isNotEmpty)
          '${entry.key}'.trim(): (entry.value as num).toDouble(),
    };
  }

  static List<String> injuredJointsOf(Map<String, dynamic> answers) {
    final value = answers[injuriesId];
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (injuryJoints.contains(item)) item.toString(),
    ];
  }

  static bool hasSleepHistory(Map<String, dynamic> answers) {
    final nights = answers[sleepNightsId];
    return nights is num && nights >= sleepHistoryNights;
  }

  static bool asksTargetWeight(Map<String, dynamic> answers) {
    final goal = answers['primary_goal'];
    return goal == loseFat || goal == gainMuscle;
  }

  static int historyMonthsOf(Object? band) => switch (band) {
    'Under 2 months' => 1,
    '2–6 months' => 2,
    '6–18 months' => 6,
    '18–36 months' => 18,
    '3+ years' => 36,
    _ => 0,
  };

  static const OnboardingPhase _meetPhase = OnboardingPhase(
    id: 'phase_1',
    title: 'Meet WAVE',
    chapter: meetChapter,
    questions: [
      OnboardingQuestion(
        id: 'name',
        title: 'What should I call you?',
        subtitle: 'About 4 minutes, then your plan is ready.',
        inputType: InputType.text,
      ),
      OnboardingQuestion(
        id: 'primary_goal',
        title: 'What is your main goal?',
        subtitle: 'This shapes your whole plan.',
        inputType: InputType.cardSelect,
        options: [
          QuestionOption(
            title: loseFat,
            description: 'Reduce body fat while keeping muscle',
            icon: AppIcons.streak,
          ),
          QuestionOption(
            title: gainMuscle,
            description: 'Build strength and size step by step',
            icon: AppIcons.workouts,
          ),
          QuestionOption(
            title: 'Recomposition',
            description: 'Lose fat and gain muscle',
            icon: AppIcons.sync,
          ),
          QuestionOption(
            title: 'Lifestyle',
            description: 'Improve how you live and feel',
            icon: AppIcons.yoga,
          ),
          QuestionOption(
            title: 'Maintain',
            description: 'Keep your current weight',
            icon: AppIcons.steady,
          ),
        ],
      ),
      OnboardingQuestion(
        id: whyId,
        title: 'What made you start today?',
        subtitle: 'Optional. I will remind you of it on the hard days.',
        inputType: InputType.text,
        isOptional: true,
        isLongText: true,
      ),
    ],
  );

  static OnboardingQuestion get healthAccessQuestion => OnboardingQuestion(
    id: healthAccessId,
    title: 'Can I read ${WearableGuides.sourceNameOf(ios: _isIos)}?',
    subtitle:
        'I fill in what I can, like weight, sleep and steps, so you just '
        'confirm. With 2 weeks of history I know your recovery from day 1.',
    inputType: InputType.permission,
    options: const [
      QuestionOption(title: allowHealth),
      QuestionOption(title: skipHealth),
    ],
  );

  static OnboardingPhase bodyPhaseFor(Map<String, dynamic> answers) =>
      OnboardingPhase(
        id: 'phase_2',
        title: 'Your body',
        chapter: bodyChapter,
        questions: [
          healthAccessQuestion,
          const OnboardingQuestion(
            id: 'dob',
            title: 'When were you born?',
            subtitle: 'Age sets your calories and heart-rate zones.',
            inputType: InputType.datePicker,
          ),
          const OnboardingQuestion(
            id: 'biological_sex',
            title: 'Biological sex',
            subtitle: 'Used for calories and strength standards only.',
            inputType: InputType.singleSelect,
            options: [
              QuestionOption(title: 'Male'),
              QuestionOption(title: 'Female'),
              QuestionOption(title: 'Intersex / Other'),
              QuestionOption(title: 'Prefer not to say'),
            ],
          ),
          const OnboardingQuestion(
            id: 'height',
            title: 'How tall are you?',
            subtitle: 'Switch between cm and ft here.',
            inputType: InputType.numberSlider,
            min: 100.0,
            max: 250.0,
            suffixText: 'cm',
            initialValue: 170.0,
            allowsFeet: true,
          ),
          const OnboardingQuestion(
            id: 'weight',
            title: 'Current weight',
            subtitle: 'Where we start from.',
            inputType: InputType.numberSlider,
            min: 25.0,
            max: 300.0,
            initialValue: 70.0,
            suffixText: 'kg',
          ),
          if (asksTargetWeight(answers))
            const OnboardingQuestion(
              id: targetWeightId,
              title: 'Target weight',
              subtitle: 'Where are you headed?',
              inputType: InputType.numberSlider,
              min: 30.0,
              max: 250.0,
              initialValue: 70.0,
              suffixText: 'kg',
            ),
        ],
      );

  static OnboardingPhase daysPhaseFor(Map<String, dynamic> answers) =>
      OnboardingPhase(
        id: 'phase_days',
        title: 'Your days',
        chapter: daysChapter,
        questions: [
          const OnboardingQuestion(
            id: 'sleep_time',
            title: 'When do you usually fall asleep?',
            inputType: InputType.timePicker,
          ),
          const OnboardingQuestion(
            id: 'wake_time',
            title: 'When do you usually wake up?',
            inputType: InputType.timePicker,
          ),
          const OnboardingQuestion(
            id: 'activity_level',
            title: 'How active is a normal day?',
            subtitle: 'Outside of workouts.',
            inputType: InputType.singleSelect,
            options: [
              QuestionOption(
                title: 'Sedentary',
                description: 'Mostly sitting, under 5k steps',
              ),
              QuestionOption(
                title: 'Lightly Active',
                description: 'Some walking, 5–7.5k steps',
              ),
              QuestionOption(
                title: 'Active',
                description: 'On your feet a lot, 7.5–10k steps',
              ),
              QuestionOption(
                title: 'Very Active',
                description: 'Physical job or 10k+ steps',
              ),
            ],
          ),
          OnboardingQuestion(
            id: recentTrainingId,
            title: 'Days trained in the last 4 weeks?',
            subtitle: 'Any workout counts. This sets how hard week 1 is.',
            inputType: InputType.singleSelect,
            options: [
              for (final band in recentTrainingBands)
                QuestionOption(title: band),
            ],
          ),
          OnboardingQuestion(
            id: sportId,
            title: 'Play any sport regularly?',
            subtitle: 'Match days become conditioning days in your plan.',
            inputType: InputType.singleSelect,
            options: [
              const QuestionOption(title: noSport),
              for (final sport in sports) QuestionOption(title: sport),
            ],
          ),
          if (answers[sportId] is String && answers[sportId] != noSport)
            OnboardingQuestion(
              id: sportDaysId,
              title: 'Which days do you play?',
              inputType: InputType.multiSelect,
              options: [for (final day in weekdays) QuestionOption(title: day)],
            ),
        ],
      );

  static const String trainingPhaseId = 'phase_4';

  static OnboardingPhase trainingPhaseFor(Map<String, dynamic> answers) {
    final primary = primaryTypeOf(answers);
    return OnboardingPhase(
      id: trainingPhaseId,
      title: 'Your training',
      chapter: trainingChapter,
      questions: [
        const OnboardingQuestion(
          id: trainingTypeId,
          title: 'How do you want to train?',
          subtitle: 'Your main training. You can add a second one next.',
          inputType: InputType.singleSelect,
          options: [
            QuestionOption(title: gymType, description: 'Weights and machines'),
            QuestionOption(
              title: calisthenicsType,
              description: 'Bodyweight strength and skills',
            ),
            QuestionOption(
              title: yogaType,
              description: 'Flexibility, balance and calm',
            ),
            QuestionOption(
              title: coachLedType,
              description: 'I have a coach or my own plan. Just log it',
            ),
          ],
        ),
        if (primary != null && primary != coachLedType)
          OnboardingQuestion(
            id: secondaryTypeId,
            title: 'Add a second type?',
            subtitle: 'Optional. One 20–30 min technique session a week.',
            inputType: InputType.singleSelect,
            options: [
              const QuestionOption(title: noSecondary),
              for (final type in trainingTypes)
                if (type != primary) QuestionOption(title: type),
            ],
          ),
        if (hasLibrary(answers))
          OnboardingQuestion(
            id: trainingHistoryId,
            title: 'How long have you trained consistently?',
            subtitle: 'Two or more days a week, without long breaks.',
            inputType: InputType.singleSelect,
            options: [
              for (final band in historyBands) QuestionOption(title: band),
            ],
          ),
      ],
    );
  }

  static OnboardingPhase gymPhaseFor(Map<String, dynamic> answers) =>
      OnboardingPhase(
        id: 'gym_phase',
        title: 'Gym',
        chapter: trainingChapter,
        questions: [
          const OnboardingQuestion(
            id: gymPushupsId,
            title: 'Max strict push-ups?',
            subtitle: 'Chest to the floor, no sagging. One set.',
            inputType: InputType.numberSlider,
            min: 0,
            max: 80,
            initialValue: 10,
            suffixText: 'reps',
          ),
          if (historyMonthsOf(answers[trainingHistoryId]) >= 6)
            OnboardingQuestion(
              id: gymLiftsGroupId,
              title: 'Recent lifts?',
              subtitle:
                  'Optional. A set of 3–8 reps you did lately. These only '
                  'set your day-1 warm-ups, never your level.',
              inputType: InputType.multiQuestion,
              isOptional: true,
              subQuestions: [
                for (final entry in liftIds.entries)
                  OnboardingQuestion(
                    id: entry.key,
                    title: entry.value,
                    inputType: InputType.inlineSlider,
                    min: 0,
                    max: 300,
                    suffixText: 'kg',
                    step: 2.5,
                  ),
                const OnboardingQuestion(
                  id: liftRepsId,
                  title: 'Reps in those sets',
                  inputType: InputType.inlineSlider,
                  min: 3,
                  max: 8,
                  suffixText: 'reps',
                ),
              ],
            ),
          const OnboardingQuestion(
            id: gymPlanLengthId,
            title: 'Plan length',
            subtitle: 'How long should your gym plan run?',
            inputType: InputType.singleSelect,
            options: [
              QuestionOption(
                title: oneMonthPlan,
                description: 'A focused 30-day block to build the habit',
              ),
              QuestionOption(
                title: threeMonthPlan,
                description: 'A 90-day plan with build and peak weeks',
              ),
            ],
          ),
        ],
      );

  static const String schedulePhaseId = 'phase_schedule';

  static OnboardingPhase schedulePhaseFor(Map<String, dynamic> answers) {
    final primary = primaryTypeOf(answers);
    final joints = injuredJointsOf(answers);
    return OnboardingPhase(
      id: schedulePhaseId,
      title: 'Your training',
      chapter: trainingChapter,
      questions: [
        _trainingDaysFor(answers),
        OnboardingQuestion(
          id: sessionLengthId,
          title: 'How long per session?',
          subtitle: 'Warm-up included.',
          inputType: InputType.singleSelect,
          options: [
            for (final minutes in sessionLengths)
              QuestionOption(title: sessionLengthLabel(minutes)),
          ],
        ),
        if (primary == gymType) _gymEquipment,
        if (primary == calisthenicsType) _calEquipment,
        OnboardingQuestion(
          id: injuriesId,
          title: 'Any injuries or pain?',
          subtitle: 'I protect that area and train the rest.',
          inputType: InputType.multiSelectPill,
          options: [
            for (final joint in injuryJoints) QuestionOption(title: joint),
            const QuestionOption(title: 'None'),
          ],
        ),
        if (joints.isNotEmpty)
          OnboardingQuestion(
            id: 'injury_pain',
            title: 'Bothering you now?',
            subtitle: '0 is nothing, 10 is the worst pain you can imagine.',
            inputType: InputType.multiQuestion,
            subQuestions: [
              for (final joint in joints)
                if (joint != injuryOtherJoint)
                  OnboardingQuestion(
                    id: painIdOf(joint),
                    title: joint,
                    inputType: InputType.inlineSlider,
                    min: 0,
                    max: 10,
                    suffixText: '/10',
                  ),
              if (joints.contains(injuryOtherJoint))
                const OnboardingQuestion(
                  id: injuryOtherAreasId,
                  title: 'Where else does it hurt?',
                  inputType: InputType.painAreas,
                  min: 0,
                  max: 10,
                  suffixText: '/10',
                ),
            ],
          ),
      ],
    );
  }

  static OnboardingQuestion _trainingDaysFor(Map<String, dynamic> answers) {
    if (primaryTypeOf(answers) != calisthenicsType) {
      return OnboardingQuestion(
        id: trainingDaysId,
        title: 'Which days can you train?',
        subtitle: 'Pick every day that could work.',
        inputType: InputType.multiSelect,
        options: [for (final day in weekdays) QuestionOption(title: day)],
      );
    }
    final program = CalisthenicsPlacement.programOfProfile(
      CalisthenicsProfileBuilder.profileOf(answers),
    );
    return OnboardingQuestion(
      id: trainingDaysId,
      title: 'Which days can you train?',
      subtitle:
          '${program.name} runs ${program.sessionsPerWeek} sessions a week, '
          'so pick at least ${program.sessionsPerWeek}, ideally not '
          'back-to-back.',
      inputType: InputType.multiSelect,
      minSelections: program.sessionsPerWeek,
      options: [for (final day in weekdays) QuestionOption(title: day)],
    );
  }

  static const OnboardingQuestion _gymEquipment = OnboardingQuestion(
    id: 'gym_equipment',
    title: 'Where do you train?',
    subtitle: 'I swap exercises to match what you have.',
    inputType: InputType.singleSelect,
    options: [
      QuestionOption(
        title: 'Full Gym',
        description: 'Barbells, racks, cables and machines',
      ),
      QuestionOption(
        title: 'Basic Gym',
        description: 'Dumbbells, a bench, a few machines',
      ),
      QuestionOption(
        title: 'Home Gym',
        description: 'Dumbbells or bands at home',
      ),
    ],
  );

  static final List<OnboardingQuestion> _dietQuestions = [
    OnboardingQuestion(
      id: 'preferred_diet',
      title: 'How do you eat?',
      subtitle: 'Meal ideas follow this.',
      inputType: InputType.singleSelect,
      options: [
        QuestionOption(title: 'Vegetarian', description: 'No meat or fish'),
        QuestionOption(title: 'Vegan', description: 'No animal products'),
        QuestionOption(
          title: 'Eggetarian',
          description: 'Vegetarian, plus eggs',
        ),
        QuestionOption(
          title: 'Non-Vegetarian',
          description: 'Meat, fish and eggs',
        ),
        QuestionOption(title: 'Flexible', description: 'A bit of everything'),
      ],
    ),
    OnboardingQuestion(
      id: foodAllergiesId,
      title: 'Any food allergies?',
      subtitle: 'I never suggest these. Not once.',
      inputType: InputType.multiSelectPill,
      options: [
        for (final option in foodAllergyOptions) QuestionOption(title: option),
      ],
    ),
    OnboardingQuestion(
      id: dietaryRestrictionsId,
      title: 'Anything else you avoid?',
      subtitle: 'Religious or personal choices. I lean away from these.',
      inputType: InputType.multiSelectPill,
      options: [
        for (final option in dietaryRestrictionOptions)
          QuestionOption(title: option),
      ],
    ),
  ];

  static const List<String> holdBands = [
    "Can't",
    'Under 10 s',
    '10–20 s',
    '20 s+',
  ];

  static const Map<String, String> calHolds = {
    'cal_hold_lsit': 'L-sit',
    'cal_hold_handstand': 'Wall handstand',
    'cal_hold_tuck_lever': 'Tuck front lever',
    'cal_hold_planche_lean': 'Planche lean',
  };

  static OnboardingPhase calisthenicsPhaseFor(Map<String, dynamic> answers) =>
      OnboardingPhase(
        id: 'calisthenics_phase',
        title: 'Calisthenics',
        chapter: trainingChapter,
        questions: [
          _calCounts,
          _calHoldsQuestion,
          _calPrimarySkill(answers),
          _calSecondarySkill(answers),
        ],
      );

  static final OnboardingQuestion _calCounts = OnboardingQuestion(
    id: 'cal_counts',
    title: 'Your max, strict reps',
    subtitle: 'One clean set each, full range, no kipping. 0 is fine.',
    inputType: InputType.multiQuestion,
    subQuestions: [
      for (final id in [
        CalisthenicsPlacement.pushUps,
        CalisthenicsPlacement.pullUps,
        CalisthenicsPlacement.dips,
      ])
        if (CalisthenicsPlacement.gateById(id) case final gate?)
          OnboardingQuestion(
            id: gate.id,
            title: gate.shortName,
            inputType: InputType.inlineSlider,
            min: 0,
            max: gate.max,
            suffixText: gate.unit,
          ),
    ],
  );

  static final OnboardingQuestion _calHoldsQuestion = OnboardingQuestion(
    id: 'cal_holds',
    title: 'How long can you hold these?',
    subtitle:
        'This only picks which tests day 1 shows. It never sets your level.',
    inputType: InputType.multiQuestion,
    subQuestions: [
      for (final entry in calHolds.entries)
        OnboardingQuestion(
          id: entry.key,
          title: entry.value,
          inputType: InputType.singleSelect,
          options: [for (final band in holdBands) QuestionOption(title: band)],
        ),
    ],
  );

  static final OnboardingQuestion _calHealth = OnboardingQuestion(
    id: HealthScreening.calisthenicsRisksId,
    title: 'Any of these?',
    subtitle:
        'Some calisthenics skills put you upside down or load your neck. '
        'WAVE locks those tracks if one of these applies.',
    inputType: InputType.multiSelect,
    options: [
      for (final option in HealthScreening.calisthenicsRiskOptions)
        QuestionOption(title: option),
    ],
  );

  static CalLevel? skillUnlockOf(String skillId) {
    final stages = CalisthenicsLibrary.stagesOf(skillId);
    if (stages.isEmpty) return null;
    return stages
        .map((stage) => stage.level)
        .reduce((a, b) => a.order <= b.order ? a : b);
  }

  static String skillDescriptionOf(
    CalSkill skill,
    Map<String, dynamic> answers,
  ) {
    final base = 'Tier ${skill.tier}/10 · ${skill.levelsCovered}';
    final unlock = skillUnlockOf(skill.id);
    if (unlock == null) return base;
    final level = CalisthenicsPlacement.provisionalLevelOf(answers);
    if (level.isAtLeast(unlock)) return base;
    return 'Locked · unlocks at ${unlock.title}';
  }

  static List<QuestionOption> _calSkillOptionsFor(
    Map<String, dynamic> answers,
  ) => [
    for (final skill in CalisthenicsLibrary.skills)
      if (CalisthenicsSkillSlots.isSlotEligible(skill.id))
        QuestionOption(
          title: skill.name,
          description: skillDescriptionOf(skill, answers),
        ),
  ];

  static OnboardingQuestion _calPrimarySkill(Map<String, dynamic> answers) =>
      OnboardingQuestion(
        id: 'cal_primary_skill',
        title: 'Primary Skill',
        subtitle:
            'Pick ONE skill to prioritise: it gets two skill slots a week. '
            'Locked or not-yet-ready skills wait on the safe default.',
        inputType: InputType.singleSelect,
        options: _calSkillOptionsFor(answers),
      );

  static OnboardingQuestion _calSecondarySkill(Map<String, dynamic> answers) =>
      OnboardingQuestion(
        id: 'cal_secondary_skill',
        title: 'Secondary Skill',
        subtitle: 'Optional: one more skill for one slot a week.',
        inputType: InputType.singleSelect,
        options: [
          const QuestionOption(title: 'None', description: 'Primary only'),
          ..._calSkillOptionsFor(answers),
        ],
      );

  static const OnboardingQuestion _calEquipment = OnboardingQuestion(
    id: 'cal_equipment',
    title: 'Where do you train?',
    subtitle:
        'Pick what you can use. A wall, floor, mat and a sturdy bench are '
        'assumed. Park bars count as a pull-up bar and dip bars.',
    inputType: InputType.multiSelectPill,
    options: [
      QuestionOption(title: 'Pull-up Bar'),
      QuestionOption(title: 'Rings'),
      QuestionOption(title: 'Bands'),
      QuestionOption(title: 'Parallettes'),
      QuestionOption(title: 'Dip Bars'),
      QuestionOption(title: 'Low Bar'),
      QuestionOption(title: 'Weight Vest / Belt'),
    ],
  );

  static const OnboardingPhase yogaPhase = OnboardingPhase(
    id: 'yoga_phase',
    title: 'Yoga',
    chapter: trainingChapter,
    questions: [
      OnboardingQuestion(
        id: 'yoga_experience',
        title: 'Experience Level',
        subtitle: 'How familiar are you with yoga asanas?',
        inputType: InputType.singleSelect,
        options: [
          QuestionOption(title: 'Beginner', description: 'New to yoga'),
          QuestionOption(
            title: 'Intermediate',
            description: 'Familiar with basic flows',
          ),
          QuestionOption(
            title: 'Advanced',
            description: 'Comfortable with advanced inversions',
          ),
        ],
      ),
      OnboardingQuestion(
        id: 'yoga_style',
        title: 'Preferred Yoga Style',
        subtitle: 'Which style resonates with you?',
        inputType: InputType.singleSelect,
        options: [
          QuestionOption(
            title: 'Hatha',
            description: 'Slow-paced and grounding',
          ),
          QuestionOption(
            title: 'Vinyasa',
            description: 'Breath-synchronized movement',
          ),
          QuestionOption(
            title: 'Ashtanga',
            description: 'Rigorous and structured',
          ),
          QuestionOption(
            title: 'Yin',
            description: 'Deep, long-held passive stretches',
          ),
          QuestionOption(
            title: 'Power',
            description: 'Fitness-based and intense',
          ),
        ],
      ),
      OnboardingQuestion(
        id: 'yoga_goal',
        title: 'Primary Goal',
        subtitle: 'What brings you to the mat?',
        inputType: InputType.singleSelect,
        options: [
          QuestionOption(
            title: 'Flexibility',
            description: 'Increase range of motion',
          ),
          QuestionOption(title: 'Mobility', description: 'Better joint health'),
          QuestionOption(
            title: 'Stress Relief',
            description: 'Calm the nervous system',
          ),
          QuestionOption(
            title: 'Balance',
            description: 'Improve physical stability',
          ),
          QuestionOption(
            title: 'Strength',
            description: 'Build functional strength',
          ),
        ],
      ),
      OnboardingQuestion(
        id: 'yoga_meditation',
        title: 'Meditation Interest',
        subtitle: 'Do you want meditation included in your flows?',
        inputType: InputType.yesNo,
      ),
      OnboardingQuestion(
        id: 'yoga_flexibility',
        title: 'Flexibility Level',
        subtitle: 'How flexible are you currently?',
        inputType: InputType.singleSelect,
        options: [
          QuestionOption(title: 'Low', description: 'Can barely touch knees'),
          QuestionOption(
            title: 'Moderate',
            description: 'Can touch shins/toes',
          ),
          QuestionOption(title: 'High', description: 'Palms flat on the floor'),
        ],
      ),
      OnboardingQuestion(
        id: 'yoga_workout_time',
        title: 'Preferred Practice Time',
        subtitle: 'When is your ideal time to practice?',
        inputType: InputType.singleSelect,
        options: [
          QuestionOption(title: 'Morning', description: 'Start the day right'),
          QuestionOption(title: 'Afternoon', description: 'Midday reset'),
          QuestionOption(title: 'Evening', description: 'Wind down for sleep'),
          QuestionOption(title: 'Flexible'),
        ],
      ),
      OnboardingQuestion(
        id: 'yoga_equipment',
        title: 'Equipment',
        subtitle: 'What props do you have?',
        inputType: InputType.multiSelect,
        options: [
          QuestionOption(title: 'Yoga Mat'),
          QuestionOption(title: 'Blocks'),
          QuestionOption(title: 'Strap'),
          QuestionOption(title: 'Bolster'),
        ],
      ),
    ],
  );

  static const String voiceStyleId = 'wave_communication';
  static const String pushPreferenceId = 'push_intensity';

  static List<OnboardingPhase> get finalPhases => finalPhasesFor(const {});

  static List<OnboardingPhase> finalPhasesFor(Map<String, dynamic> answers) => [
    OnboardingPhase(
      id: 'phase_6',
      title: 'How you tick',
      chapter: tickChapter,
      questions: [
        const OnboardingQuestion(
          id: 'morning_energy',
          title: 'How is your energy most mornings?',
          inputType: InputType.singleSelect,
          options: [
            QuestionOption(title: 'Very Low'),
            QuestionOption(title: 'Low'),
            QuestionOption(title: 'Average'),
            QuestionOption(title: 'High'),
            QuestionOption(title: 'Very High'),
          ],
        ),
        const OnboardingQuestion(
          id: 'stress_level',
          title: 'Stress on most days?',
          inputType: InputType.singleSelect,
          options: [
            QuestionOption(title: 'Very Low'),
            QuestionOption(title: 'Low'),
            QuestionOption(title: 'Moderate'),
            QuestionOption(title: 'High'),
            QuestionOption(title: 'Very High'),
          ],
        ),
        if (!hasSleepHistory(answers))
          const OnboardingQuestion(
            id: sleepQualityId,
            title: 'How well do you sleep?',
            inputType: InputType.singleSelect,
            options: [
              QuestionOption(title: 'Poor', description: 'Wake up a lot'),
              QuestionOption(title: 'Fair', description: 'Restless'),
              QuestionOption(title: 'Good', description: 'Mostly solid'),
              QuestionOption(title: 'Excellent', description: 'Wake up rested'),
            ],
          ),
        const OnboardingQuestion(
          id: 'miss_workouts',
          title: 'What makes you miss workouts?',
          subtitle: 'I build a backup plan for each one.',
          inputType: InputType.multiSelect,
          options: [
            QuestionOption(
              title: 'Busy',
              description: 'You get a 15-min version on those days',
            ),
            QuestionOption(
              title: 'Work',
              description: 'You get a 15-min version on those days',
            ),
            QuestionOption(
              title: 'Family',
              description: 'Missed days roll forward, nothing is lost',
            ),
            QuestionOption(
              title: 'Travel',
              description: 'No-equipment sessions on the road',
            ),
            QuestionOption(
              title: 'Poor Sleep',
              description: 'Sleep habit first',
            ),
            QuestionOption(
              title: 'Low Motivation',
              description: 'Streaks, check-ins and a weekly review',
            ),
          ],
        ),
        const OnboardingQuestion(
          id: pushPreferenceId,
          title: 'How hard should I push you?',
          subtitle: 'Safety rules always win, whatever you pick.',
          inputType: InputType.singleSelect,
          options: [
            QuestionOption(
              title: 'Gentle',
              description: 'No extra top sets or PR attempts',
            ),
            QuestionOption(
              title: 'Balanced',
              description: 'Top sets in heavy weeks, as planned',
            ),
            QuestionOption(
              title: 'Push Me',
              description: 'One extra top set when it is safe',
            ),
          ],
        ),
        const OnboardingQuestion(
          id: voiceStyleId,
          title: 'How should I talk to you?',
          subtitle: 'Pick the line that sounds like the coach you want.',
          inputType: InputType.singleSelect,
          options: [
            QuestionOption(
              title: 'Motivating',
              description: '"Green light today. Let\'s go get that PR."',
            ),
            QuestionOption(
              title: 'Data Driven',
              description: '"HRV +6% vs your norm. Full volume today."',
            ),
            QuestionOption(
              title: 'Supportive',
              description: '"You slept well. Today is a good day to train."',
            ),
            QuestionOption(
              title: 'Minimal',
              description: '"FLOW. Push Day. 55 min."',
            ),
          ],
        ),
      ],
    ),
    const OnboardingPhase(
      id: 'final',
      title: 'Final',
      chapter: tickChapter,
      questions: [
        OnboardingQuestion(
          id: 'loading_screen',
          title: 'WAVE is thinking…',
          subtitle: 'Building your starting point.',
          inputType: InputType.loading,
          options: [
            QuestionOption(title: 'Reading your body answers'),
            QuestionOption(title: 'Setting your fuel targets'),
            QuestionOption(title: 'Matching your level'),
            QuestionOption(title: 'Planning your first week'),
          ],
        ),
        OnboardingQuestion(
          id: 'summary_screen',
          title: 'Your FLOWW Blueprint is ready',
          subtitle: 'Built from your answers.',
          inputType: InputType.summary,
        ),
      ],
    ),
  ];
}
