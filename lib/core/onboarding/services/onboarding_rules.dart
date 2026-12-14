import 'dart:math' as math;

import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/calisthenics/services/calisthenics_profile_builder.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/models/onboarding_models.dart';

enum OnboardingPushbackKind {
  heightCheck,
  weightCheck,
  targetDirection,
  targetFloor,
  liftingDays,
  sessionFloor,
}

class OnboardingPushback {
  const OnboardingPushback({
    required this.kind,
    required this.questionId,
    required this.message,
    required this.waveLabel,
    required this.ownLabel,
    this.waveValue,
    this.userValue,
  });

  final OnboardingPushbackKind kind;
  final String questionId;
  final String message;
  final String waveLabel;
  final String ownLabel;
  final Object? waveValue;
  final Object? userValue;

  String get key => '${kind.name}:$userValue';
}

class OnboardingRules {
  const OnboardingRules._();

  static const double minHeightCm = 120;
  static const double maxHeightCm = 230;
  static const double minWeightKg = 30;
  static const double maxWeightKg = 250;
  static const double bmiFloor = 18.5;
  static const double _cmPerMeter = 100;

  static const List<CalLevel> _gymLevels = [
    CalLevel.bg,
    CalLevel.bi,
    CalLevel.ia,
    CalLevel.ad,
  ];
  static const List<int> _historyGates = [2, 6, 18, 36];
  static const List<int> _malePushupGates = [10, 15, 25, 35];
  static const List<int> _femalePushupGates = [3, 8, 15, 20];

  static const Map<CalLevel, int> gymLiftingCaps = {
    CalLevel.ub: 3,
    CalLevel.bg: 4,
    CalLevel.bi: 4,
    CalLevel.ia: 4,
    CalLevel.ad: 4,
  };

  static const Map<CalLevel, int> calisthenicsLiftingCaps = {
    CalLevel.ub: 3,
    CalLevel.bg: 3,
    CalLevel.bi: 4,
    CalLevel.ia: 5,
    CalLevel.ad: 6,
  };

  static const Map<CalLevel, int> gymSessionFloors = {
    CalLevel.ub: 45,
    CalLevel.bg: 45,
    CalLevel.bi: 50,
    CalLevel.ia: 55,
    CalLevel.ad: 60,
  };

  static bool isRecentZero(Map<String, dynamic> answers) =>
      answers[OnboardingData.recentTrainingId] ==
      OnboardingData.recentTrainingBands.first;

  static CalLevel _lower(CalLevel level) =>
      CalLevel.values[math.max(0, level.index - 1)];

  static List<int> pushupGatesFor(Map<String, dynamic> answers) =>
      answers['biological_sex'] == 'Female'
      ? _femalePushupGates
      : _malePushupGates;

  static CalLevel gymProvisionalLevel(Map<String, dynamic> answers) {
    final months = OnboardingData.historyMonthsOf(
      answers[OnboardingData.trainingHistoryId],
    );
    final pushups = answers[OnboardingData.gymPushupsId];
    final unsure = pushups is! num;
    final gates = pushupGatesFor(answers);

    var level = CalLevel.ub;
    for (var index = 0; index < _gymLevels.length; index++) {
      final historyOk = months >= _historyGates[index];
      final pushOk = unsure || pushups >= gates[index];
      if (historyOk && pushOk) level = _gymLevels[index];
    }
    if (unsure && level.index > CalLevel.bi.index) level = CalLevel.bi;
    return isRecentZero(answers) ? _lower(level) : level;
  }

  static CalLevel calisthenicsProvisionalLevel(Map<String, dynamic> answers) {
    final profile = CalisthenicsProfileBuilder.profileOf(answers);
    final level = CalisthenicsPlacement.levelOfProfile(profile);
    if (profile.provisionalLevel != null) return level;
    return isRecentZero(answers) ? _lower(level) : level;
  }

  static CalLevel? provisionalLevel(Map<String, dynamic> answers) =>
      switch (OnboardingData.primaryTypeOf(answers)) {
        OnboardingData.gymType
            when answers[OnboardingData.trainingHistoryId] == null =>
          null,
        OnboardingData.gymType => gymProvisionalLevel(answers),
        OnboardingData.calisthenicsType => calisthenicsProvisionalLevel(
          answers,
        ),
        _ => null,
      };

  static int? liftingCap(Map<String, dynamic> answers) {
    final level = provisionalLevel(answers);
    if (level == null) return null;
    return switch (OnboardingData.primaryTypeOf(answers)) {
      OnboardingData.gymType => gymLiftingCaps[level],
      _ => calisthenicsLiftingCaps[level],
    };
  }

  static int? sessionFloor(Map<String, dynamic> answers) {
    final level = provisionalLevel(answers);
    if (level == null) return null;
    return switch (OnboardingData.primaryTypeOf(answers)) {
      OnboardingData.gymType => gymSessionFloors[level],
      _ => CalisthenicsPlacement.programFor(level).minutes,
    };
  }

  static String experienceOf(CalLevel level) => level.experience;

  static double? healthyFloorKg(Map<String, dynamic> answers) {
    final height = answers['height'];
    if (height is! num || height <= 0) return null;
    final meters = height / _cmPerMeter;
    return (bmiFloor * meters * meters).ceilToDouble();
  }

