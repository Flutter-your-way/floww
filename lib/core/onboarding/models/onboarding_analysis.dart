class OnboardingInsight {
  const OnboardingInsight({required this.title, required this.body});

  final String title;
  final String body;

  factory OnboardingInsight.fromJson(Map<String, dynamic> json) =>
      OnboardingInsight(
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
      );
}

class OnboardingTargets {
  const OnboardingTargets({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    required this.waterMl,
  });

  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatsG;
  final int waterMl;

  factory OnboardingTargets.fromJson(Map<String, dynamic> json) =>
      OnboardingTargets(
        calories: (json['calories'] as num? ?? 0).round(),
        proteinG: (json['proteinG'] as num? ?? 0).round(),
        carbsG: (json['carbsG'] as num? ?? 0).round(),
        fatsG: (json['fatsG'] as num? ?? 0).round(),
        waterMl: (json['waterMl'] as num? ?? 0).round(),
      );
}

class OnboardingStartingPoint {
  const OnboardingStartingPoint({
    required this.score,
    required this.week1Dose,
    this.body,
    this.fuel,
    this.balance,
    this.foundationBlock = false,
    this.bodyFromHistory = false,
  });

  final int score;
  final double week1Dose;
  final int? body;
  final int? fuel;
  final int? balance;
  final bool foundationBlock;
  final bool bodyFromHistory;

  int get dosePercent => (week1Dose * 100).round();

  factory OnboardingStartingPoint.fromJson(
    Map<String, dynamic> json, {
    required int fallbackScore,
  }) => OnboardingStartingPoint(
    score: (json['score'] as num? ?? fallbackScore).round().clamp(0, 100),
    week1Dose: (json['week1Dose'] as num? ?? 1).toDouble(),
    body: (json['body'] as num?)?.round(),
    fuel: (json['fuel'] as num?)?.round(),
    balance: (json['balance'] as num?)?.round(),
    foundationBlock: json['foundationBlock'] as bool? ?? false,
    bodyFromHistory: json['bodyFromHistory'] as bool? ?? false,
  );
}

class TargetRange {
  const TargetRange(this.min, this.max);

  final num min;
  final num max;

  factory TargetRange.fromJson(Object? json, num fallback) {
    if (json is! Map) return TargetRange(fallback, fallback);
    return TargetRange(
      json['min'] as num? ?? fallback,
      json['max'] as num? ?? fallback,
    );
  }

  num clamp(num value) => value.clamp(min, max);
}

class OnboardingBlueprint {
  const OnboardingBlueprint({
    required this.flowScore,
    required this.flowScoreReason,
    required this.workoutSplit,
    required this.sleepHours,
    required this.startingPoint,
    this.stepsTarget = 7000,
  });

  final int flowScore;
  final String flowScoreReason;
  final String workoutSplit;
  final double sleepHours;
  final int stepsTarget;
  final OnboardingStartingPoint startingPoint;

  factory OnboardingBlueprint.fromJson(Map<String, dynamic> json) {
    final score = (json['flowScore'] as num? ?? 0).round().clamp(0, 100);
    return OnboardingBlueprint(
      flowScore: score,
      flowScoreReason: json['flowScoreReason'] as String? ?? '',
      workoutSplit: json['workoutSplit'] as String? ?? 'Full Body',
      sleepHours: (json['sleepHours'] as num? ?? 8).toDouble(),
      stepsTarget: (json['stepsTarget'] as num? ?? 7000).round(),
      startingPoint: OnboardingStartingPoint.fromJson(
        json['startingPoint'] as Map<String, dynamic>? ?? const {},
        fallbackScore: score,
      ),
    );
  }
}

class OnboardingRanges {
  const OnboardingRanges({
    required this.calories,
    required this.proteinG,
    required this.waterMl,
    required this.sleepHours,
    required this.stepsTarget,
  });

  final TargetRange calories;
  final TargetRange proteinG;
  final TargetRange waterMl;
  final TargetRange sleepHours;
  final TargetRange stepsTarget;

  factory OnboardingRanges.fromJson(
    Map<String, dynamic> json,
    OnboardingTargets targets,
    OnboardingBlueprint blueprint,
  ) => OnboardingRanges(
    calories: TargetRange.fromJson(json['calories'], targets.calories),
    proteinG: TargetRange.fromJson(json['proteinG'], targets.proteinG),
    waterMl: TargetRange.fromJson(json['waterMl'], targets.waterMl),
    sleepHours: TargetRange.fromJson(json['sleepHours'], blueprint.sleepHours),
    stepsTarget: TargetRange.fromJson(
      json['stepsTarget'],
      blueprint.stepsTarget,
    ),
  );
}

class OnboardingAnalysis {
  const OnboardingAnalysis({
    required this.headline,
    required this.summary,
    required this.insights,
    required this.targets,
    required this.blueprint,
    required this.ranges,
  });

  final OnboardingRanges ranges;
  final String headline;
  final String summary;
  final List<OnboardingInsight> insights;
  final OnboardingTargets targets;
  final OnboardingBlueprint blueprint;

  factory OnboardingAnalysis.fromJson(Map<String, dynamic> json) {
    final targets = OnboardingTargets.fromJson(
      json['targets'] as Map<String, dynamic>? ?? const {},
    );
    final blueprint = OnboardingBlueprint.fromJson(
      json['blueprint'] as Map<String, dynamic>? ?? const {},
    );
    return OnboardingAnalysis(
      headline: json['headline'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      insights: (json['insights'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(OnboardingInsight.fromJson)
          .where((insight) => insight.title.isNotEmpty)
          .toList(),
      targets: targets,
      blueprint: blueprint,
      ranges: OnboardingRanges.fromJson(
        json['ranges'] as Map<String, dynamic>? ?? const {},
        targets,
        blueprint,
      ),
    );
  }
}
