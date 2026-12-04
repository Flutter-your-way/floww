import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/data/onboarding_wave_lines.dart';
import 'package:floww/core/onboarding/models/onboarding_models.dart';
import 'package:floww/core/onboarding/providers/onboarding_provider.dart';
import 'package:floww/core/onboarding/views/onboarding_question_view.dart';
import 'package:floww/core/onboarding/widgets/onboarding_wave_hover.dart';

import '../support/test_app.dart';

const _shotKey = ValueKey('shot');
const _shotDir = String.fromEnvironment('SHOT_DIR');

const Map<String, dynamic> _everyType = {
  'create_plan': 'Yes',
  'training_type': ['Gym', 'Calisthenics', 'Yoga'],
};

Iterable<OnboardingQuestion> _answerable() sync* {
  for (final phase in OnboardingData.activePhasesFor(_everyType)) {
    for (final question in phase.questions) {
      if (question.inputType == InputType.multiQuestion) {
        yield* question.subQuestions ?? const [];
      } else if (question.inputType != InputType.loading &&
          question.inputType != InputType.summary) {
        yield question;
      }
    }
  }
}

List<dynamic> _samplesFor(OnboardingQuestion question) =>
    switch (question.inputType) {
      InputType.text => ['Alex Morgan'],
      InputType.datePicker => [
        DateTime(1980),
        DateTime(1995),
        DateTime(2009),
      ],
      InputType.timePicker => [DateTime(2026, 1, 1, 7)],
      InputType.numberSlider || InputType.inlineSlider => [0.0, 8.0, 12000.0],
      InputType.yesNo => ['Yes', 'No'],
      InputType.multiSelect || InputType.multiSelectPill => [
        for (final option in question.options ?? const <QuestionOption>[])
          [option.title],
        [for (final option in question.options!.take(3)) option.title],
      ],
      _ => [
        for (final option in question.options ?? const <QuestionOption>[])
          option.title,
      ],
    };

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

  test('every onboarding answer gets a WAVE reaction', () {
    final missing = <String>[];
    for (final question in _answerable()) {
      for (final sample in _samplesFor(question)) {
        final answers = <String, dynamic>{
          'weight': 78.0,
          'sleep_time': DateTime(2026, 1, 1, 23),
          question.id: sample,
        };
        final line = OnboardingWaveLines.lineFor(question, answers);
        if (line == null || line.trim().isEmpty) {
          missing.add('${question.id} = $sample');
        }
      }
    }
    expect(missing, isEmpty);
  });

  test('reactions stay short enough for the bubble', () {
    for (final question in _answerable()) {
      for (final sample in _samplesFor(question)) {
        final line = OnboardingWaveLines.lineFor(question, {
          'weight': 78.0,
          question.id: sample,
        });
        if (line == null) continue;
        expect(line.length, lessThanOrEqualTo(110), reason: line);
      }
    }
  });

  test('sensitive answers get a respectful reaction', () {
    final health = _answerable().firstWhere(
      (q) => q.id == 'health_conditions',
    );
    final line = OnboardingWaveLines.lineFor(health, {
      'health_conditions': ['Diabetes'],
    });
    expect(line, contains('keep that in mind'));
  });

  testWidgets('slider defaults stay quiet, real answers react, Continue clears', (
    tester,
  ) async {
    final provider = OnboardingProvider();
    addTearDown(provider.dispose);
    final wave = provider.wave;

    provider.setAnswer('name', 'Alex');
    expect(wave.isThinking, isTrue);
    await tester.pump(AppMotion.onboardingReactSettle);
    expect(wave.line, contains('Alex'));
    expect(wave.turn, 1);

    provider.setAnswer('other_page_answer', 'x');
    expect(wave.line, contains('Alex'));

    await provider.nextQuestion(PageController());
    expect(wave.line, isNull);
    expect(wave.isThinking, isFalse);

    provider.setAnswer('dob', DateTime(DateTime.now().year - 25));
    await tester.pump(AppMotion.onboardingReactSettle);
    expect(wave.line, contains('twenties'));
    await tester.pump(AppMotion.onboardingReactHold * 3);
    expect(wave.line, isNull);
  });

  testWidgets('hovering orb and glass reply render on the real screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const TestApp(
        mode: AppThemeMode.flow,
        home: RepaintBoundary(key: _shotKey, child: OnboardingQuestionView()),
      ),
    );
    await _frames(tester, const Duration(seconds: 2));
    expect(find.byType(OnboardingWaveFloat), findsOneWidget);
    await _save(tester, 'onboarding_wave_idle');

    await tester.enterText(find.byType(TextFormField), 'Alex');
    await _frames(tester, const Duration(milliseconds: 3200));
    expect(find.byType(OnboardingWaveBubble), findsOneWidget);
    expect(find.textContaining('Alex', findRichText: true), findsWidgets);
    await _save(tester, 'onboarding_wave_reply');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  });
}
