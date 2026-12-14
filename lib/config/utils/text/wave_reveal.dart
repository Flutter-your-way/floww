import 'package:floww/config/constants/app_motion.dart';

class WaveReveal {
  const WaveReveal._();

  static const String chunkSeparator = '\n\n';
  static const int _chunkLength = 170;
  static const int _chunkSentences = 2;

  static final RegExp _token = RegExp(r'\S+\s*');
  static final RegExp _paragraph = RegExp(r'\n\s*\n');
  static final RegExp _sentenceBreak = RegExp(r'(?<=[.!?]["”’)]?)\s+');
  static final RegExp _listLine = RegExp(r'^\s*[-•]\s', multiLine: true);

  static List<String> tokensOf(String text) => [
    for (final match in _token.allMatches(text.trimLeft())) match.group(0)!,
  ];

  static List<String> chunksOf(String text) {
    final chunks = <String>[];
    for (final paragraph in text.split(_paragraph)) {
      final trimmed = paragraph.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.length <= _chunkLength || _listLine.hasMatch(trimmed)) {
        chunks.add(trimmed);
        continue;
      }
      chunks.addAll(_sentenceChunksOf(trimmed));
    }
    return chunks.isEmpty ? [text.trim()] : chunks;
  }

  static List<String> _sentenceChunksOf(String paragraph) {
    final chunks = <String>[];
    var current = <String>[];
    var length = 0;
    for (final sentence in paragraph.split(_sentenceBreak)) {
      final fits =
          current.length < _chunkSentences &&
          length + sentence.length <= _chunkLength;
      if (current.isNotEmpty && !fits) {
        chunks.add(current.join(' '));
        current = [];
        length = 0;
      }
      current.add(sentence);
      length += sentence.length + 1;
    }
    if (current.isNotEmpty) chunks.add(current.join(' '));
    return chunks;
  }

  static Duration durationFor(
    String text, {
    Duration perWord = AppMotion.waveRevealPerWord,
  }) {
    final steps = tokensOf(text).length + AppMotion.waveRevealFadeWords;
    final duration = perWord * steps;
    if (duration < AppMotion.waveRevealMin) return AppMotion.waveRevealMin;
    if (duration > AppMotion.waveRevealMax) return AppMotion.waveRevealMax;
    return duration;
  }

  static Duration durationForChunks(List<String> chunks) {
    var total = Duration.zero;
    for (final chunk in chunks) {
      total += durationFor(chunk);
    }
    if (chunks.length > 1) {
      total += AppMotion.waveChunkGap * (chunks.length - 1);
    }
    return total;
  }
}
