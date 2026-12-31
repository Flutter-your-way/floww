enum OnboardingLink { terms, privacy }

class OnboardingResult {
  const OnboardingResult(this._data);

  final Map<String, dynamic> _data;

  Map<String, dynamic> get answers =>
      _data['answers'] as Map<String, dynamic>? ?? const {};

  Map<String, num> get editedTargets {
    final plan = _data['plan'] as Map<String, dynamic>? ?? const {};
    final edits = plan['edits'] as Map<String, dynamic>? ?? const {};
    return edits.cast<String, num>();
  }

  String? get wearable => _data['wearable'] as String?;
}
