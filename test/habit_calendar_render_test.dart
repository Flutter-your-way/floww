import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/entities/habit_day_log_entity.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_definition.dart';
import 'package:floww/core/habits/view_models/habit_calendar_view_model.dart';
import 'package:floww/core/habits/views/habit_calendar_view.dart';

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

  testWidgets('habit calendar renders and moves between periods', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 1800 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    final today = AppDateUtils.dateOnly(now);
    final service = FakeHabitService(
      habits: [
        HabitDefinition(
          id: 'meditation',
          title: 'Meditation',
          target: 10,
          metric: HabitMetric.minutes,
          icon: HabitIconKind.meditation,
          createdAt: AppDateUtils.addDays(today, -45),
          sortOrder: 0,
        ),
      ],
      days: [
        HabitDayLog(
          date: today,
          entries: const [
            HabitLogEntry(
              id: 'meditation',
              title: 'Meditation',
              value: 10,
              target: 10,
              metric: 'minutes',
            ),
          ],
        ),
      ],
    );
    addTearDown(service.dispose);

    final viewModel = HabitCalendarViewModel(service, now);
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(
      TestApp(
        mode: AppThemeMode.flow,
        home: ChangeNotifierProvider.value(
          value: viewModel,
          child: const HabitCalendarView(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Habit Calendar'), findsOneWidget);
    expect(find.text('Habit Progress'), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Year'), findsOneWidget);
    expect(find.text(AppDateUtils.monthYear(now)), findsOneWidget);
    expect(find.text('Best Streak'), findsOneWidget);
    expect(find.text('Habit Streaks'), findsOneWidget);
    expect(viewModel.canGoNext, isFalse);

    viewModel.goPrevious();
    await settle(tester);

    expect(
      find.text(AppDateUtils.monthYear(DateTime(now.year, now.month - 1))),
      findsOneWidget,
    );
    expect(viewModel.canGoNext, isTrue);

    await tester.tap(find.text('Year'));
    await settle(tester);

    expect(find.text('${now.year}'), findsOneWidget);
    expect(viewModel.calendar.months.length, 12);
    expect(tester.takeException(), isNull);
  });
}
