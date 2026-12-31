import 'package:floww/config/entities/onboarding_details_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/calisthenics/services/calisthenics_profile_builder.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/models/goal_pace.dart';
import 'package:floww/core/onboarding/models/onboarding_health_facts.dart';
import 'package:floww/core/onboarding/models/onboarding_models.dart';
import 'package:floww/core/onboarding/models/wearable_device.dart';
import 'package:floww/core/onboarding/providers/onboarding_provider.dart';
import 'package:floww/core/onboarding/services/onboarding_rules.dart';
import 'package:floww/core/safety/models/health_screening.dart';

class OnboardingAnswerTranslator {
  const OnboardingAnswerTranslator._();

  static const String _none = 'None';
  static const String _pounds = 'lbs';
  static const String _centimetres = 'cm';
  static const String _metric = 'Metric';
  static const String _imperial = 'Imperial';
  static const double _mlPerLiter = 1000;

  static const Map<String, String> _plainKeys = {
    'sex': 'biological_sex',
    'active': 'activity_level',
    'train': OnboardingData.trainingTypeId,
    'second': OnboardingData.secondaryTypeId,
    'plan': OnboardingData.gymPlanLengthId,
    'session': OnboardingData.sessionLengthId,
    'place': 'gym_equipment',
    'health': OnboardingData.healthAccessId,
    'diet': 'preferred_diet',
    'eating': OnboardingData.eatingNowId,
    'heart': HealthScreening.heartTypeId,
    'bp': HealthScreening.bloodPressureId,
    'energy': 'morning_energy',
    'stress': 'stress_level',
    'sleep': OnboardingData.sleepQualityId,
    'push': OnboardingData.pushPreferenceId,
    'voice': OnboardingData.voiceStyleId,
    'skill1': CalisthenicsProfileBuilder.primaryKey,
    'skill2': CalisthenicsProfileBuilder.secondaryKey,
    'yLevel': 'yoga_experience',
    'yStyle': 'yoga_style',
    'yGoal': 'yoga_goal',
    'yMind': 'yoga_meditation',
    'yFlex': 'yoga_flexibility',
    'yTime': 'yoga_workout_time',
  };

  static const Map<String, String> _listKeys = {
    'sportDays': OnboardingData.sportDaysId,
    'days': OnboardingData.trainingDaysId,
    'miss': 'miss_workouts',
    'calGear': CalisthenicsProfileBuilder.equipmentKey,
    'calRisk': HealthScreening.calisthenicsRisksId,
    'yGear': 'yoga_equipment',
  };

  static const Map<String, String> _repKeys = {
    'Push-ups': CalisthenicsPlacement.pushUps,
    'Pull-ups': CalisthenicsPlacement.pullUps,
    'Dips': CalisthenicsPlacement.dips,
  };

  static const Map<String, String> _editKeys = {
    'calories': 'calories',
    'protein': 'proteinG',
    'water': 'waterMl',
    'sleep': 'sleepHours',
    'steps': 'stepsTarget',
  };

  static const Map<String, String> _wearableNames = {
    'Galaxy Watch': 'Samsung Galaxy Watch',
  };

