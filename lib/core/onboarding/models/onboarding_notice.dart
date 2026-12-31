class OnboardingNotice {
  const OnboardingNotice({
    required this.title,
    required this.message,
    required this.actionLabel,
    this.secondLabel,
  });

  final String title;
  final String message;
  final String actionLabel;
  final String? secondLabel;
}
