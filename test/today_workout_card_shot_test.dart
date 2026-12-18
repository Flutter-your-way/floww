import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/core/home/widgets/today_workout_card.dart';

import 'support/test_app.dart';

const _shotKey = ValueKey('shot');

Future<void> _loadFonts() async {
  for (final entry in const {
    'HankenGrotesk': 'assets/fonts/HankenGrotesk-VariableFont_wght.ttf',
    'PlusJakartaSans': 'assets/fonts/PlusJakartaSans-VariableFont_wght.ttf',
    'Unbounded': 'assets/fonts/Unbounded-VariableFont_wght.ttf',
    'MaterialIcons':
        '/opt/homebrew/share/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  }.entries) {
    final loader = FontLoader(entry.key)
      ..addFont(
        Future.value(File(entry.value).readAsBytesSync().buffer.asByteData()),
      );
    await loader.load();
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  expect(find.byType(RepaintBoundary), findsWidgets, reason: name);
  expect(tester.takeException(), isNull, reason: name);
}

Future<void> _pump(WidgetTester tester, Widget card) async {
  tester.view.physicalSize = const Size(393, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    TestApp(
      mode: AppThemeMode.flow,
      home: RepaintBoundary(
        key: _shotKey,
        child: ColoredBox(
          color: const Color(0xFF0A0A0A),
          child: Padding(padding: const EdgeInsets.all(16), child: card),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('today workout card completed shot', (tester) async {
    await _pump(
      tester,
      const Align(
        alignment: Alignment.topCenter,
        child: TodayWorkoutCard(
          completed: CompletedWorkout(
            sessionId: 'session-1',
            title: 'Shoulders & Core',
            completedLabel: 'Completed at 7:42 AM',
            stats: [
              CompletedWorkoutStat(label: 'Duration', value: '45', unit: 'min'),
              CompletedWorkoutStat(label: 'Sets', value: '18', unit: 'total'),
              CompletedWorkoutStat(
                label: 'Calories',
                value: '1,240',
                unit: 'kcal',
              ),
            ],
            highlights: [
              '+40 Flow points earned',
              '2 personal records',
              'Muscle Hypertrophy Program · Week 1',
            ],
          ),
        ),
      ),
    );
    await _shot(tester, 'today_workout_completed');

    expect(tester.takeException(), isNull);
  });

  for (final (name, title, count, width, visible) in const [
    ('one line title', 'Lower Body A', 6, 408.0, 2),
    ('two line title', 'Shoulders & Core Strength', 6, 361.0, 1),
    ('single exercise', 'Lower Body A', 1, 361.0, 1),
    ('no exercises', 'Lower Body A', 0, 361.0, 0),
  ]) {
    testWidgets('completed recap fills the card: $name', (tester) async {
      await _pump(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxWidth: width,
            child: TodayWorkoutCard(
              completed: CompletedWorkout(
                sessionId: 'session-1',
                title: title,
                completedLabel: 'Completed at 7:04 PM',
                stats: const [
                  CompletedWorkoutStat(
                    label: 'Duration',
                    value: '48',
                    unit: 'min',
                  ),
                  CompletedWorkoutStat(
                    label: 'Sets',
                    value: '22',
                    unit: 'total',
                  ),
                  CompletedWorkoutStat(
                    label: 'Calories',
                    value: '299',
                    unit: 'kcal',
                  ),
                ],
                highlights: const ['+40 FLOWW points earned'],
                exercises: [
                  for (var i = 0; i < count; i++)
                    CompletedWorkoutExercise(
                      name: 'Barbell Back Squat $i',
                      setsLabel: '4 sets',
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await _shot(tester, name);

      expect(find.text('4 sets'), findsNWidgets(visible));
      expect(
        find.text('+${count - visible} more'),
        count > visible ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('+40 FLOWW points earned'),
        count <= 1 ? findsOneWidget : findsNothing,
      );
      if (Platform.environment['SHOT_DIR'] case final dir?) {
        await expectLater(
          find.byKey(_shotKey),
          matchesGoldenFile('$dir/${name.replaceAll(' ', '_')}.png'),
        );
      }
    });
  }

  testWidgets('completed recap does not overflow with large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(
      tester,
      const Align(
        alignment: Alignment.topCenter,
        child: TodayWorkoutCard(
          completed: CompletedWorkout(
            sessionId: 'session-1',
            title: 'Shoulders & Core',
            completedLabel: 'Completed at 7:04 PM',
            stats: [
              CompletedWorkoutStat(label: 'Duration', value: '48', unit: 'min'),
            ],
            highlights: [],
            exercises: [
              CompletedWorkoutExercise(name: 'Squat', setsLabel: '4 sets'),
              CompletedWorkoutExercise(name: 'Lunge', setsLabel: '3 sets'),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('today workout card planned shot', (tester) async {
    await _pump(
      tester,
      const Align(
        alignment: Alignment.topCenter,
        child: TodayWorkoutCard(
          workout: WorkoutRecommendation(
            title: 'Shoulders & Core',
            durationLabel: '45m',
            intensityLabel: 'Moderate Intensity',
            reasons: [
              'Trained earlier today',
              'Muscle Hypertrophy Program · Week 1',
            ],
          ),
        ),
      ),
    );
    await _shot(tester, 'today_workout_planned');

    expect(tester.takeException(), isNull);
  });
}
