import 'package:floww/config/entities/user_model.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/onboarding/models/onboarding_models.dart';
import 'package:floww/core/onboarding/providers/onboarding_provider.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

UserModel _user({required bool completed, required bool submitted}) =>
    UserModel(
      uid: 'qa',
      email: 'qa@floww.app',
      displayName: 'QA',
      provider: AuthProvider.email,
      mode: AppThemeMode.flow,
      onboardingCompleted: completed,
      answersSubmitted: submitted,
      createdAt: DateTime(2026, 11, 1),
      updatedAt: DateTime(2026, 11, 1),
      lastLoginAt: DateTime(2026, 11, 1),
    );

List<String> _phaseIds(Map<String, dynamic> answers) => [
  for (final phase in OnboardingData.activePhasesFor(answers)) phase.id,
];

dynamic _sampleFor(OnboardingQuestion question) => switch (question.inputType) {
  InputType.text => 'Alex',
  InputType.datePicker || InputType.timePicker => DateTime(2000, 1, 1, 7),
  InputType.multiSelect || InputType.multiSelectPill => [
    for (final option in (question.options ?? const <QuestionOption>[]).take(
      question.minSelections,
    ))
      option.title,
  ],
  InputType.numberSlider || InputType.inlineSlider => 5.0,
  InputType.yesNo => true,
  _ => question.options?.first.title ?? 'x',
};

const Map<String, double> _starter = {
  'cal_max_pushups': 4,
  'cal_max_dips': 0,
  'cal_max_pullups': 0,
  'cal_test_squats': 15,
  'cal_test_plank': 30,
};
const Map<String, double> _base = {
  'cal_max_pushups': 8,
  'cal_max_dips': 2,
  'cal_max_pullups': 0,
  'cal_test_squats': 22,
  'cal_test_plank': 40,
};
const Map<String, double> _beginner = {
  'cal_max_pushups': 12,
  'cal_max_dips': 1,
  'cal_max_pullups': 2,
  'cal_test_squats': 25,
  'cal_test_plank': 40,
};
const Map<String, double> _two = {
  'cal_max_pushups': 16,
  'cal_max_dips': 4,
  'cal_max_pullups': 6,
  'cal_test_squats': 32,
  'cal_test_plank': 65,
  'cal_test_hollow': 25,
};
const Map<String, double> _three = {
  'cal_max_pushups': 28,
  'cal_max_dips': 16,
  'cal_max_pullups': 9,
  'cal_test_squats': 42,
  'cal_test_plank': 95,
  'cal_test_pistol': 2,
  'cal_test_hollow': 35,
  'cal_test_lsit': 12,
  'cal_test_handstand': 35,
  'cal_test_tuck_lever': 10,
  'cal_test_tuck_planche': 6,
};
const Map<String, double> _four = {
  'cal_max_pushups': 44,
  'cal_max_dips': 22,
  'cal_max_pullups': 16,
  'cal_test_squats': 50,
  'cal_test_plank': 120,
  'cal_test_pistol': 6,
  'cal_test_hollow': 50,
  'cal_test_lsit': 22,
  'cal_test_handstand': 65,
  'cal_test_tuck_lever': 15,
  'cal_test_tuck_planche': 9,
  'cal_test_weighted_pullup': 30,
  'cal_test_adv_lever': 9,
  'cal_test_muscle_up': 2,
};

