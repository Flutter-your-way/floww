class GymPeriodWeek {
  const GymPeriodWeek({
    required this.programId,
    required this.week,
    required this.phase,
    required this.multiplier,
    required this.effort,
    required this.note,
  });

  static const Set<String> heavyPhases = {
    'intensify',
    'peak',
    'intensification',
    'realization',
    'strength',
    'peaking',
  };
  static const Set<String> learningPhases = {'learn'};

  final String programId;
  final int week;
  final String phase;
  final double multiplier;
  final String effort;
  final String note;

  String get _phase => phase.toLowerCase();

  bool get isDeload => _phase.startsWith('deload');

  bool get isTest => _phase.contains('test') || _phase.contains('reset');

  bool get isHeavy => !isDeload && heavyPhases.contains(_phase);

  bool get isLearning => learningPhases.contains(_phase);
}
