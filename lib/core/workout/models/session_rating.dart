enum SessionRating {
  tooEasy('Too easy'),
  right('Right'),
  tooHard('Too hard'),
  neededIt('Yes, needed it'),
  feltFine('No, I felt fine');

  const SessionRating(this.label);

  final String label;

  static const List<SessionRating> trainingOptions = [tooEasy, right, tooHard];
  static const List<SessionRating> restoreOptions = [neededIt, feltFine];

  static SessionRating? of(Object? value) {
    for (final rating in values) {
      if (rating.name == value) return rating;
    }
    return null;
  }
}
