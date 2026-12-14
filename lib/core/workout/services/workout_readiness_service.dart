import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/safety/models/health_screening.dart';
import 'package:floww/core/safety/models/safety_status.dart';
import 'package:floww/core/safety/services/safety_service.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';
import 'package:floww/core/settings/services/settings_service.dart';

enum ReadinessLevel { low, normal, high }

enum ProtectedArea {
  legs,
  power,
  straightArm,
  shoulderExtension,
  elbowFlexor,
  overhead,
}

enum PushPreference { gentle, balanced, pushMe }

class WorkoutReadiness {
  const WorkoutReadiness({
    required this.level,
    this.reasons = const [],
    this.state,
    this.strainDebit = 0,
    this.lightSteady = false,
    this.protectedAreas = const {},
    this.pushPreference = PushPreference.balanced,
    this.holdsMaxEfforts = false,
    this.sport,
    this.stillTrains = false,
  });

  static const WorkoutReadiness normal = WorkoutReadiness(
    level: ReadinessLevel.normal,
  );

  static const int _lightDebit = FlowwRules.strainLightDebit;
  static const int _heavyDebit = FlowwRules.strainMidDebit;
  static const String _restoreStreakCap = 'restoreStreak';
  static const Set<ProtectedArea> activityAreas = {
    ProtectedArea.legs,
    ProtectedArea.power,
  };

  static const Map<String, Set<ProtectedArea>> sportAreas = {
    'Football': {ProtectedArea.legs, ProtectedArea.power},
    'Running': {ProtectedArea.legs, ProtectedArea.power},
    'Cycling': {ProtectedArea.legs, ProtectedArea.power},
    'Basketball': {ProtectedArea.legs, ProtectedArea.power},
    'Padel': {
      ProtectedArea.legs,
      ProtectedArea.straightArm,
      ProtectedArea.shoulderExtension,
      ProtectedArea.overhead,
    },
    'Tennis': {
      ProtectedArea.legs,
      ProtectedArea.straightArm,
      ProtectedArea.shoulderExtension,
      ProtectedArea.overhead,
    },
    'Badminton': {
      ProtectedArea.legs,
      ProtectedArea.straightArm,
      ProtectedArea.shoulderExtension,
      ProtectedArea.overhead,
    },
    'Swimming': {
      ProtectedArea.straightArm,
      ProtectedArea.shoulderExtension,
      ProtectedArea.elbowFlexor,
      ProtectedArea.overhead,
    },
  };

  final ReadinessLevel level;
  final List<String> reasons;
  final AppThemeMode? state;
  final int strainDebit;
  final bool lightSteady;
  final Set<ProtectedArea> protectedAreas;
  final PushPreference pushPreference;
  final bool holdsMaxEfforts;
  final String? sport;
  final bool stillTrains;

  bool get isLow => level == ReadinessLevel.low;

  bool get isHigh => level == ReadinessLevel.high;

  bool get isRestore => state == AppThemeMode.restore;

  bool get isSteady => state == AppThemeMode.steady;

  bool get isFlow => state == AppThemeMode.flow;

  bool get reachedTrainingDone => strainDebit >= FlowwRules.trainingDoneDebit;

  bool get trainingDone => reachedTrainingDone && !stillTrains;

  bool get dropsTopSet => strainDebit >= _lightDebit;

  bool get scalesForStrain => strainDebit >= _heavyDebit;

  static ReadinessLevel _levelOf(AppThemeMode state) => switch (state) {
    AppThemeMode.restore => ReadinessLevel.low,
    AppThemeMode.steady => ReadinessLevel.normal,
    AppThemeMode.flow => ReadinessLevel.high,
  };

  static AppThemeMode _lower(AppThemeMode a, AppThemeMode b) =>
      FlowwRules.lower(a, b);

  static PushPreference pushPreferenceOf(Object? value) => switch (value) {
    'Gentle' => PushPreference.gentle,
    'Push Me' => PushPreference.pushMe,
    _ => PushPreference.balanced,
  };