void main() {
  group('AUTH-06..08 routeAfterAuth', () {
    test('onboarding completed goes home', () {
      expect(
        AppRouter.routeAfterAuth(_user(completed: true, submitted: true)),
        AppRouter.home,
      );
    });
    test('answers submitted only goes to connect wearables', () {
      expect(
        AppRouter.routeAfterAuth(_user(completed: false, submitted: true)),
        AppRouter.connectWearables,
      );
    });
    test('neither flag goes to the questionnaire', () {
      expect(
        AppRouter.routeAfterAuth(_user(completed: false, submitted: false)),
        AppRouter.onboardingQuestion,
      );
    });
  });

  group('ONB-01..06 phase branching', () {
    const gymId = 'gym_phase';
    const calId = 'calisthenics_phase';
    const yogaId = 'yoga_phase';

    List<String> branchOf(Map<String, dynamic> answers) => [
      for (final id in _phaseIds(answers))
        if (id == gymId || id == calId || id == yogaId) id,
    ];

    test('phase ids are unique', () {
      final ids = _phaseIds({'training_type': 'Calisthenics'});
      expect(ids.toSet().length, ids.length);
    });

    test('every phase belongs to one of the 6 chapters', () {
      for (final phase in OnboardingData.activePhasesFor({
        'training_type': 'Gym',
      })) {
        expect(phase.chapter, inInclusiveRange(0, 5), reason: phase.id);
      }
      expect(OnboardingData.chapterTitles, hasLength(6));
    });

    test('no training type injects no branch', () {
      expect(branchOf(const {}), isEmpty);
    });

    test('the primary type injects its branch only', () {
      expect(branchOf({'training_type': 'Gym'}), [gymId]);
      expect(branchOf({'training_type': 'Calisthenics'}), [calId]);
      expect(branchOf({'training_type': 'Yoga'}), [yogaId]);
    });

    test('a secondary type does not inject its branch', () {
      expect(
        branchOf({'training_type': 'Gym', 'secondary_type': 'Calisthenics'}),
        [gymId],
      );
      expect(
        OnboardingData.trainingTypesOf({
          'training_type': 'Gym',
          'secondary_type': 'Yoga',
        }),
        ['Gym', 'Yoga'],
      );
    });

    test('coach-led skips history, branch and equipment (O19)', () {
      final answers = {'training_type': OnboardingData.coachLedType};
      final ids = [
        for (final phase in OnboardingData.activePhasesFor(answers))
          for (final q in phase.questions) q.id,
      ];
      expect(branchOf(answers), isEmpty);
      expect(ids, isNot(contains(OnboardingData.trainingHistoryId)));
      expect(ids, isNot(contains('gym_equipment')));
      expect(ids, isNot(contains(OnboardingData.secondaryTypeId)));
      expect(ids, contains(OnboardingData.trainingDaysId));
      expect(ids, contains(OnboardingData.sessionLengthId));
    });

    test('target weight is asked only to lose fat or gain muscle', () {
      bool asks(String goal) => [
        for (final phase in OnboardingData.activePhasesFor({
          'primary_goal': goal,
        }))
          for (final q in phase.questions) q.id,
      ].contains(OnboardingData.targetWeightId);
      expect(asks('Lose Fat'), isTrue);
      expect(asks('Gain Muscle'), isTrue);
      expect(asks('Recomposition'), isFalse);
      expect(asks('Maintain'), isFalse);
    });

    test('changing type after its phase removes the old phase', () {
      final provider = OnboardingProvider(
        initialAnswers: {'training_type': 'Gym'},
      );
      expect(provider.activePhases.map((p) => p.id), contains(gymId));
      provider.setAnswer('training_type', 'Yoga');
      final ids = provider.activePhases.map((p) => p.id).toList();
      expect(ids, isNot(contains(gymId)));
      expect(ids, contains(yogaId));
      provider.dispose();
    });

    test('every question id is unique across all phases', () {
      for (final type in ['Gym', 'Calisthenics', 'Yoga']) {
        final ids = <String>[];
        for (final phase in OnboardingData.activePhasesFor({
          'training_type': type,
          'primary_goal': 'Lose Fat',
          'training_history': '3+ years',
          'sport': 'Football',
          'injuries': ['Knee'],
        })) {
          for (final q in phase.questions) {
            ids.add(q.id);
            for (final sub in q.subQuestions ?? const <OnboardingQuestion>[]) {
              ids.add(sub.id);
            }
          }
        }
        final dupes = ids.where((id) => ids.where((x) => x == id).length > 1);
        expect(dupes.toSet(), isEmpty, reason: type);
      }
    });
  });

  group('ONB-07..09 canContinue and progress', () {
    final phases = OnboardingData.activePhasesFor({
      'training_type': 'Gym',
      'primary_goal': 'Lose Fat',
      'training_history': '3+ years',
      'sport': 'Football',
      'injuries': ['Knee'],
    });
    final questions = [for (final p in phases) ...p.questions];

    test('every required question blocks Continue while empty', () {
      final provider = OnboardingProvider();
      final open = [
        for (final q in questions)
          if (q.inputType != InputType.multiQuestion &&
              q.inputType != InputType.permission &&
              !q.isOptional &&
              provider.isAnswered(q))
            q.id,
      ];
      expect(open, isEmpty);
      provider.dispose();
    });

    test('Q3 and recent lifts are optional (ONB-3.12)', () {
      final provider = OnboardingProvider();
      final optional = {
        for (final q in questions)
          if (q.isOptional) q.id,
      };
      expect(optional, containsAll(['why_start', 'gym_lifts']));
      for (final q in questions.where((q) => q.isOptional)) {
        expect(provider.isAnswered(q), isTrue, reason: q.id);
      }
      provider.dispose();
    });

    test('"Not sure" counts as an answer (ONB-3.7)', () {
      final provider = OnboardingProvider();
      final pushups = questions.firstWhere((q) => q.id == 'gym_pushups');
      expect(pushups.allowsUnsure, isTrue);
      provider.setAnswer('gym_pushups', OnboardingQuestion.unsureAnswer);
      expect(provider.isAnswered(pushups), isTrue);
      provider.dispose();
    });

    test('every question unlocks Continue with a valid answer', () {
      final provider = OnboardingProvider();
      for (final q in questions) {
        if (q.inputType == InputType.multiQuestion) {
          for (final sub in q.subQuestions ?? const <OnboardingQuestion>[]) {
            provider.setAnswer(sub.id, _sampleFor(sub));
          }
        } else {
          provider.setAnswer(q.id, _sampleFor(q));
        }
      }
      final blocked = [
        for (final q in questions)
          if (q.inputType != InputType.loading &&
              q.inputType != InputType.summary &&
              !provider.isAnswered(q))
            '${q.id} (${q.inputType.name})',
      ];
      expect(blocked, isEmpty);
      provider.dispose();
    });

    test('whitespace text and empty lists do not count as answers', () {
      final provider = OnboardingProvider();
      final text = questions.firstWhere(
        (q) => q.inputType == InputType.text && !q.isOptional,
      );
      final multi = questions.firstWhere(
        (q) => q.inputType == InputType.multiSelect,
      );
      provider.setAnswer(text.id, '   ');
      provider.setAnswer(multi.id, <String>[]);
      expect(provider.isAnswered(text), isFalse);
      expect(provider.isAnswered(multi), isFalse);
      provider.dispose();
    });

    test('the progress bar shows chapter 1 of 6 at the start', () {
      final provider = OnboardingProvider();
      expect(provider.chapterIndex, 0);
      expect(provider.chapterCount, 6);
      expect(provider.chapterTitle, 'Meet WAVE');
      expect(provider.chapterProgress, greaterThan(0));
      provider.dispose();
    });
  });

  group('ONB-10 sleep duration', () {
    test('23:00 to 07:00 is 8 hours across midnight', () {
      final provider = OnboardingProvider(
        initialAnswers: {
          'sleep_time': DateTime(2026, 1, 1, 23),
          'wake_time': DateTime(2026, 1, 1, 7),
        },
      );
      expect(provider.sleepDurationFor('wake_time'), const Duration(hours: 8));
      expect(provider.sleepDurationFor('other'), isNull);
      provider.dispose();
    });

    test('missing times give null', () {
      final provider = OnboardingProvider();
      expect(provider.sleepDurationFor('wake_time'), isNull);
      provider.dispose();
    });
  });

  group('CAL-01..02 placement matches the seed personas', () {
    test('starter gate places Ultra Beginner', () {
      expect(CalisthenicsPlacement.levelFor(_starter), CalLevel.ub);
    });
    test('base gate places Ultra Beginner (all 4 Beginner gates needed)', () {
      expect(CalisthenicsPlacement.levelFor(_base), CalLevel.ub);
    });
    test('beginner gate places Beginner', () {
      expect(CalisthenicsPlacement.levelFor(_beginner), CalLevel.bg);
    });
    test('gate two places Beginner → Intermediate', () {
      expect(CalisthenicsPlacement.levelFor(_two), CalLevel.bi);
    });
    test('gate three places Intermediate → Advanced', () {
      expect(CalisthenicsPlacement.levelFor(_three), CalLevel.ia);
    });
    test('gate four places Advanced', () {
      expect(CalisthenicsPlacement.levelFor(_four), CalLevel.ad);
    });
    test('no results places Ultra Beginner without crashing', () {
      expect(CalisthenicsPlacement.levelFor(const {}), CalLevel.ub);
    });
    test('resultsOf keeps only tiers that are unlocked', () {
      final results = CalisthenicsPlacement.resultsOf({
        ..._starter,
        'cal_test_pistol': 5,
      });
      expect(results.containsKey('cal_test_pistol'), isFalse);
      expect(results['cal_max_pushups'], 4);
    });
  });
}
