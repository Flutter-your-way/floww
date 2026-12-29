import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/entities/habit_day_log_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_definition.dart';
import 'package:floww/core/habits/models/habit_period.dart';
import 'package:floww/core/habits/view_models/habit_details_view_model.dart';
import 'package:floww/core/habits/views/habit_details_view.dart';

import 'fakes/fake_habit_service.dart';

import 'support/settle.dart';
import 'support/test_app.dart';

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(
      File(path).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont(
      'HankenGrotesk',
      'assets/fonts/HankenGrotesk-VariableFont_wght.ttf',
    );
    await _loadFont(
      'PlusJakartaSans',
      'assets/fonts/PlusJakartaSans-VariableFont_wght.ttf',
    );
  });

  final today = AppDateUtils.dateOnly(DateTime.now());

  HabitDefinition workoutHabit() => HabitDefinition(
    id: 'workout_training',
    title: 'Workout Training',
    target: 45,
    metric: HabitMetric.minutes,
    icon: HabitIconKind.dumbbell,
    createdAt: AppDateUtils.addDays(today, -10),
    sortOrder: 0,
    description: 'At least 45 min workout',
    about: 'Regular training promotes your strength.',
  );

  List<HabitDayLog> completedDays(int count) => [
    for (var index = 0; index < count; index++)
      HabitDayLog(
        date: AppDateUtils.addDays(today, -index),
        entries: const [
          HabitLogEntry(
            id: 'workout_training',
            title: 'Workout Training',
            value: 45,
            target: 45,
            metric: 'minutes',
          ),
        ],
      ),
  ];

  Future<HabitDetailsViewModel> pumpDetails(
    WidgetTester tester, {
    FakeHabitService? service,
  }) async {
    tester.view.physicalSize = const Size(390 * 3, 2200 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final habitService =
        service ??
        FakeHabitService(habits: [workoutHabit()], days: completedDays(3));
    addTearDown(habitService.dispose);

    final viewModel = HabitDetailsViewModel(habitService, 'workout_training');
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(
      TestApp(
        mode: AppThemeMode.flow,
        home: ChangeNotifierProvider.value(
          value: viewModel,
          child: const HabitDetailsView(),
        ),
      ),
    );
    await tester.pump();
    return viewModel;
  }

  testWidgets('habit details renders the habit, stats and progress', (
    tester,
  ) async {
    final viewModel = await pumpDetails(tester);

    expect(find.text('Habit Details'), findsOneWidget);
    expect(find.text('Workout Training'), findsOneWidget);
    expect(find.textContaining('At least 45 min workout'), findsOneWidget);
    expect(find.text('Current Streak'), findsOneWidget);
    expect(find.text('Longest Streak'), findsOneWidget);
    expect(find.text('Weekly Average'), findsOneWidget);
    expect(find.text('Total Completions'), findsOneWidget);
    expect(find.text('Habit Progress'), findsOneWidget);
    expect(find.text('Consistency'), findsNothing);
    expect(find.text('This Month'), findsNothing);
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Year'), findsOneWidget);
    expect(find.text(AppDateUtils.monthYear(today)), findsOneWidget);
    expect(find.text('Completed 3'), findsOneWidget);
    expect(find.text('About This Habit'), findsOneWidget);

    expect(viewModel.stats.length, 4);
    expect(viewModel.stats.first.value, '3');
    expect(viewModel.stats[3].value, '3');
  });

  testWidgets('habit details switches the progress period', (tester) async {
    final viewModel = await pumpDetails(tester);

    expect(viewModel.period, HabitPeriod.month);

    await tester.tap(find.text('Week'));
    await settle(tester);

    expect(viewModel.period, HabitPeriod.week);
    expect(viewModel.calendar.days.length, DateTime.daysPerWeek);
    expect(viewModel.calendar.months, isEmpty);

    await tester.tap(find.text('Year'));
    await settle(tester);

    expect(viewModel.period, HabitPeriod.year);
    expect(viewModel.calendar.months.length, 12);
    expect(find.text('${today.year}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a dot shows that day', (tester) async {
    final viewModel = await pumpDetails(tester);

    await tester.tap(find.text('Week'));
    await settle(tester);

    final todayDot = find.text('${today.day}').last;
    await tester.ensureVisible(todayDot);
    await tester.pump();
    await tester.tap(todayDot);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('TODAY'), findsOneWidget);
    expect(find.text('45 / 45 min'), findsOneWidget);
    expect(viewModel.period, HabitPeriod.week);
  });

  testWidgets('edit habit sheet saves the updated habit', (tester) async {
    final viewModel = await pumpDetails(tester);

    await tester.tap(find.text('Edit'));
    await settle(tester);

    expect(find.text('Edit Habit'), findsOneWidget);
    expect(find.text('Icon'), findsOneWidget);
    expect(find.text('Color'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Training');
    await tester.tap(find.bySemanticsLabel('Heart'));
    await tester.tap(find.bySemanticsLabel('Teal'));
    await settle(tester);

    await tester.tap(find.text('Save Changes'));
    await settle(tester);

    expect(viewModel.habitTitle, 'Training');
    expect(viewModel.habitIcon, HabitIconKind.heart);
    expect(viewModel.habitColor, HabitColorKind.teal);
    expect(find.text('Training'), findsOneWidget);
  });

  testWidgets('log progress sheet writes today\'s value', (tester) async {
    final service = FakeHabitService(habits: [workoutHabit()]);
    final viewModel = await pumpDetails(tester, service: service);

    expect(viewModel.stats.first.value, '0');

    await tester.tap(find.text('Log Progress'));
    await settle(tester);

    expect(find.text('Record what you have done today'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '20');
    await settle(tester);

    await tester.tap(find.text('Save Progress'));
    await settle(tester);

    expect(service.savedDays.last.entryOf('workout_training')?.value, 20);
    expect(viewModel.todayProgressLabel, '20 / 45 min');
  });
}
