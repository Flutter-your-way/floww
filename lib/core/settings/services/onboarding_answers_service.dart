import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/entities/onboarding_details_entity.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/recovery/services/muscle_map_service.dart';

class OnboardingAnswersException implements Exception {
  OnboardingAnswersException(this.message);

  final String message;

  @override
  String toString() => message;
}

class OnboardingAnswersService {
  OnboardingAnswersService();

  static const String _yes = 'Yes';
  static const String _no = 'No';
  static const String _later = "I'll do it later";
  static const String _wearableDeviceKey = 'wearable_device';
  static const String _targetsKey = 'targetsPermissions';
  static const String _wearableDeviceField = 'wearableDevice';
  static const String _gymDetailsKey = 'gymDetails';
  static const String _placedLevelField = 'placedLevel';
  static const String _testedLevelField = 'testedLevel';

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  String get _requireUserId {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw OnboardingAnswersException('Please sign in again.');
    return uid;
  }

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection(AppCollection.onboardingDetails).doc(uid);

  Future<Map<String, dynamic>> loadAnswers() async {
    final uid = _requireUserId;
    try {
      final snapshot = await _doc(uid).get();
      return answersOf(snapshot.data());
    } catch (e, stackTrace) {
      debugPrint('loadAnswers failed: $e\n$stackTrace');
      throw OnboardingAnswersException('Could not load your answers.');
    }
  }

  Future<Map<String, dynamic>> loadDetails() async {
    final uid = _requireUserId;
    try {
      return (await _doc(uid).get()).data() ?? const {};
    } catch (e, stackTrace) {
      debugPrint('loadDetails failed: $e\n$stackTrace');
      throw OnboardingAnswersException('Could not load your answers.');
    }
  }

