import 'package:floww/core/wave/models/wave_plan_preview.dart';

enum WavePlanBuildStep {
  request('Reading what you asked for'),
  exercises('Matching exercises to your setup'),
  days('Mapping out each day'),
  checks('Checking it against your current plan');

  const WavePlanBuildStep(this.label);

  final String label;
}

enum WavePlanReplaceStep {
  clearing('Clearing your old sessions'),
  scheduling('Putting your new days in Workouts'),
  syncing('Updating Home and today\'s workout');

  const WavePlanReplaceStep(this.label);

  final String label;
}

typedef WavePlanBuildListener =
    void Function(WavePlanBuildStep step, List<WavePlanPreviewDay> week);

class WavePlanBuild {
  const WavePlanBuild({
    required this.title,
    required this.steps,
    this.index = 0,
    this.mapsAt = 0,
    this.week = const [],
  });

  static final WavePlanBuild building = WavePlanBuild(
    title: 'WAVE is building your plan',
    steps: [for (final step in WavePlanBuildStep.values) step.label],
    mapsAt: WavePlanBuildStep.days.index,
  );

  static WavePlanBuild replacing(List<WavePlanPreviewDay> week) =>
      WavePlanBuild(
        title: 'WAVE is replacing your plan',
        steps: [for (final step in WavePlanReplaceStep.values) step.label],
        mapsAt: WavePlanReplaceStep.scheduling.index,
        week: week,
      );

  final String title;
  final List<String> steps;
  final int index;
  final int mapsAt;
  final List<WavePlanPreviewDay> week;

  bool get isDone => index >= steps.length;

  bool get isMapping => index == mapsAt;

  bool get showsWeek => index >= mapsAt && week.isNotEmpty;

  double get fraction => (index / steps.length).clamp(0.0, 1.0);

  String get percentLabel => '${(fraction * 100).round()}%';

  String get stepLabel => isDone ? steps.last : steps[index];

  WavePlanBuild copyWith({int? index, List<WavePlanPreviewDay>? week}) =>
      WavePlanBuild(
        title: title,
        steps: steps,
        mapsAt: mapsAt,
        index: index ?? this.index,
        week: week ?? this.week,
      );
}
