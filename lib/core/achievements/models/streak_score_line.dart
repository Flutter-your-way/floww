class StreakScoreLine {
  const StreakScoreLine({required this.label, required this.score});

  static const int maxScore = 100;

  final String label;
  final int score;

  double get fraction => (score / maxScore).clamp(0.0, 1.0);

  String get valueLabel => '$score';
}