  static Map<String, dynamic> translate(
    Map<String, dynamic> design, {
    OnboardingHealthFacts health = OnboardingHealthFacts.empty,
    Map<String, num> targetEdits = const {},
    String? wearable,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final answers = <String, dynamic>{};
    void put(String id, Object? value) {
      if (value != null) answers[id] = value;
    }

    for (final entry in _plainKeys.entries) {
      put(entry.value, _text(design[entry.key]));
    }
    for (final entry in _listKeys.entries) {
      put(entry.value, _list(design[entry.key]));
    }

    put('name', _text(design['name']));
    put(OnboardingData.whyId, _text(design['why']));
    put('dob', DateTime.tryParse(_text(design['born']) ?? ''));
    put('height', _tenths(design['height']));
    put('weight', _tenths(design['weight']));
    put(OnboardingData.targetWeightId, _tenths(design['target']));
    put('sleep_time', _timeOn(today, design['bed']));
    put('wake_time', _timeOn(today, design['wake']));
    put(
      OnboardingData.recentTrainingId,
      _band(OnboardingData.recentTrainingBands, design['recent']),
    );
    put(
      OnboardingData.trainingHistoryId,
      _band(OnboardingData.historyBands, design['history']),
    );
    put(OnboardingData.gymPushupsId, _number(design['pushups']));

    _putGoal(answers, _text(design['goal']));
    _putUnits(answers, design);
    _putSports(answers, _list(design['sport']));
    _putLifts(answers, design['lifts']);
    _putCalisthenics(answers, design);
    _putInjuries(answers, _list(design['injuries']), design['pain']);
    _putFood(answers, design);
    _putHealthCheck(answers, design['healthChecks']);
    _putKnownOrOther(
      answers,
      id: HealthScreening.conditionsId,
      picked: _list(design['conds']),
      known: HealthScreening.conditionOptions,
    );
    _putOptionalDays(answers, design['trainEveryDay'] == true);

    if (answers[OnboardingData.healthAccessId] == OnboardingData.allowHealth) {
      put(OnboardingProvider.healthStepsAverageId, health.averageSteps);
      put(OnboardingProvider.healthWorkoutDaysId, health.workoutDays);
      put(OnboardingData.sleepNightsId, health.sleepNights);
    }
    put(
      'wearable_device',
      WearableDevice.fromTitle(_wearableNames[wearable] ?? wearable)?.title,
    );
    if (targetEdits.isNotEmpty) {
      answers[OnboardingDetailsEntity.targetEditsKey] = _editsOf(targetEdits);
    }

    final meta = _metaOf(answers, health, today);
    answers[OnboardingProvider.consentKey] = _consentOf(answers, today);
    answers[OnboardingProvider.answerMetaKey] = meta;
    return answers;
  }

  static void _putGoal(Map<String, dynamic> answers, String? goal) {
    if (goal == null) return;
    answers[OnboardingProvider.primaryGoalId] = goal;
    final pace = GoalPaceConfig.byGoal[goal];
    if (pace == null) return;
    answers[OnboardingProvider.goalPaceId] = pace.initial;
    answers[OnboardingProvider.goalPaceUnitId] = pace.unit;
  }

  static void _putUnits(
    Map<String, dynamic> answers,
    Map<String, dynamic> design,
  ) {
    answers['unit_system'] = design['weightUnit'] == _pounds
        ? _imperial
        : _metric;
    final height = _text(design['heightUnit']);
    answers[OnboardingProvider.heightUnitId] =
        height == null || height == _centimetres
        ? _centimetres
        : OnboardingProvider.feetUnit;
  }

  static void _putSports(Map<String, dynamic> answers, List<String>? sports) {
    if (sports == null || sports.isEmpty) return;
    if (sports.length == 1 &&
        (sports.first == OnboardingData.noSport ||
            _knows(OnboardingData.sports, sports.first))) {
      answers[OnboardingData.sportId] = sports.first;
      return;
    }
    answers[OnboardingData.sportId] = OnboardingData.otherOption;
    answers[OnboardingData.sportOtherId] = sports;
  }

  static void _putLifts(Map<String, dynamic> answers, Object? lifts) {
    if (lifts is! Map) return;
    var given = false;
    for (final entry in OnboardingData.liftIds.entries) {
      final kg = _number(lifts[entry.value]);
      if (kg == null || kg <= 0) continue;
      answers[entry.key] = kg;
      given = true;
    }
    final reps = _number(lifts['reps']);
    if (given && reps != null) answers[OnboardingData.liftRepsId] = reps;
  }

  static void _putCalisthenics(
    Map<String, dynamic> answers,
    Map<String, dynamic> design,
  ) {
    if (design['reps'] case final Map<dynamic, dynamic> reps) {
      for (final entry in _repKeys.entries) {
        final count = _number(reps[entry.key]);
        if (count != null) answers[entry.value] = count;
      }
    }
    if (design['holds'] case final Map<dynamic, dynamic> holds) {
      for (final entry in OnboardingData.calHolds.entries) {
        final band = _band(OnboardingData.holdBands, holds[entry.value]);
        if (band != null) answers[entry.key] = band;
      }
    }
  }

  static void _putInjuries(
    Map<String, dynamic> answers,
    List<String>? injuries,
    Object? pain,
  ) {
    if (injuries == null) return;
    final levels = pain is Map ? pain : const <dynamic, dynamic>{};
    final joints = [
      for (final joint in injuries)
        if (_knows(OnboardingData.injuryJoints, joint)) joint,
    ];
    final areas = <String, double>{
      for (final area in injuries)
        if (area != _none && !joints.contains(area))
          area: ?_number(levels[area]),
    };
    final picked = [
      ...joints,
      if (areas.isNotEmpty && !joints.contains(OnboardingData.injuryOtherJoint))
        OnboardingData.injuryOtherJoint,
    ];
    answers[OnboardingData.injuriesId] = picked.isEmpty ? [_none] : picked;
    for (final joint in joints) {
      final level = _number(levels[joint]);
      if (level != null) answers[OnboardingData.painIdOf(joint)] = level;
    }
    if (areas.isEmpty) return;
    answers[OnboardingData.injuryOtherAreasId] = areas;
    answers[OnboardingData.painIdOf(OnboardingData.injuryOtherJoint)] = areas
        .values
        .reduce((a, b) => a > b ? a : b);
  }

  static void _putFood(
    Map<String, dynamic> answers,
    Map<String, dynamic> design,
  ) {
    _putKnownOrOther(
      answers,
      id: OnboardingData.foodAllergiesId,
      picked: _list(design['allergies']),
      known: OnboardingData.foodAllergyOptions,
    );
    _putKnownOrOther(
      answers,
      id: OnboardingData.dietaryRestrictionsId,
      picked: _list(design['avoid']),
      known: OnboardingData.dietaryRestrictionOptions,
    );
  }

  static void _putKnownOrOther(
    Map<String, dynamic> answers, {
    required String id,
    required List<String>? picked,
    required List<String> known,
  }) {
    if (picked == null) return;
    final typed = [
      for (final item in picked)
        if (item != _none && !_knows(known, item)) item,
    ];
    answers[id] = [
      for (final item in picked)
        if (_knows(known, item)) item,
      if (typed.isNotEmpty && !picked.contains(OnboardingData.otherOption))
        OnboardingData.otherOption,
    ];
    if (typed.isNotEmpty) answers[OnboardingData.otherEntryIds[id]!] = typed;
  }

  static List<OnboardingQuestion> get healthQuestions => [
    ...?OnboardingData.healthCheckOne.subQuestions,
    ...?OnboardingData.healthCheckTwo.subQuestions,
  ];

  static void _putHealthCheck(Map<String, dynamic> answers, Object? checks) {
    if (checks is! List) return;
    final said = {
      for (final check in checks)
        if (check is Map && check['yes'] is bool)
          check['question']: check['yes'] == true,
    };
    for (final question in healthQuestions) {
      final yes = said[question.title];
      if (yes == null) continue;
      answers[question.id] = yes ? HealthScreening.yes : HealthScreening.no;
    }
  }

  static void _putOptionalDays(Map<String, dynamic> answers, bool every) {
    final days = answers[OnboardingData.trainingDaysId];
    final cap = OnboardingRules.liftingCap(answers);
    if (cap == null || days is! List || days.length <= cap) return;
    answers[OnboardingProvider.extraDaysOptionalId] = !every;
  }

  static Map<String, num> _editsOf(Map<String, num> edits) => {
    for (final entry in _editKeys.entries)
      if (edits[entry.key] case final value?)
        entry.value: entry.key == 'water'
            ? (value * _mlPerLiter).round()
            : value,
  };

  static Map<String, dynamic> _consentOf(
    Map<String, dynamic> answers,
    DateTime now,
  ) {
    String state(bool granted) => granted ? 'granted' : 'skipped';
    final health =
        answers[OnboardingData.healthAccessId] == OnboardingData.allowHealth;
    return {
      'health': state(HealthScreening.fromAnswers(answers).isComplete),
      'sleep': state(health),
      'wearable': state(health),
      'conditions': state(answers[HealthScreening.conditionsId] is List),
      'at': AppDateUtils.isoKey(now),
      'policyVersion': OnboardingProvider.consentPolicyVersion,
    };
  }

  static Map<String, dynamic> _metaOf(
    Map<String, dynamic> answers,
    OnboardingHealthFacts health,
    DateTime now,
  ) {
    final fromHealth = {
      if (health.weightKg case final kg? when _tenths(kg) == answers['weight'])
        'weight',
      if (health.heightCm case final cm?
          when cm.roundToDouble() == answers['height'])
        'height',
      if (health.birthDate case final born? when born == answers['dob']) 'dob',
      OnboardingProvider.healthStepsAverageId,
      OnboardingProvider.healthWorkoutDaysId,
      OnboardingData.sleepNightsId,
    };
    final at = AppDateUtils.isoKey(now);
    return {
      for (final id in answers.keys)
        id: {
          'source': fromHealth.contains(id)
              ? OnboardingProvider.sourceHealth
              : OnboardingProvider.sourceTyped,
          'at': at,
        },
    };
  }

  static bool _knows(List<String> options, String value) =>
      options.contains(value);

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  static List<String>? _list(Object? value) => switch (value) {
    List() => [for (final item in value) ?_text(item)],
    String() => [?_text(value)],
    _ => null,
  };

  static double? _number(Object? value) =>
      value is num ? value.toDouble() : null;

  static double? _tenths(Object? value) =>
      value is num ? (value * 10).round() / 10 : null;

  static String? _band(List<String> bands, Object? value) {
    final text = _text(value);
    if (text == null) return null;
    for (final band in bands) {
      if (band == text || band.replaceAll('–', '-') == text) return band;
    }
    return null;
  }

  static DateTime? _timeOn(DateTime day, Object? value) {
    final parts = _text(value)?.split(':').map(int.tryParse).toList();
    if (parts == null || parts.length != 2) return null;
    final hour = parts.first;
    final minute = parts.last;
    if (hour == null || minute == null) return null;
    return DateTime(day.year, day.month, day.day, hour, minute);
  }
}
