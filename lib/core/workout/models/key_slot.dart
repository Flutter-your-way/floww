class KeySlot {
  const KeySlot({
    required this.date,
    this.isKey = false,
    this.marks = const {},
    this.heavy = const {},
  });

  final DateTime date;
  final bool isKey;
  final Set<String> marks;
  final Set<String> heavy;
}

class KeyMove {
  const KeyMove({required this.to, required this.replaces});

  final DateTime to;
  final bool replaces;
}
