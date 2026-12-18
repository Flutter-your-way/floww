import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/text/wave_reveal.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/data/onboarding_wave_lines.dart';
import 'package:floww/core/onboarding/data/onboarding_wave_openers.dart';
import 'package:floww/core/onboarding/models/onboarding_models.dart';
import 'package:floww/core/onboarding/providers/onboarding_provider.dart';
import 'package:floww/core/onboarding/providers/onboarding_wave_provider.dart';
import 'package:floww/core/onboarding/models/onboarding_wave_request.dart';
import 'package:floww/core/onboarding/views/onboarding_question_view.dart';
import 'package:floww/core/onboarding/widgets/onboarding_intro_screen.dart';
import 'package:floww/core/onboarding/widgets/onboarding_question_renderer.dart';
import 'package:floww/core/safety/models/health_screening.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/wave/wave_hover_orb.dart';
import 'package:floww/config/widgets/wave/wave_speech_bubble.dart';
import 'package:floww/core/onboarding/widgets/onboarding_wave_hover.dart';

import '../support/test_app.dart';

const _shotKey = ValueKey('shot');
const _shotDir = String.fromEnvironment('SHOT_DIR');

const List<Map<String, dynamic>> _everyType = [
  {
    'training_type': 'Gym',
    'primary_goal': 'Lose Fat',
    'training_history': '3+ years',
    'sport': 'Football',
    'injuries': ['Knee'],
  },
  {'training_type': 'Calisthenics'},
  {'training_type': 'Yoga'},
];

Iterable<OnboardingQuestion> _answerable() sync* {
  final seen = <String>{};
  for (final answers in _everyType) {
    for (final phase in OnboardingData.activePhasesFor(answers)) {
      for (final question in phase.questions) {
        final items = question.inputType == InputType.multiQuestion
            ? question.subQuestions ?? const <OnboardingQuestion>[]
            : [question];
        for (final item in items) {
          if (item.inputType == InputType.loading ||
              item.inputType == InputType.summary ||
              !seen.add(item.id)) {
            continue;
          }
          yield item;
        }
      }
    }
  }
}

