class OnboardingWaveRequest {
  const OnboardingWaveRequest({
    required this.questionId,
    required this.question,
    required this.answer,
    required this.draft,
    this.read,
    this.name,
    this.recent = const [],
    this.context = const [],
  });

  final String questionId;
  final String question;
  final String answer;
  final String draft;
  final String? read;
  final String? name;
  final List<String> recent;
  final List<String> context;

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'question': question,
    'answer': answer,
    'draft': draft,
    if (read != null) 'read': read,
    if (name != null) 'name': name,
    if (recent.isNotEmpty) 'recent': recent,
    if (context.isNotEmpty) 'context': context,
  };
}
