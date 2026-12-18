class GymLiftInputItem {
  const GymLiftInputItem({
    required this.id,
    required this.name,
    required this.loadKg,
    required this.reps,
    required this.trainedRecently,
    required this.targetLabel,
    required this.resultLabel,
    required this.passes,
    required this.maxLoadKg,
  });

  final String id;
  final String name;
  final double loadKg;
  final int reps;
  final bool trainedRecently;
  final String targetLabel;
  final String resultLabel;
  final bool passes;
  final double maxLoadKg;
}

class GymPlacementSummary {
  const GymPlacementSummary({
    required this.level,
    required this.program,
    required this.detail,
    this.nextTitle,
    this.progressLabel,
    this.progress,
  });

  final String level;
  final String program;
  final String detail;
  final String? nextTitle;
  final String? progressLabel;
  final double? progress;
}
