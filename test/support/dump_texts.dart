import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void dumpTexts(String tag) {
  final texts = <String>{};
  for (final e in find.byType(RichText).evaluate()) {
    final t = (e.widget as RichText).text.toPlainText().trim();
    if (t.isNotEmpty) texts.add(t.replaceAll('\n', ' '));
  }
  debugPrint('QA_TEXTS $tag ${texts.join(' | ')}');
}
