import 'package:floww/core/health/models/health_prefill.dart';
import 'package:floww/core/onboarding/providers/onboarding_provider.dart';

class OnboardingHealthFacts {
  const OnboardingHealthFacts({
    this.weightKg,
    this.heightCm,
    this.birthDate,
    this.averageSteps,
    this.workoutDays,
    this.sleepNights = 0,
  });

  factory OnboardingHealthFacts.fromPrefill(HealthPrefill prefill) =>
      OnboardingHealthFacts(
        weightKg: prefill.weightKg,
        heightCm: prefill.heightCm,
        birthDate: prefill.birthDate,
        averageSteps: prefill.stepDays >= HealthPrefillRules.minStepDays
            ? prefill.averageSteps?.round()
            : null,
        workoutDays: prefill.workoutDays,
        sleepNights: prefill.sleepNights,
      );

  factory OnboardingHealthFacts.fromJson(Map<String, dynamic> json) =>
      OnboardingHealthFacts(
        weightKg: (json['weightKg'] as num?)?.toDouble(),
        heightCm: (json['heightCm'] as num?)?.toDouble(),
        birthDate: DateTime.tryParse(json['birthDate'] as String? ?? ''),
        averageSteps: (json['averageSteps'] as num?)?.round(),
        workoutDays: (json['workoutDays'] as num?)?.round(),
        sleepNights: (json['sleepNights'] as num? ?? 0).round(),
      );

  static const OnboardingHealthFacts empty = OnboardingHealthFacts();

  final double? weightKg;
  final double? heightCm;
  final DateTime? birthDate;
  final int? averageSteps;
  final int? workoutDays;
  final int sleepNights;

  Map<String, dynamic> toJson() => {
    'weightKg': ?weightKg,
    'heightCm': ?heightCm,
    'birthDate': ?birthDate?.toIso8601String(),
    'averageSteps': ?averageSteps,
    'workoutDays': ?workoutDays,
    'sleepNights': sleepNights,
  };
}
