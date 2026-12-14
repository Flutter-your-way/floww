import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/models/onboarding_models.dart';

class OnboardingCatchUp {
  const OnboardingCatchUp._();

  static const Set<InputType> _skipped = {
    InputType.loading,
    InputType.summary,
    InputType.permission,
  };

  static const Set<String> _healthCheckIds = {
    OnboardingData.healthCheckGroupId,
    OnboardingData.healthCheckGroupTwoId,
  };

  static List<OnboardingQuestion> missingOf(Map<String, dynamic> answers) {
    if (answers.isEmpty || answers['name'] == null) return const [];
    return [
      for (final phase in OnboardingData.activePhasesFor(answers))
        for (final question in phase.questions)
          if (!_skipped.contains(question.inputType) &&
              !question.isOptional &&
              !_healthCheckIds.contains(question.id) &&
              !isAnswered(question, answers))
            question,
    ];
  }

  static bool isAnswered(
    OnboardingQuestion question,
    Map<String, dynamic> answers,
  ) {
    if (question.isOptional) return true;
    if (question.inputType == InputType.multiQuestion) {
      return (question.subQuestions ?? const <OnboardingQuestion>[]).every(
        (sub) => isAnswered(sub, answers),
      );
    }
    final answer = answers[question.id];
    return switch (question.inputType) {
      InputType.text => answer is String && answer.trim().isNotEmpty,
      InputType.painAreas => answer is Map && answer.isNotEmpty,
      InputType.multiSelect || InputType.multiSelectPill =>
        question.minSelections == 0 ||
            (answer is List && answer.length >= question.minSelections),
      _ => answer != null,
    };
  }
}
