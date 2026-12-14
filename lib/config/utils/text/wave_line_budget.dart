class WaveLineBudget {
  const WaveLineBudget._();

  static final RegExp _sentenceBreak = RegExp(r'(?<=[.!?]["”’)]?)\s+');
  static final RegExp _trailing = RegExp(r'[\s,;:.!?]+$');

  static String fit(String line, int maxChars) {
    final text = line.trim();
    if (text.length <= maxChars) return text;
    final sentences = [
      for (final part in text.split(_sentenceBreak))
        if (part.trim().isNotEmpty) part.trim(),
    ];
    String? best;
    for (var start = 0; start < sentences.length; start++) {
      for (var end = start + 1; end <= sentences.length; end++) {
        final window = sentences.sublist(start, end).join(' ');
        if (window.length > maxChars) break;
        if (best == null || window.length >= best.length) best = window;
      }
    }
    if (best != null && best.length * 2 >= maxChars) return best;
    final longest = sentences.reduce((a, b) => b.length > a.length ? b : a);
    return _cut(longest, maxChars);
  }

  static String _cut(String sentence, int maxChars) {
    final words = sentence.split(RegExp(r'\s+'));
    final kept = StringBuffer();
    for (final word in words) {
      final next = kept.isEmpty ? word : '$kept $word';
      if (next.length >= maxChars) break;
      kept
        ..clear()
        ..write(next);
    }
    final body = kept.toString().replaceAll(_trailing, '');
    return body.isEmpty ? sentence.substring(0, maxChars - 1) : '$body.';
  }
}
