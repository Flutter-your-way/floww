import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/flow_mode/widgets/flow_mode_toast.dart';

import '../support/test_app.dart';

const _shotKey = ValueKey('shot');
const _shotDir = String.fromEnvironment('SHOT_DIR');

Future<void> _loadFonts() async {
  for (final entry in const {
    'HankenGrotesk': 'assets/fonts/HankenGrotesk-VariableFont_wght.ttf',
    'PlusJakartaSans': 'assets/fonts/PlusJakartaSans-VariableFont_wght.ttf',
  }.entries) {
    final loader = FontLoader(entry.key)
      ..addFont(
        Future.value(File(entry.value).readAsBytesSync().buffer.asByteData()),
      );
    await loader.load();
  }
}

Future<void> _save(WidgetTester tester, String name) async {
  expect(tester.takeException(), isNull, reason: name);
  if (_shotDir.isEmpty) return;
  final boundary =
      tester.renderObject(find.byKey(_shotKey)) as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_shotDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Widget _frame(Widget child) => RepaintBoundary(
  key: _shotKey,
  child: ColoredBox(
    color: const Color(0xFF0A0A0A),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

Future<void> _frames(WidgetTester tester, Duration total) async {
  const step = Duration(milliseconds: 50);
  for (var elapsed = Duration.zero; elapsed < total; elapsed += step) {
    await tester.pump(step);
  }
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('haptic_feedback'),
          (call) async => false,
        );
  });

  for (final mode in [AppThemeMode.steady, AppThemeMode.restore]) {
    testWidgets('mode toast renders for ${mode.name}', (tester) async {
      tester.view.physicalSize = const Size(393, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var completed = false;
      await tester.pumpWidget(
        TestApp(
          mode: mode,
          home: _frame(
            FlowModeToast(
              mode: mode,
              message:
                  "Oh no, you didn't get your sleep in, so I'm switching you "
                  'to Restore mode. Gentle day today.',
              onCompleted: () => completed = true,
            ),
          ),
        ),
      );
      await _frames(tester, const Duration(seconds: 2));
      await _save(tester, 'mode_toast_${mode.name}');
      await _frames(tester, const Duration(seconds: 2));
      expect(completed, isTrue);
    });
  }
}