  Stream<Map<String, dynamic>> watchAnswers() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value(const {});
    return _doc(uid).snapshots().map((snapshot) => answersOf(snapshot.data()));
  }

  Future<String?> loadWearableDevice() async {
    final answers = await loadAnswers();
    return answers[_wearableDeviceKey] as String?;
  }

  Future<void> saveWearableDevice(String device) async {
    final uid = _requireUserId;
    try {
      await _doc(uid).set({
        _targetsKey: {_wearableDeviceField: device},
      }, SetOptions(merge: true));
    } catch (e, stackTrace) {
      debugPrint('saveWearableDevice failed: $e\n$stackTrace');
      throw OnboardingAnswersException('Could not save your device.');
    }
  }

  Future<void> saveGymTestedLevel(String code) async {
    final uid = _requireUserId;
    try {
      await _doc(uid).set({
        _gymDetailsKey: {_placedLevelField: code, _testedLevelField: code},
      }, SetOptions(merge: true));
    } catch (e, stackTrace) {
      debugPrint('saveGymTestedLevel failed: $e\n$stackTrace');
      throw OnboardingAnswersException('Could not save your level.');
    }
  }

  static const String splitCheckedInKey = 'gym_split_checked_in';

  Future<void> saveGymCheckIn({
    required String split,
    required List<String> muscles,
  }) async {
    final uid = _requireUserId;
    try {
      await _doc(uid).set({
        _gymDetailsKey: {
          'preferredSplit': split,
          'targetMuscleGroups': muscles,
          'splitCheckedIn': true,
        },
      }, SetOptions(merge: true));
    } catch (e, stackTrace) {
      debugPrint('saveGymCheckIn failed: $e\n$stackTrace');
      throw OnboardingAnswersException('Could not save your check-in.');
    }
  }

  Future<void> saveDetails(Map<String, Map<String, dynamic>> details) async {
    if (details.isEmpty) return;
    final uid = _requireUserId;
    try {
      await _doc(uid).set(details, SetOptions(merge: true));
    } catch (e, stackTrace) {
      debugPrint('saveDetails failed: $e\n$stackTrace');
      throw OnboardingAnswersException('Could not save your answers.');
    }
  }

  Future<void> saveAnswers(Map<String, dynamic> answers) async {
    final uid = _requireUserId;
    final now = DateTime.now();
    try {
      final details =
          OnboardingDetailsEntity.fromAnswers(
            uid: uid,
            answers: answers,
            startedAt: now,
            updatedAt: now,
          ).toJson()..removeWhere(
            (key, _) => key == 'startedAt' || key == 'completedAt',
          );
      await _doc(uid).set(details, SetOptions(merge: true));
      unawaited(MuscleMapService.useBiologicalSex(answers['biological_sex']));
    } catch (e, stackTrace) {
      debugPrint('saveAnswers failed: $e\n$stackTrace');
      throw OnboardingAnswersException('Could not save your answers.');
    }
  }

  static Map<String, dynamic> answersOf(Map<String, dynamic>? details) {
    final answers = <String, dynamic>{};

    void put(String key, dynamic value) {
      if (value != null) answers[key] = value;
    }

    final profile = _section(details, 'profile');
    put('name', profile?['name']);
    put('dob', _date(profile?['dateOfBirth']));
    put('biological_sex', profile?['biologicalSex']);
    put('unit_system', profile?['unitSystem']);
    put('height', _number(profile?['heightCm']));
    put('weight', _number(profile?['weightKg']));
    put('why_start', profile?['whyText']);

    final goals = _section(details, 'goalsActivity');
    put('primary_goal', goals?['primaryGoal']);
    put('target_weight', _number(goals?['targetWeightKg']));
    put('weighing_scale', _yesNo(goals?['hasWeighingScale']));
    put('activity_level', goals?['activityLevel']);
    put('sleep_time', _time(goals?['sleepTime']));
    put('wake_time', _time(goals?['wakeTime']));
    put('goal_pace', _number(goals?['goalPace']));
    put('goal_pace_unit', goals?['goalPaceUnit']);
    put('recent_training', goals?['recentTraining']);
    put('sport', goals?['sport']);
    final sportDays = _list(goals?['sportDays']);
    if (sportDays != null && sportDays.isNotEmpty) put('sport_days', sportDays);

    final diet = _section(details, 'healthDiet');
    put('health_conditions', _list(diet?['healthConditions']));
    put('preferred_diet', _dietList(diet?['preferredDiet']));
    put('food_allergies', _list(diet?['foodAllergies']));
    put('dietary_restrictions', _list(diet?['dietaryRestrictions']));
    put('motivation', diet?['motivation']);
    put('food_allergies_other', diet?['foodAllergiesOther']);
    put('eating_now', diet?['eatingNow']);
    final otherAreas = OnboardingData.injuryOtherAreasOf({
      OnboardingData.injuryOtherAreasId: diet?['injuryOther'],
    });
    if (otherAreas.isNotEmpty) {
      put(OnboardingData.injuryOtherAreasId, otherAreas);
    }
    final injuries = diet?['injuries'];
    if (injuries is Map) {
      put('injuries', injuries.isEmpty ? ['None'] : [...injuries.keys]);
      for (final entry in injuries.entries) {
        put('pain_${'${entry.key}'.toLowerCase()}', _number(entry.value));
      }
    }
    final healthCheck = diet?['healthCheck'];
    if (healthCheck is Map) {
      for (final entry in healthCheck.entries) {
        if (entry.value is String) put('${entry.key}', entry.value);
      }
    }

    final training = _section(details, 'trainingSetup');
    final wantsPlan = training?['wantsPersonalizedPlan'];
    put('create_plan', wantsPlan is bool ? (wantsPlan ? _yes : _later) : null);
    final trainingTypes = _list(training?['trainingTypes']) ?? const [];
    final trainingType = training?['trainingType'];
    final primary = trainingType is String
        ? trainingType
        : trainingTypes.isEmpty
        ? null
        : trainingTypes.first;
    put('training_type', primary);
    final secondary =
        training?['secondaryType'] ??
        (trainingTypes.length > 1 ? trainingTypes[1] : null);
    if (primary != null && training?['coachLed'] != true) {
      put('secondary_type', secondary ?? 'None');
    }
    put('training_history', training?['historyBand']);
    put('gym_pushups', _number(training?['gymPushups']));
    final lifts = training?['recentLifts'];
    if (lifts is Map) {
      for (final entry in lifts.entries) {
        put('${entry.key}', _number(entry.value));
      }
    }
    put('lift_reps', _number(training?['liftReps']));
    final days = [
      ...?_list(training?['trainingDays']),
      ...?_list(training?['optionalDays']),
    ];
    final extra = training?['extraDaysOptional'];
    if (extra is bool) put('extra_days_optional', extra);
    final minutes = training?['sessionMinutes'];

    final gym = _section(details, 'gymDetails');
    put('gym_experience', gym?['experienceLevel']);
    put('gym_goals', _list(gym?['goals']));
    put('gym_days', _list(gym?['trainingDays']));
    put('gym_duration', gym?['workoutDuration']);
    put('gym_equipment', gym?['equipment']);
    put('gym_split', gym?['preferredSplit']);
    put('gym_muscle_groups', _list(gym?['targetMuscleGroups']));
    put('gym_plan_length', gym?['planLength']);
    put(splitCheckedInKey, gym?['splitCheckedIn']);
    put(OnboardingGymDetails.testedLevelKey, gym?['testedLevel']);

    final cal = _section(details, 'calisthenicsDetails');
    put('cal_bodyweight', _number(cal?['bodyweightKg']));
    put('cal_max_pushups', _number(cal?['maxPushups']));
    put('cal_max_pullups', _number(cal?['maxPullups']));
    put('cal_max_dips', _number(cal?['maxDips']));
    final gateResults = cal?['gateResults'];
    if (gateResults is Map) {
      for (final result in gateResults.entries) {
        put('${result.key}', _number(result.value));
      }
    }
    put('cal_skills', _list(cal?['currentSkills']));
    put('cal_health', _list(cal?['healthFlags']));
    final skillGoals = _list(cal?['skillGoals']);
    put(
      'cal_primary_skill',
      cal?['primarySkill'] ??
          (skillGoals != null && skillGoals.isNotEmpty
              ? skillGoals.first
              : null),
    );
    put('cal_secondary_skill', cal?['secondarySkill']);
    final holds = cal?['holds'];
    if (holds is Map) {
      for (final entry in holds.entries) {
        if (entry.value is String) put('${entry.key}', entry.value);
      }
    }
    put('cal_equipment', _list(cal?['equipment']));
    put('cal_days', _list(cal?['trainingDays']));
    put('cal_workout_time', cal?['preferredWorkoutTime']);
    put('cal_injuries', _list(cal?['injuries']));

    final yoga = _section(details, 'yogaDetails');
    put('yoga_experience', yoga?['experienceLevel']);
    put('yoga_style', yoga?['preferredStyle']);
    put('yoga_goal', yoga?['primaryGoal']);
    put('yoga_meditation', _yesNo(yoga?['wantsMeditation']));
    put('yoga_flexibility', yoga?['flexibilityLevel']);
    put('yoga_duration', yoga?['practiceDuration']);
    put('yoga_days', _list(yoga?['practiceDays']));
    put('yoga_workout_time', yoga?['preferredPracticeTime']);
    put('yoga_equipment', _list(yoga?['equipment']));
    put('yoga_injuries', _list(yoga?['injuries']));

    put(
      'training_days',
      days.isNotEmpty
          ? days
          : _list(gym?['trainingDays']) ??
                _list(cal?['trainingDays']) ??
                _list(yoga?['practiceDays']),
    );
    put(
      'session_length',
      minutes is num
          ? _sessionLabel(minutes.toInt())
          : _sessionLabelOf(
              gym?['workoutDuration'] ??
                  cal?['workoutDuration'] ??
                  yoga?['practiceDuration'],
            ),
    );
    if (answers['injuries'] == null) {
      final legacy =
          _list(cal?['injuries']) ?? _list(yoga?['injuries']) ?? const [];
      if (legacy.isNotEmpty) put('injuries', legacy);
    }

    final targets = _section(details, 'targetsPermissions');
    put('steps_target', _number(targets?['stepsTarget']));
    put('sleep_target', _number(targets?['sleepTargetHours']));
    put('water_target', _number(targets?['waterTargetLiters']));
    put('apple_health', targets?['wearablesConnected']);
    put('referral', targets?['referralSource']);
    put('wearable_device', targets?['wearableDevice']);
    put('health_access', targets?['healthAccess']);

    final flo = _section(details, 'floState');
    put('morning_energy', flo?['morningEnergy']);
    put('recovery_speed', flo?['recoverySpeed']);
    put('stress_level', flo?['stressLevel']);
    final sleepQuality = flo?['sleepQuality'];
    if (sleepQuality is String && sleepQuality.isNotEmpty) {
      put('sleep_quality', sleepQuality);
    }
    put('miss_workouts', _list(flo?['missWorkoutReasons']));
    put('training_behaviour', flo?['badDayBehaviour']);
    put('wave_communication', flo?['communicationStyle']);
    put('push_intensity', flo?['pushIntensity']);

    final start = _section(_section(details, 'blueprint'), 'startingPoint');
    put('week1_dose', _number(start?['week1Dose']));
    put('foundation_block', start?['foundationBlock']);
    put('onboarded_at', details?['completedAt'] ?? details?['startedAt']);

    OnboardingData.restoreOtherEntries(answers);
    return answers;
  }

  static const List<int> _sessionLengths = [30, 45, 60, 75, 90, 105];

  static String _sessionLabel(int minutes) {
    final nearest = _sessionLengths.reduce(
      (a, b) => (a - minutes).abs() <= (b - minutes).abs() ? a : b,
    );
    return nearest == _sessionLengths.last ? '$nearest+ min' : '$nearest min';
  }

  static String? _sessionLabelOf(Object? value) {
    if (value is! String) return null;
    final minutes = int.tryParse(value.split(' ').first.replaceAll('+', ''));
    return minutes == null ? null : _sessionLabel(minutes);
  }

  static Map<String, dynamic>? _section(
    Map<String, dynamic>? data,
    String key,
  ) {
    final value = data?[key];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  static double? _number(dynamic value) =>
      value is num ? value.toDouble() : null;

  static List<String>? _list(dynamic value) =>
      value is List ? List<String>.from(value) : null;

  static List<String>? _dietList(dynamic value) => switch (value) {
    List() => List<String>.from(value),
    String() when value.trim().isNotEmpty =>
      value.split(',').map((item) => item.trim()).toList(),
    _ => null,
  };

  static String? _yesNo(dynamic value) =>
      value is bool ? (value ? _yes : _no) : null;

  static DateTime? _date(dynamic value) =>
      value is String ? DateTime.tryParse(value) : null;

  static DateTime? _time(dynamic value) {
    if (value is! String) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }
}
