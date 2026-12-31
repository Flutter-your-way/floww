import 'package:floww/core/onboarding/models/onboarding_health_facts.dart';

class SavedOnboarding {
  const SavedOnboarding({
    required this.uid,
    required this.progress,
    this.health = OnboardingHealthFacts.empty,
  });

  factory SavedOnboarding.fromJson(Map<String, dynamic> json) =>
      SavedOnboarding(
        uid: json['uid'] as String,
        progress: json['progress'] as Map<String, dynamic>,
        health: OnboardingHealthFacts.fromJson(
          json['health'] as Map<String, dynamic>? ?? const {},
        ),
      );

  final String uid;
  final Map<String, dynamic> progress;
  final OnboardingHealthFacts health;

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'progress': progress,
    'health': health.toJson(),
  };
}
