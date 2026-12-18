import 'package:flutter_test/flutter_test.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:floww/core/home/services/daily_quote_service.dart';
import 'package:floww/core/workout/services/workout_plan_build_service.dart';
import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/habit_day_log_entity.dart';
import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/core/flow_score/models/flow_check_in.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/theme/theme_controller.dart';
import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/achievements/services/achievements_service.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_definition.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/home/providers/home_provider.dart';
import 'package:floww/core/home/services/home_service.dart';
import 'package:floww/core/home/services/home_snapshot_builder.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/water_log.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/profile/models/profile_account.dart';

import 'fakes/fake_home_service.dart';
import 'fakes/fake_nutrition_log_service.dart';

class _NoQuoteService implements DailyQuoteService {
  @override
  Future<DailyQuote?> today() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoPlanBuildService implements WorkoutPlanBuildService {
  @override
  Future<bool> renewIfEnded() async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final today = AppDateUtils.dateOnly(DateTime.now());

  DateTime todayAt(int hour) =>
      DateTime(today.year, today.month, today.day, hour);

  HabitDefinition habitDefinition({
    required String id,
    required String title,
    required double target,
    HabitMetric metric = HabitMetric.liters,
  }) => HabitDefinition(
    id: id,
    title: title,
    target: target,
    metric: metric,
    icon: HabitIconKind.water,
    createdAt: AppDateUtils.addDays(today, -7),
    sortOrder: 0,
  );

  HomeRecords recordsOf({
    ProfileAccount account = ProfileAccount.empty,
    HabitRecords habits = HabitRecords.empty,
    NutritionLogs nutrition = NutritionLogs.empty,
    List<DailyFlowEntry> flowHistory = const [],
  }) => HomeRecords(
    account: account,
    habits: habits,
    nutrition: nutrition,
    plan: null,
    sessions: const [],
    healthDays: const [],
    flowHistory: flowHistory,
  );

  HomeProvider providerOf(FakeHomeService service) => HomeProvider(
    service,
    HomeSnapshotBuilder(),
    AchievementsService(),
    FlowModeController(ThemeModeController(AppThemeMode.flow)),
    quoteService: _NoQuoteService(),
    planBuildService: _NoPlanBuildService(),
  );

  test('an empty account renders the home empty states', () async {
    final service = FakeHomeService();
    final provider = providerOf(service);
    await pumpEventQueue();

    expect(provider.isReady, isTrue);
    expect(provider.userName, '');
    expect(provider.habits, isEmpty);
    expect(provider.workout, isNull);
    expect(provider.flowScorePercent, 0);
    expect(provider.recoveryLevel, 'Unknown');
    expect(provider.todayMode, AppThemeMode.steady);
    expect(provider.needsCheckIn, isTrue);
    expect(provider.nutrition.totalCalories, 0);

    provider.dispose();
    service.dispose();
  });

  test('a catch-up added to today shows on the home workout card', () async {
    final missed = AppDateUtils.addDays(today, -1);
    final service = FakeHomeService(
      HomeRecords(
        account: ProfileAccount.empty,
        habits: HabitRecords.empty,
        nutrition: NutritionLogs.empty,
        plan: null,
        sessions: const [],
        healthDays: const [],
        flowHistory: const [],
        catchUp: WorkoutPlanEntity(
          id: 'missed',
          date: missed,
          name: 'Lower Body A',
          focus: '',
          goal: '',
          insight: '',
          durationMinutes: 60,
          exercises: const [],
        ),
      ),
    );
    final provider = providerOf(service);
    await pumpEventQueue();

    final workout = provider.workout;
    expect(workout?.title, 'Lower Body A');
    expect(workout?.isCatchUp, isTrue);
    expect(workout?.eyebrowLabel, 'CATCH-UP FOR TODAY');
    expect(workout?.actionLabel, 'START CATCH-UP');
    expect(provider.startArgs.catchUpFrom, missed);

    provider.dispose();
    service.dispose();
  });

  test('the header name comes from the stored profile', () async {
    final service = FakeHomeService(
      recordsOf(account: const ProfileAccount(name: 'Sarah Mitchell')),
    );
    final provider = providerOf(service);
    await pumpEventQueue();

    expect(provider.userName, 'Sarah');

    provider.dispose();
    service.dispose();
  });

  test('the nutrition summary counts only today\'s logs', () async {
    final service = FakeHomeService(
      recordsOf(
        nutrition: NutritionLogs(
          foods: [
            testFoodLog(
              id: 'today',
              meal: MealType.lunch,
              at: todayAt(12),
              calories: 480,
              proteinG: 28,
              carbsG: 52,
              fatG: 15,
            ),
            testFoodLog(
              id: 'yesterday',
              meal: MealType.dinner,
              at: todayAt(19).subtract(const Duration(days: 1)),
              calories: 900,
              proteinG: 60,
            ),
          ],
          waters: const [],
        ),
      ),
    );
    final provider = providerOf(service);
    await pumpEventQueue();

    expect(provider.nutrition.totalCalories, 480);
    expect(provider.nutrition.proteinG, 28);
    expect(provider.nutrition.carbsG, 52);
    expect(provider.nutrition.fatsG, 15);
    expect(provider.nutrition.calorieGoal, 2450);

    provider.dispose();
    service.dispose();
  });

  test('the water goal follows the profile daily target', () async {
    final service = FakeHomeService(
      recordsOf(account: const ProfileAccount(waterTargetLiters: 3)),
    );
    final provider = providerOf(service);
    await pumpEventQueue();

    final fuelComponent = provider.flowScoreBreakdown.components.firstWhere(
      (component) => component.title == 'Fuel',
    );
    expect(fuelComponent.points, 0);
    expect(fuelComponent.maxPoints, 25);

    provider.dispose();
    service.dispose();
  });

  test('habits come from the stored habit definitions and logs', () async {
    final service = FakeHomeService(
      recordsOf(
        habits: HabitRecords(
          habits: [
            habitDefinition(id: 'water', title: 'Water Intake', target: 2.5),
          ],
          days: [
            HabitDayLog(
              date: today,
              entries: const [
                HabitLogEntry(
                  id: 'water',
                  title: 'Water Intake',
                  value: 2.5,
                  target: 2.5,
                  metric: 'liters',
                ),
              ],
            ),
          ],
        ),
      ),
    );
    final provider = providerOf(service);
    await pumpEventQueue();

    expect(provider.habits, hasLength(1));
    expect(provider.habits.first.title, 'Water Intake');
    expect(provider.habits.first.valueLabel, '2.5L / 2.5L Target');
    expect(provider.habits.first.completed, isTrue);

    provider.dispose();
    service.dispose();
  });

  test('logging half the calories gives a Fuel score on home', () async {
    final service = FakeHomeService();
    final provider = providerOf(service);
    await pumpEventQueue();
    expect(provider.flowScorePercent, 0);

    service.emit(
      recordsOf(
        nutrition: NutritionLogs(
          foods: [
            testFoodLog(
              id: 'lunch',
              meal: MealType.lunch,
              at: todayAt(13),
              calories: 1300,
              proteinG: 120,
            ),
          ],
          waters: [
            WaterLog(id: 'glass', amountMl: 2500, loggedAt: todayAt(10)),
          ],
        ),
      ),
    );
    await pumpEventQueue();

    expect(provider.floww.fuel.logged, isTrue);
    expect(provider.flowScorePercent, greaterThan(0));
    expect(provider.streakCount, 1);

    provider.dispose();
    service.dispose();
  });

  test('the morning check-in gives a Body score from day one', () async {
    final service = FakeHomeService(
      HomeRecords(
        account: ProfileAccount.empty,
        habits: HabitRecords.empty,
        nutrition: NutritionLogs.empty,
        plan: null,
        sessions: const [],
        healthDays: [
          HealthDayLog(
            date: today,
            steps: 0,
            activeCaloriesKcal: 0,
            sleepMinutes: 0,
            workoutCount: 0,
            syncedAt: todayAt(7),
            checkIn: FlowCheckIn(
              answeredAt: todayAt(7),
              sleepHours: 4,
              sleepQuality: 4,
              energy: 4,
              soreness: 4,
              stress: 3,
            ),
          ),
        ],
        flowHistory: const [],
      ),
    );
    final provider = providerOf(service);
    await pumpEventQueue();

    expect(provider.needsCheckIn, isFalse);
    expect(provider.floww.body.score, 75);
    expect(provider.recoveryLevel, 'High');
    expect(provider.hasCheckedInToday, isTrue);

    provider.dispose();
    service.dispose();
  });

  test('a new user with no data gets a STEADY plan until check-in', () async {
    final service = FakeHomeService();
    final provider = providerOf(service);
    await pumpEventQueue();

    expect(provider.flowModeDetail.mode, AppThemeMode.steady);
    expect(provider.hasFlowScore, isFalse);
    expect(provider.recoveryDetail.hasData, isFalse);
    expect(AppThemeMode.values, contains(AppThemeMode.flow));

    provider.dispose();
    service.dispose();
  });
}