  static OnboardingPushback? pushbackFor(
    OnboardingQuestion question,
    Map<String, dynamic> answers,
  ) {
    final value = answers[question.id];
    switch (question.id) {
      case 'height':
        if (value is num && (value < minHeightCm || value > maxHeightCm)) {
          return OnboardingPushback(
            kind: OnboardingPushbackKind.heightCheck,
            questionId: question.id,
            message: 'Just checking: ${value.round()} cm?',
            waveLabel: 'Let me fix it',
            ownLabel: "Yes, that's right",
            userValue: value,
          );
        }
      case 'weight':
        if (value is num && (value < minWeightKg || value > maxWeightKg)) {
          return OnboardingPushback(
            kind: OnboardingPushbackKind.weightCheck,
            questionId: question.id,
            message: 'Just checking: ${value.round()} kg?',
            waveLabel: 'Let me fix it',
            ownLabel: "Yes, that's right",
            userValue: value,
          );
        }
      case OnboardingData.targetWeightId:
        return _targetPushback(question, answers);
      case OnboardingData.trainingDaysId:
        final cap = liftingCap(answers);
        if (cap != null && value is List && value.length > cap) {
          final extra = value.length - cap;
          return OnboardingPushback(
            kind: OnboardingPushbackKind.liftingDays,
            questionId: question.id,
            message:
                'At your level, $cap lifting days a week gets the best '
                'results. Your other $extra '
                '${extra == 1 ? 'day becomes an optional' : 'days become optional'} '
                'Zone-2 & mobility ${extra == 1 ? 'day' : 'days'}.',
            waveLabel: 'Sounds good',
            ownLabel: 'Train every day I picked',
            waveValue: cap,
            userValue: value.length,
          );
        }
      case OnboardingData.sessionLengthId:
        final floor = sessionFloor(answers);
        final minutes = OnboardingData.sessionMinutesOf(value);
        if (floor != null && minutes != null && minutes < floor) {
          final offer = OnboardingData.sessionLengths.firstWhere(
            (length) => length >= floor,
            orElse: () => OnboardingData.sessionLengths.last,
          );
          return OnboardingPushback(
            kind: OnboardingPushbackKind.sessionFloor,
            questionId: question.id,
            message:
                'Your program needs about $floor min. Want $offer min? Or '
                'keep $minutes: the core still runs, and busy days get a '
                '15-min version.',
            waveLabel: 'Make it $offer min',
            ownLabel: 'Keep $minutes min',
            waveValue: OnboardingData.sessionLengthLabel(offer),
            userValue: value,
          );
        }
    }
    return null;
  }

  static OnboardingPushback? _targetPushback(
    OnboardingQuestion question,
    Map<String, dynamic> answers,
  ) {
    final target = answers[question.id];
    final weight = answers['weight'];
    final goal = answers['primary_goal'];
    if (target is! num || weight is! num) return null;

    final floor = healthyFloorKg(answers);
    if (floor != null && target < floor) {
      return OnboardingPushback(
        kind: OnboardingPushbackKind.targetFloor,
        questionId: question.id,
        message:
            "That's below a healthy weight for your height. Let's aim for "
            '${floor.round()} kg, and we can review it as you go.',
        waveLabel: 'Aim for ${floor.round()} kg',
        ownLabel: 'Keep ${target.round()} kg',
        waveValue: floor,
        userValue: target,
      );
    }

    final wrongWay = switch (goal) {
      OnboardingData.loseFat => target >= weight,
      OnboardingData.gainMuscle => target <= weight,
      _ => false,
    };
    if (!wrongWay) return null;
    final suggestion = goal == OnboardingData.loseFat
        ? math.max(floor ?? 0, (weight * 0.9).roundToDouble())
        : (weight * 1.05).roundToDouble();
    return OnboardingPushback(
      kind: OnboardingPushbackKind.targetDirection,
      questionId: question.id,
      message: goal == OnboardingData.loseFat
          ? 'To lose fat the target should be under ${weight.round()} kg. '
                'How about ${suggestion.round()} kg?'
          : 'To gain muscle the target should be over ${weight.round()} kg. '
                'How about ${suggestion.round()} kg?',
      waveLabel: 'Use ${suggestion.round()} kg',
      ownLabel: 'Keep ${target.round()} kg',
      waveValue: suggestion,
      userValue: target,
    );
  }
}

class OnboardingTargetRules {
  const OnboardingTargetRules._();

  static const int minSteps = 5000;
  static const int maxSteps = 12000;
  static const int stepsAboveAverage = 1000;
  static const int stepsRounding = 500;
  static const double defaultSleepHours = 8;
  static const double minSleepHours = 7;
  static const double maxSleepHours = 9;
  static const double waterMlPerKg = 35;
  static const double minWaterLiters = 2;
  static const double maxWaterLiters = 4;
  static const double _mlPerLiter = 1000;

  static const Map<String, int> _activitySteps = {
    'Sedentary': 5000,
    'Lightly Active': 7000,
    'Active': 9000,
    'Very Active': 11000,
  };

  static int stepsOf(Map<String, dynamic> answers, {num? average}) {
    final raw = average != null
        ? average + stepsAboveAverage
        : _activitySteps[answers['activity_level']] ?? 7000;
    final rounded = (raw / stepsRounding).round() * stepsRounding;
    return rounded.clamp(minSteps, maxSteps);
  }

  static double waterLitersOf(Object? weightKg) {
    if (weightKg is! num || weightKg <= 0) return minWaterLiters + 0.5;
    final liters = weightKg * waterMlPerKg / _mlPerLiter;
    return ((liters * 10).round() / 10).clamp(minWaterLiters, maxWaterLiters);
  }
}