List<dynamic> _samplesFor(OnboardingQuestion question) =>
    switch (question.inputType) {
      InputType.text => ['Alex Morgan'],
      InputType.datePicker => [DateTime(1980), DateTime(1995), DateTime(2004)],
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
        final quietNo =
            (HealthScreening.partAIds.contains(question.id) &&
                sample == HealthScreening.no) ||
            OnboardingWaveLines.silentIds.contains(question.id) ||
            (question.id == 'sport' && sample == 'No') ||
            (question.id == 'secondary_type' && sample == 'None');
        if (quietNo) {
          expect(line, isNull, reason: question.id);
          continue;
        }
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

  test('zero push-ups never reads as strength', () {
    final pushups = _answerable().firstWhere(
      (q) => q.id == OnboardingData.gymPushupsId,
    );
    for (var i = 0; i < 20; i++) {
      final line = OnboardingWaveLines.lineFor(pushups, {
        OnboardingData.gymPushupsId: 0.0,
      })!;
      expect(line.toLowerCase(), isNot(contains('signal')));
      expect(line.toLowerCase(), isNot(contains('strong')));
    }
    final zero = OnboardingWaveLines.readFor(pushups, {
      OnboardingData.gymPushupsId: 0.0,
    })!;
    expect(zero, contains('Never call it strong'));
    final high = OnboardingWaveLines.readFor(pushups, {
      OnboardingData.gymPushupsId: 50.0,
    })!;
    expect(high, contains('strong pushing strength'));
    final female = OnboardingWaveLines.readFor(pushups, {
      'biological_sex': 'Female',
      OnboardingData.gymPushupsId: 20.0,
    })!;
    expect(female, contains('strong pushing strength'));
  });

  test('lift reps without any lift weight say nothing about strength', () {
    const reps = OnboardingQuestion(
      id: OnboardingData.liftRepsId,
      title: 'Reps in those sets',
      inputType: InputType.inlineSlider,
    );
    final empty = {OnboardingData.liftRepsId: 3.0, 'lift_squat': 0.0};
    expect(OnboardingWaveLines.lineFor(reps, empty), contains('No lifts'));
    expect(OnboardingWaveLines.readFor(reps, empty), contains('no lift'));
    final lifted = {OnboardingData.liftRepsId: 3.0, 'lift_squat': 100.0};
    expect(OnboardingWaveLines.lineFor(reps, lifted), contains('3'));
  });

  test('imperial users hear pounds and fluid ounces', () {
    const target = OnboardingQuestion(
      id: OnboardingData.targetWeightId,
      title: 'Target weight',
      inputType: InputType.numberSlider,
      suffixText: 'kg',
    );
    const water = OnboardingQuestion(
      id: 'water_target',
      title: 'Water',
      inputType: InputType.numberSlider,
    );
    const imperial = {'unit_system': 'Imperial', 'weight': 80.0};
    final lose = OnboardingWaveLines.lineFor(target, {
      ...imperial,
      OnboardingData.targetWeightId: 70.0,
    })!;
    expect(lose, startsWith('22 lb'));
    expect(
      OnboardingWaveLines.answerText(target, {
        ...imperial,
        OnboardingData.targetWeightId: 70.0,
      }),
      '154 lb',
    );
    final oz = OnboardingWaveLines.lineFor(water, {
      ...imperial,
      'water_target': 2.0,
    })!;
    expect(oz, startsWith('68 fl oz'));
    final liters = OnboardingWaveLines.lineFor(water, {'water_target': 2.0})!;
    expect(liters, startsWith('2 liters'));
  });

  test('replies never show internal percentages or leg talk for swimmers', () {
    const recent = OnboardingQuestion(
      id: OnboardingData.recentTrainingId,
      title: 'Recent training',
      inputType: InputType.singleSelect,
    );
    const sport = OnboardingQuestion(
      id: 'sport',
      title: 'Sport',
      inputType: InputType.singleSelect,
    );
    for (var i = 0; i < 30; i++) {
      for (final band in OnboardingData.recentTrainingBands) {
        final line = OnboardingWaveLines.lineFor(recent, {
          OnboardingData.recentTrainingId: band,
        })!;
        expect(line, isNot(contains('%')));
      }
      for (final value in ['Swimming', 'Other']) {
        final line = OnboardingWaveLines.lineFor(sport, {'sport': value})!;
        expect(line, isNot(contains('legs')));
        expect(line, isNot(contains('Other')));
      }
    }
  });

  test('a short sleep target gets a gentle nudge', () {
    const sleep = OnboardingQuestion(
      id: 'sleep_target',
      title: 'Sleep',
      inputType: InputType.numberSlider,
    );
    for (var i = 0; i < 20; i++) {
      final line = OnboardingWaveLines.lineFor(sleep, {'sleep_target': 5.0})!;
      expect(line, isNot(contains('protect')));
      expect(line, anyOf(contains('more'), contains('nudge')));
    }
    expect(
      OnboardingWaveLines.readFor(sleep, {'sleep_target': 5.0}),
      contains('encourage'),
    );
  });

  test('sensitive answers get a respectful reaction', () {
    final health = OnboardingData.conditionsQuestion;
    final line = OnboardingWaveLines.lineFor(health, {
      'health_conditions': ['Diabetes'],
    });
    expect(line, contains('moderate'));
  });

  test(
    'a minor gets no age reaction and health answers never reach the AI',
    () {
      final dob = _answerable().firstWhere((q) => q.id == 'dob');
      expect(OnboardingWaveLines.lineFor(dob, {'dob': DateTime(2015)}), isNull);
      for (final id in [...HealthScreening.partAIds, 'dob', 'cal_health']) {
        expect(OnboardingWaveLines.isScriptedOnly(id), isTrue, reason: id);
      }
    },
  );

  test('WAVE uses the name and never repeats an opener back to back', () {
    final openers = OnboardingWaveOpeners();
    const answers = {'name': 'Alex Morgan'};
    final seen = <String>{};
    String? last;
    var named = 0;
    for (var i = 0; i < 40; i++) {
      final line = openers.decorate('Base line.', 'primary_goal', answers);
      seen.add(line);
      if (line.contains('Alex')) named++;
      expect(line, isNot(equals(last)));
      if (line != 'Base line.') last = line;
    }
    expect(named, greaterThan(15));
    expect(seen.length, greaterThan(6));
    final gentle = openers.decorate('Noted.', 'health_conditions', answers);
    expect(gentle, isNot(contains('Haha')));
    expect(gentle, contains('Alex'));
  });

  OnboardingQuestion goal() =>
      _answerable().firstWhere((q) => q.id == 'primary_goal');

  testWidgets('reply is prepared on answer and shows the moment WAVE reacts', (
    tester,
  ) async {
    OnboardingWaveRequest? sent;
    var calls = 0;
    final wave = OnboardingWaveProvider(
      aiReply: (request) async {
        calls++;
        sent = request;
        return 'AI says hi';
      },
    );
    addTearDown(wave.dispose);
    final answers = {'name': 'Alex Morgan', 'primary_goal': 'Gain Muscle'};
    wave.answered(goal(), 'primary_goal', null, answers);
    expect(wave.isThinking, isFalse);
    expect(wave.line, isNull);
    await tester.pump(AppMotion.onboardingReactTap);
    await tester.pump();
    expect(calls, 1);
    expect(wave.line, isNull);

    wave.react(goal(), answers);
    expect(wave.isThinking, isFalse);
    expect(wave.line, 'AI says hi');
    expect(calls, 1);
    expect(sent!.answer, 'Gain Muscle');
    expect(sent!.name, 'Alex');
    expect(sent!.draft, isNotEmpty);
    await tester.pump(OnboardingWaveProvider.readTimeFor('AI says hi'));
    expect(wave.line, isNull);
    expect(wave.isAsking, isTrue);
  });

  testWidgets('skip clears a shown reply at once', (tester) async {
    final wave = OnboardingWaveProvider(aiReply: (_) async => 'AI says hi');
    addTearDown(wave.dispose);
    final answers = {'name': 'Alex', 'primary_goal': 'Gain Muscle'};
    wave.answered(goal(), 'primary_goal', null, answers);
    await tester.pump(AppMotion.onboardingReactTap);
    await tester.pump();
    wave.react(goal(), answers);
    expect(wave.line, 'AI says hi');
    expect(wave.isHolding, isTrue);
    wave.skip();
    expect(wave.line, isNull);
    expect(wave.isHolding, isFalse);
    expect(wave.isAsking, isTrue);
    await tester.pump(OnboardingWaveProvider.readTimeFor('AI says hi'));
    expect(wave.line, isNull);
  });

  test('a reply never holds the screen longer than the cap', () {
    final long = List.filled(60, 'word').join(' ');
    final reveal = WaveReveal.durationFor(
      long,
      perWord: AppMotion.onboardingRevealPerWord,
    );
    expect(
      OnboardingWaveProvider.readTimeFor(long) - reveal,
      AppMotion.onboardingReadMax,
    );
  });

  testWidgets('a changed answer prepares a fresh reply', (tester) async {
    final seen = <String>[];
    final wave = OnboardingWaveProvider(
      aiReply: (request) async {
        seen.add(request.answer);
        return 'Reply to ${request.answer}';
      },
    );
    addTearDown(wave.dispose);
    final answers = <String, dynamic>{'primary_goal': 'Lose Fat'};
    wave.answered(goal(), 'primary_goal', null, answers);
    await tester.pump(AppMotion.onboardingReactTap);
    answers['primary_goal'] = 'Maintain';
    wave.answered(goal(), 'primary_goal', 'Lose Fat', answers);
    await tester.pump(AppMotion.onboardingReactTap);
    await tester.pump();
    wave.react(goal(), answers);
    expect(wave.line, 'Reply to Maintain');
    expect(seen, ['Lose Fat', 'Maintain']);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('Continue before the reply is ready waits, then shows it', (
    tester,
  ) async {
    final wave = OnboardingWaveProvider(
      aiReply: (_) =>
          Future.delayed(const Duration(milliseconds: 800), () => 'Late hi'),
    );
    addTearDown(wave.dispose);
    final answers = {'primary_goal': 'Lose Fat'};
    wave.answered(goal(), 'primary_goal', null, answers);
    wave.react(goal(), answers);
    expect(wave.isThinking, isTrue);
    expect(wave.line, isNull);
    await tester.pump(const Duration(milliseconds: 800));
    expect(wave.line, 'Late hi');
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('scripted reply is used when AI fails or is slow', (
    tester,
  ) async {
    final failing = OnboardingWaveProvider(aiReply: (_) async => null);
    addTearDown(failing.dispose);
    failing.react(goal(), {'primary_goal': 'Lose Fat'});
    await tester.pump();
    expect(failing.line, isNotNull);
    await tester.pump(const Duration(seconds: 10));

    final slow = OnboardingWaveProvider(
      aiReply: (_) => Future.delayed(const Duration(seconds: 30), () => 'late'),
    );
    addTearDown(slow.dispose);
    slow.react(goal(), {'primary_goal': 'Maintain'});
    await tester.pump(AppMotion.onboardingAiBudget);
    await tester.pump();
    expect(slow.line, isNot('late'));
    expect(slow.line, isNotNull);
    await tester.pump(const Duration(seconds: 30));
  });

  OnboardingQuestion screen(Map<String, dynamic> answers, String id) =>
      OnboardingData.activePhasesFor(
        answers,
      ).expand((phase) => phase.questions).firstWhere((q) => q.id == id);

  testWidgets('a multi-slider screen gets one reply for the whole screen', (
    tester,
  ) async {
    const gym = {'training_type': 'Gym', 'training_history': '3+ years'};
    final lifts = screen(gym, OnboardingData.gymLiftsGroupId);
    final requests = <OnboardingWaveRequest>[];
    final wave = OnboardingWaveProvider(
      aiReply: (request) async {
        requests.add(request);
        return null;
      },
    );
    addTearDown(wave.dispose);
    final answers = {
      ...gym,
      'lift_squat': 100.0,
      'lift_bench': 70.0,
      OnboardingData.liftRepsId: 5.0,
    };
    wave.answered(lifts, OnboardingData.liftRepsId, 3.0, answers);
    wave.react(lifts, answers);
    await tester.pump();
    expect(wave.line, contains('Squat 100 kg and bench press 70 kg'));
    expect(requests.single.question, lifts.title);
    expect(
      requests.single.answer,
      'squat 100 kg and bench press 70 kg, for sets of 5',
    );
    expect(requests.single.read, contains('warm-ups'));
    await tester.pump(const Duration(seconds: 30));

    final empty = OnboardingWaveLines.lineFor(lifts, {
      'lift_squat': 0.0,
      OnboardingData.liftRepsId: 3.0,
    })!;
    expect(empty, contains('No lifts'));
    expect(empty, isNot(contains('3')));
    expect(OnboardingWaveLines.lineFor(lifts, const {}), isNull);
  });

  test('calisthenics counts read the whole screen, zeros stay gentle', () {
    final counts = screen(const {
      'training_type': 'Calisthenics',
    }, 'cal_counts');
    final subs = counts.subQuestions!;
    final mixed = OnboardingWaveLines.lineFor(counts, {
      subs[0].id: 20.0,
      subs[1].id: 0.0,
      subs[2].id: 5.0,
    })!;
    expect(mixed, contains('20 ${subs[0].title.toLowerCase()}'));
    expect(mixed, contains('no ${subs[1].title.toLowerCase()} yet'));
    final zeros = OnboardingWaveLines.lineFor(counts, {
      for (final sub in subs) sub.id: 0.0,
    })!;
    expect(zeros, contains('Zero'));
    expect(
      OnboardingWaveLines.readFor(counts, {subs[0].id: 0.0}),
      contains('never call it strong'),
    );
  });

  testWidgets('slider defaults and unanswered pages stay quiet', (
    tester,
  ) async {
    final wave = OnboardingWaveProvider(aiReply: (_) async => null);
    addTearDown(wave.dispose);
    final slider = _answerable().firstWhere(
      (q) => q.inputType == InputType.numberSlider,
    );
    wave.answered(slider, slider.id, null, {slider.id: 70.0});
    expect(wave.isListening, isFalse);
    wave.react(goal(), const {});
    expect(wave.isThinking, isFalse);
    expect(wave.isHolding, isFalse);
    expect(wave.isAsking, isTrue);
  });

  testWidgets(
    'Continue unlocks on answer and WAVE reacts on the next page first',
    (tester) async {
      final provider = OnboardingProvider(
        wave: OnboardingWaveProvider(aiReply: (_) async => null),
      );
      addTearDown(provider.dispose);
      final wave = provider.wave;
      final first = provider.currentQuestion.id;

      provider.setAnswer(first, 'Alex');
      expect(provider.canContinue, isTrue);
      expect(wave.isListening, isTrue);
      expect(wave.isThinking, isFalse);
      expect(wave.line, isNull);
      await tester.pump(AppMotion.onboardingReactSettle);
      expect(wave.isListening, isFalse);

      await provider.nextQuestion(PageController());
      expect(provider.currentQuestion.id, isNot(first));
      expect(wave.isThinking, isFalse);
      expect(wave.isAsking, isFalse);
      expect(provider.canContinue, isFalse);
      final line = wave.line!;
      expect(line, contains('Alex'));
      expect(wave.turn, 1);

      await tester.pump(OnboardingWaveProvider.readTimeFor(line));
      expect(wave.line, isNull);
      expect(wave.isHolding, isFalse);
      expect(wave.isAsking, isTrue);
    },
  );

  testWidgets('going back cancels the reaction', (tester) async {
    final provider = OnboardingProvider(
      wave: OnboardingWaveProvider(aiReply: (_) async => null),
    );
    addTearDown(provider.dispose);
    final wave = provider.wave;
    final controller = PageController();
    provider.setAnswer(provider.currentQuestion.id, 'Alex');
    await provider.nextQuestion(controller);
    expect(wave.isHolding, isTrue);
    provider.previousQuestion(controller);
    expect(wave.isHolding, isFalse);
    await tester.pump(const Duration(seconds: 10));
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
    expect(find.text(OnboardingIntroScreen.title), findsOneWidget);
    await _save(tester, 'onboarding_wave_intro');
    await tester.tap(
      find.widgetWithText(CustomButton, OnboardingIntroScreen.startLabel),
    );
    await _frames(tester, const Duration(milliseconds: 240));
    await _save(tester, 'onboarding_intro_slide');
    await _frames(tester, const Duration(seconds: 1));
    expect(find.byType(WaveHoverOrb), findsOneWidget);
    await _save(tester, 'onboarding_wave_idle');

    await tester.enterText(find.byType(TextFormField), 'Alex');
    await tester.pump();
    final button = find.widgetWithText(CustomButton, 'Continue');
    expect(tester.widget<CustomButton>(button).onPressed, isNotNull);
    await tester.tap(button);
    await _frames(
      tester,
      AppMotion.onboardingPageTurn + const Duration(milliseconds: 300),
    );
    expect(find.byType(OnboardingWaveBubble), findsOneWidget);
    expect(find.textContaining('Alex', findRichText: true), findsWidgets);
    await _save(tester, 'onboarding_wave_reply');
    await tester.tapAt(const Offset(200, 700));
    await tester.pump();
    expect(
      Provider.of<OnboardingProvider>(
        tester.element(find.byType(OnboardingWaveHover)),
        listen: false,
      ).wave.line,
      isNull,
    );
    await _frames(tester, const Duration(seconds: 7));
    expect(find.byType(WaveSpeechBubble), findsNothing);
    await _save(tester, 'onboarding_wave_next_question');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('options appear where they settle after the reply bubble', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const TestApp(mode: AppThemeMode.flow, home: OnboardingQuestionView()),
    );
    await _frames(tester, const Duration(seconds: 2));
    await tester.tap(
      find.widgetWithText(CustomButton, OnboardingIntroScreen.startLabel),
    );
    await _frames(tester, const Duration(seconds: 2));
    await tester.enterText(find.byType(TextFormField), 'Alex');
    await tester.pump();
    await tester.tap(find.widgetWithText(CustomButton, 'Continue'));
    final provider = Provider.of<OnboardingProvider>(
      tester.element(find.byType(OnboardingWaveHover)),
      listen: false,
    );
    final wave = provider.wave;
    await _frames(tester, AppMotion.onboardingPageTurn);
    expect(wave.line, isNotNull);
    expect(find.byType(WaveSpeechBubble), findsOneWidget);

    final currentId = provider.currentQuestion.id;
    final options = find.descendant(
      of: find.byWidgetPredicate(
        (widget) =>
            widget is OnboardingQuestionRenderer &&
            widget.question.id == currentId,
      ),
      matching: find.byType(SingleChildScrollView),
    );
    expect(options, findsOneWidget);
    final speakingTop = tester.getTopLeft(options).dy;

    while (wave.line != null) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var frame = 0; frame < 90; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.getTopLeft(options).dy, speakingTop);
    }
    expect(find.byType(WaveSpeechBubble), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  });
}
