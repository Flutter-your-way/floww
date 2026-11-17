import 'package:flutter_test/flutter_test.dart';

Future<void> settle(
  WidgetTester tester, [
  Duration duration = const Duration(milliseconds: 900),
]) async {
  const frame = Duration(milliseconds: 16);
  var elapsed = Duration.zero;
  while (elapsed < duration) {
    await tester.pump(frame);
    elapsed += frame;
  }
}
