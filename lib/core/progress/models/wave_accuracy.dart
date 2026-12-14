import 'package:floww/config/theme/app_mode.dart';

enum DayVerdict { right, wrong, unsure }

class AccuracyTally {
  const AccuracyTally({this.right = 0, this.answered = 0});

  static const empty = AccuracyTally();

  final int right;
  final int answered;

  double? get share => answered == 0 ? null : right / answered;

  AccuracyTally add(DayVerdict verdict) => AccuracyTally(
    right: right + (verdict == DayVerdict.right ? 1 : 0),
    answered: answered + 1,
  );
}

class WaveAccuracy {
  const WaveAccuracy({required this.overall, required this.byState});

  static const empty = WaveAccuracy(overall: AccuracyTally.empty, byState: {});

  static const double target = 0.9;

  final AccuracyTally overall;
  final Map<AppThemeMode, AccuracyTally> byState;

  bool get hasAnswers => overall.answered > 0;

  bool get meetsTarget => (overall.share ?? 0) >= target;

  AccuracyTally of(AppThemeMode state) => byState[state] ?? AccuracyTally.empty;
}

class AccuracyRow {
  const AccuracyRow({
    required this.label,
    required this.value,
    required this.progress,
  });

  final String label;
  final String value;
  final double progress;
}
