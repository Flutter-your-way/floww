class PlanTarget {
  const PlanTarget({
    required this.value,
    required this.min,
    required this.max,
    required this.why,
  });

  final num value;
  final num min;
  final num max;
  final String why;

  Map<String, Object?> toJson() => {
    'value': value,
    'min': min,
    'max': max,
    'why': why,
  };
}

class PlanBlueprint {
  const PlanBlueprint({
    required this.programName,
    required this.split,
    required this.daysPerWeek,
    required this.optionalDays,
    required this.week1Volume,
    required this.week1Label,
    required this.score,
    required this.scoreReason,
    required this.calories,
    required this.proteinG,
    required this.waterLiters,
    required this.sleepHours,
    required this.steps,
    this.medicalNote = '',
  });

  final String programName;
  final String split;
  final int daysPerWeek;
  final int optionalDays;
  final int week1Volume;
  final String week1Label;
  final int score;
  final String scoreReason;
  final PlanTarget calories;
  final PlanTarget proteinG;
  final PlanTarget waterLiters;
  final PlanTarget sleepHours;
  final PlanTarget steps;
  final String medicalNote;

  Map<String, Object?> toJson() => {
    'name': programName,
    'split': split,
    'days': daysPerWeek,
    'extra': optionalDays,
    'vol': week1Volume,
    'week1': week1Label,
    'score': score,
    'say': scoreReason,
    'note': medicalNote,
    'targets': [
      for (final target in [calories, proteinG, waterLiters, sleepHours, steps])
        target.toJson(),
    ],
  };
}

class PlanResult {
  const PlanResult.ready(PlanBlueprint this.blueprint) : message = null;

  const PlanResult.failed([this.message]) : blueprint = null;

  final PlanBlueprint? blueprint;
  final String? message;

  Map<String, Object?> toJson() => {
    'ok': blueprint != null,
    'message': message,
    'plan': blueprint?.toJson(),
  };
}
