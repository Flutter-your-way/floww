import 'package:floww/config/entities/subscription_entity.dart';
import 'package:floww/core/nutrition/services/nutrition_goal_calculator.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/profile/models/profile_account.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:floww/core/premium/models/store_offer.dart';

import '../support/fake_services.dart';

class _IsolatedPremiumService extends FakePremiumService {
  _IsolatedPremiumService({super.subscription});

  @override
  String? get userId => 'test-uid';

  @override
  Stream<String?> watchUserId() => Stream.value('test-uid');

  @override
  Future<void> identify(String? uid) async {}

  @override
  Future<List<StoreOffer>> loadOffers() async => const [];
}

ProfileAccount _person({
  required String sex,
  required String goal,
  required String activity,
  double weightKg = 75,
  double heightCm = 175,
  int age = 30,
  int? days,
  int? minutes,
  String? level,
}) => ProfileAccount(
  name: 'QA',
  weightKg: weightKg,
  heightCm: heightCm,
  dateOfBirth: DateTime(DateTime.now().year - age, 1, 1),
  biologicalSex: sex,
  activityLevel: activity,
  goal: goal,
  trainingDaysPerWeek: days,
  sessionMinutes: minutes,
  provisionalLevel: level,
);

void main() {
  const calculator = NutritionGoalCalculator();

  group('NUT-01 nutrition goals', () {
    const sexes = ['Male', 'Female', 'Other'];
    const goals = ['Lose Fat', 'Gain Muscle', 'Recomposition', 'Maintain'];
    const activities = ['Sedentary', 'Lightly Active', 'Active', 'Very Active'];

    test('typical adults: calories in range and macros add up', () {
      final problems = <String>[];
      for (final sex in sexes) {
        for (final goal in goals) {
          for (final activity in activities) {
            final goalFor = calculator.build(
              _person(sex: sex, goal: goal, activity: activity),
            );
            final kcal =
                goalFor.proteinG * 4 + goalFor.carbsG * 4 + goalFor.fatsG * 9;
            if (goalFor.calories < NutritionGoalCalculator.minimumCalories ||
                goalFor.calories > NutritionGoalCalculator.maximumCalories) {
              problems.add('$sex/$goal/$activity calories ${goalFor.calories}');
            }
            if ((kcal - goalFor.calories).abs() > goalFor.calories * 0.03) {
              problems.add(
                '$sex/$goal/$activity macros $kcal vs ${goalFor.calories}',
              );
            }
          }
        }
      }
      expect(problems, isEmpty, reason: problems.take(5).join('\n'));
    });

    test('Mifflin-St Jeor for a 75 kg, 175 cm, 30 y male, sedentary', () {
      final goal = calculator.build(
        _person(sex: 'Male', goal: 'Maintain', activity: 'Sedentary'),
      );
      expect(goal.calories, ((750 + 1093.75 - 150 + 5) * 1.2).round());
    });

    test('Lose Fat sits below Maintain, Gain Muscle above', () {
      int kcal(String goal) => calculator
          .build(_person(sex: 'Female', goal: goal, activity: 'Active'))
          .calories;
      expect(kcal('Lose Fat'), lessThan(kcal('Maintain')));
      expect(kcal('Gain Muscle'), greaterThan(kcal('Maintain')));
    });

    test('planned training adds 0.05 kcal per kg per minute (ONB-6.2)', () {
      int kcal(int days) => calculator
          .build(
            _person(
              sex: 'Male',
              goal: 'Maintain',
              activity: 'Sedentary',
              days: days,
              minutes: 60,
            ),
          )
          .calories;
      expect(kcal(5), greaterThan(kcal(3)));
      expect(kcal(4) - kcal(0), closeTo(0.05 * 75 * 240 / 7, 1));
    });

    test('activity factors are 1.2 / 1.3 / 1.4 / 1.5 (ONB-6.2)', () {
      int kcal(String activity) => calculator
          .build(_person(sex: 'Male', goal: 'Maintain', activity: activity))
          .calories;
      const bmr = 10 * 75 + 6.25 * 175 - 5 * 30 + 5;
      expect(kcal('Lightly Active'), (bmr * 1.3).round());
      expect(kcal('Active'), (bmr * 1.4).round());
      expect(kcal('Very Active'), (bmr * 1.5).round());
    });

    test('goal adjustments: −20%, −10%, +10% and +5% at IA (ONB-6.3, O25)', () {
      int kcal(String goal, {String? level}) => calculator
          .build(
            _person(
              sex: 'Male',
              goal: goal,
              activity: 'Very Active',
              level: level,
            ),
          )
          .calories;
      final maintenance = kcal('Maintain');
      expect(kcal('Lose Fat'), closeTo(maintenance * 0.8, 1));
      expect(kcal('Recomposition'), closeTo(maintenance * 0.9, 1));
      expect(kcal('Gain Muscle'), closeTo(maintenance * 1.1, 1));
      expect(kcal('Gain Muscle', level: 'IA'), closeTo(maintenance * 1.05, 1));
    });

    test('protein 1.6 g/kg, 2.0 in a deficit (ONB-6.5)', () {
      int protein(String goal) => calculator
          .build(_person(sex: 'Male', goal: goal, activity: 'Sedentary'))
          .proteinG;
      expect(protein('Maintain'), (75 * 1.6).round());
      expect(protein('Gain Muscle'), (75 * 1.6).round());
      expect(protein('Lose Fat'), (75 * 2.0).round());
    });

    test('skipping meals keeps calories at maintenance for 2 weeks', () {
      final account = ProfileAccount(
        weightKg: 75,
        heightCm: 175,
        dateOfBirth: DateTime(DateTime.now().year - 30, 1, 1),
        biologicalSex: 'Male',
        activityLevel: 'Sedentary',
        goal: 'Lose Fat',
        eatingNow: 'I often skip meals or eat very little',
        onboardedAt: DateTime.now().subtract(const Duration(days: 3)),
      );
      final maintain = calculator
          .build(_person(sex: 'Male', goal: 'Maintain', activity: 'Sedentary'))
          .calories;
      expect(calculator.build(account).calories, maintain);
    });

    test('missing body data falls back to defaults without crashing', () {
      final goal = calculator.build(const ProfileAccount(name: 'QA'));
      expect(goal.calories, greaterThan(0));
    });

    test('heavy user on Lose Fat: macros still add up to calories', () {
      final goal = calculator.build(
        _person(
          sex: 'Female',
          goal: 'Lose Fat',
          activity: 'Sedentary',
          weightKg: 140,
          heightCm: 155,
          age: 60,
        ),
      );
      final kcal = goal.proteinG * 4 + goal.carbsG * 4 + goal.fatsG * 9;
      expect(
        (kcal - goal.calories).abs(),
        lessThanOrEqualTo(goal.calories * 0.05),
        reason:
            'calories ${goal.calories}, protein ${goal.proteinG} g, '
            'carbs ${goal.carbsG} g, fat ${goal.fatsG} g = $kcal kcal',
      );
    });
  });

  group('PRE-01..02 premium gating', () {
    Future<PremiumAccessProvider> providerWith(
      SubscriptionEntity? subscription,
    ) async {
      final provider = PremiumAccessProvider(
        _IsolatedPremiumService(subscription: subscription),
      )..start();
      await Future<void>.delayed(Duration.zero);
      return provider;
    }

    test('free user is locked out of every premium capability', () async {
      final provider = await providerWith(null);
      addTearDown(provider.dispose);
      for (final capability in PremiumCapability.values) {
        expect(
          provider.canUse(capability),
          !capability.requiresPremium,
          reason: capability.name,
        );
      }
    });

    test('active premium user can use every capability', () async {
      final provider = await providerWith(
        buildSubscription(
          startedAt: DateTime.now().subtract(const Duration(days: 10)),
          renewsOn: DateTime.now().add(const Duration(days: 20)),
        ),
      );
      addTearDown(provider.dispose);
      for (final capability in PremiumCapability.values) {
        expect(provider.canUse(capability), isTrue, reason: capability.name);
      }
    });

    test('expired subscription loses access', () async {
      final provider = await providerWith(
        buildSubscription(
          status: SubscriptionStatus.cancelled,
          startedAt: DateTime.now().subtract(const Duration(days: 60)),
          renewsOn: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );
      addTearDown(provider.dispose);
      expect(provider.hasAccess, isFalse);
      expect(provider.canUse(PremiumCapability.waveMemory), isFalse);
    });

    test('canUseResolved waits for loading before deciding', () async {
      final provider = PremiumAccessProvider(
        _IsolatedPremiumService(
          subscription: buildSubscription(
            startedAt: DateTime.now().subtract(const Duration(days: 1)),
            renewsOn: DateTime.now().add(const Duration(days: 29)),
          ),
        ),
      );
      addTearDown(provider.dispose);
      final pending = provider.canUseResolved(PremiumCapability.aiFoodScan);
      provider.start();
      expect(await pending, isTrue);
    });
  });
}
