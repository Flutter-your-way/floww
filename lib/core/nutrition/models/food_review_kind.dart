enum FoodReviewKind {
  scan(
    title: 'AI Food Scan',
    cardLabel: 'Detected Meal',
    confirmLabel: 'Add to Log',
  ),
  typed(
    title: 'Log this food?',
    cardLabel: 'Summary',
    confirmLabel: 'Yes, Log It',
  ),
  logged(title: 'Food Details', cardLabel: 'Summary');

  const FoodReviewKind({
    required this.title,
    required this.cardLabel,
    this.confirmLabel,
  });

  final String title;
  final String cardLabel;
  final String? confirmLabel;
}
