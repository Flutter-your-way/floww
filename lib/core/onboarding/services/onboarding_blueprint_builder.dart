import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/models/onboarding_analysis.dart';
import 'package:floww/core/onboarding/models/plan_blueprint.dart';
import 'package:floww/core/onboarding/providers/onboarding_provider.dart';
import 'package:floww/core/onboarding/services/onboarding_rules.dart';
import 'package:floww/core/safety/models/health_screening.dart';

class OnboardingBlueprintBuilder {
  const OnboardingBlueprintBuilder._();

  static const double _mlPerLiter = 1000;
  static const String _foundationLabel = 'Foundation';
  static const String _ownProgramName = 'Your own program';

  static PlanBlueprint build(
    Map<String, dynamic> answers,
    OnboardingAnalysis analysis,
  ) {
    final blueprint = analysis.blueprint;
    final start = blueprint.startingPoint;
    final targets = analysis.targets;
    final ranges = analysis.ranges;
    final picked =
        (answers[OnboardingData.trainingDaysId] as List?)?.length ?? 0;
    final optional = answers[OnboardingProvider.extraDaysOptionalId] == true;
    final cap = OnboardingRules.liftingCap(answers);
    final days = cap != null && optional ? picked.clamp(0, cap) : picked;

    return PlanBlueprint(
      programName: _programNameOf(answers),
      split: blueprint.workoutSplit,
      daysPerWeek: days,
      optionalDays: picked - days,
      week1Volume: start.dosePercent,
      week1Label: start.foundationBlock
          ? _foundationLabel
          : '${start.dosePercent}% volume',
      score: start.score,
      scoreReason: blueprint.flowScoreReason,
      calories: _target(
        targets.calories,
        ranges.calories,
        'Your maintenance, adjusted for your goal. Never below your floor.',
      ),
      proteinG: _target(
        targets.proteinG,
        ranges.proteinG,
        _proteinReason(answers['weight'], targets.proteinG),
      ),
      waterLiters: PlanTarget(
        value: targets.waterMl / _mlPerLiter,
        min: ranges.waterMl.min / _mlPerLiter,
        max: ranges.waterMl.max / _mlPerLiter,
        why: '35 ml for each kg, kept between 2 and 4 L.',
      ),
      sleepHours: _target(
        blueprint.sleepHours,
        ranges.sleepHours,
        _sleepReason(answers['wake_time'], blueprint.sleepHours),
      ),
      steps: _target(
        blueprint.stepsTarget,
        ranges.stepsTarget,
        answers[OnboardingProvider.healthStepsAverageId] == null
            ? 'Set from how active your days are.'
            : 'Set from your 2-week average plus 1,000.',
      ),
      medicalNote: _medicalNoteOf(answers),
    );
  }

  static PlanTarget _target(num value, TargetRange range, String why) =>
      PlanTarget(value: value, min: range.min, max: range.max, why: why);

  static String _programNameOf(Map<String, dynamic> answers) {
    final level = OnboardingRules.provisionalLevel(answers);
    return switch (OnboardingData.primaryTypeOf(answers)) {
      OnboardingData.coachLedType => _ownProgramName,
      OnboardingData.calisthenicsType when level != null =>
        CalisthenicsPlacement.programFor(level).name,
      OnboardingData.gymType when level != null => 'Gym · ${level.title}',
      _ => OnboardingData.yogaType,
    };
  }

  static String _proteinReason(Object? weight, int protein) {
    if (weight is! num || weight <= 0) return 'Spread over 3–5 meals.';
    final perKg = (protein / weight * 10).round() / 10;
    final label = perKg % 1 == 0 ? '${perKg.round()}' : '$perKg';
    return 'Set at $label g for each kg, spread over 3–5 meals.';
  }

  static String _sleepReason(Object? wake, double hours) {
    if (wake is! DateTime) return 'Set so you wake up rested.';
    final bed = wake.subtract(Duration(minutes: (hours * 60).round()));
    String pad(int value) => value.toString().padLeft(2, '0');
    return 'Set for a bedtime around ${pad(bed.hour)}:${pad(bed.minute)}.';
  }

  static String _medicalNoteOf(Map<String, dynamic> answers) {
    final screening = HealthScreening.fromAnswers(answers);
    if (!screening.needsDoctorNote && !screening.pregnant) return '';
    return screening.needsClearance
        ? 'Check with your doctor before hard training. Until then I keep '
              'you to walking and mobility.'
        : 'Check with your doctor before hard training. I keep every set '
              'at a safe effort until you are cleared.';
  }
}