  static WorkoutReadiness contextOf({
    required DateTime date,
    DailyFlowEntry? today,
    DailyFlowEntry? yesterday,
    AppThemeMode? override,
    Map<String, dynamic> answers = const {},
    bool healthCleared = false,
    bool stillTrains = false,
  }) {
    final reasons = <String>[];
    var state = today != null && today.hasScore
        ? today.state ?? AppThemeMode.steady
        : AppThemeMode.steady;
    if (override != null &&
        FlowwRules.rankOf(override) < FlowwRules.rankOf(state)) {
      state = override;
      reasons.add('you asked WAVE for an easier day');
    }
    final screening = HealthScreening.fromAnswers(answers);
    final holds = screening.holdsMaxEfforts && !healthCleared;
    if (holds && state == AppThemeMode.flow) {
      state = _lower(state, AppThemeMode.steady);
      reasons.add('your health check keeps you at a steady dose');
    }
    final sport = answers[OnboardingData.sportId];
    final sportDays = answers[OnboardingData.sportDaysId];
    final areas = <ProtectedArea>{};
    if (sport is String && sportDays is List) {
      bool plays(DateTime day) => sportDays.contains(
        OnboardingData.weekdays[day.weekday - DateTime.monday],
      );
      final todayDebit = today?.strainDebit ?? 0;
      final yesterdayDebit = yesterday?.strainDebit ?? 0;
      final recent =
          (plays(date) && todayDebit >= _lightDebit) ||
          (plays(AppDateUtils.addDays(date, -1)) &&
              yesterdayDebit >= _heavyDebit);
      if (recent) areas.addAll(sportAreas[sport] ?? const {});
    }
    final overrides =
        stillTrains &&
        (today?.strainDebit ?? 0) >= FlowwRules.trainingDoneDebit;
    if (overrides) {
      state = _lower(state, AppThemeMode.steady);
      if (areas.isEmpty) areas.addAll(activityAreas);
      reasons.add('you chose to train after your activity');
    }
    return WorkoutReadiness(
      level: _levelOf(state),
      reasons: ['today is ${state.name.toUpperCase()}', ...reasons],
      state: state,
      strainDebit: today?.strainDebit ?? 0,
      lightSteady:
          state == AppThemeMode.steady &&
          (today?.caps.contains(_restoreStreakCap) ?? false),
      protectedAreas: areas,
      pushPreference: pushPreferenceOf(
        answers[OnboardingData.pushPreferenceId],
      ),
      holdsMaxEfforts: holds || overrides,
      sport: sport is String ? sport : null,
      stillTrains: overrides,
    );
  }
}

class WorkoutReadinessService {
  WorkoutReadinessService({
    OnboardingAnswersService? answersService,
    SettingsService? settingsService,
    SafetyService? safetyService,
  }) : _answers = answersService ?? OnboardingAnswersService(),
       _settings = settingsService ?? SettingsService(),
       _safety = safetyService ?? SafetyService();

  final OnboardingAnswersService _answers;
  final SettingsService _settings;
  final SafetyService _safety;

  Future<WorkoutReadiness> assess(List<WorkoutSessionEntity> history) async {
    final today = AppDateUtils.dateOnly(DateTime.now());
    final results = await Future.wait<Object?>([
      _flowOn(today),
      _flowOn(AppDateUtils.addDays(today, -1)),
      _settings.watchFlowModeOverride(today).first.catchError((_) => null),
      _answers.loadAnswers().catchError((_) => <String, dynamic>{}),
      _safety.watch().first.catchError((_) => SafetyStatus.empty),
      _settings.loadStillTrain(today).catchError((_) => false),
    ]);
    return WorkoutReadiness.contextOf(
      date: today,
      today: results[0] as DailyFlowEntry?,
      yesterday: results[1] as DailyFlowEntry?,
      override: results[2] as AppThemeMode?,
      answers: results[3] as Map<String, dynamic>,
      healthCleared: (results[4] as SafetyStatus).isHealthCleared,
      stillTrains: results[5] as bool,
    );
  }

  Future<DailyFlowEntry?> _flowOn(DateTime day) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    try {
      final doc = await FirebaseFirestore.instance
          .collection(AppCollection.users)
          .doc(uid)
          .collection(AppCollection.dailyFlow)
          .doc(AppDateUtils.dateKey(day))
          .get();
      final data = doc.data();
      return data == null ? null : DailyFlowEntry.fromJson(data);
    } catch (e) {
      debugPrint('read daily flow failed: $e');
      return null;
    }
  }
}
