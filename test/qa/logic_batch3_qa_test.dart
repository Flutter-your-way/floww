import 'package:floww/config/entities/user_model.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/calisthenics/data/calisthenics_ladders_data.dart';
import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/onboarding/providers/onboarding_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_services.dart';

class _RecordingAuthService extends FakeAuthService {
  final List<String> emails = [];

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    emails.add(email);
    throw AuthException('QA stop');
  }
}

void main() {
  group('AUTH-05 email form validation', () {
    test('Continue stays enabled while the form is not busy', () {
      final vm = AuthViewModel(FakeAuthService())
        ..updateEmail('qa@')
        ..updatePassword('1');
      expect(vm.canSubmitEmail, isTrue);
      vm.dispose();
    });

    test('any non-empty email is sent to sign-in', () async {
      for (final email in const ['qa@', '@floww.app', 'qa@floww', 'a b@c.d']) {
        final auth = _RecordingAuthService();
        final vm = AuthViewModel(auth)
          ..updateEmail(email)
          ..updatePassword('secret1');
        await vm.signInWithEmail();
        expect(auth.emails, [email], reason: email);
        vm.dispose();
      }
    });

    test('an empty email shows an error without signing in', () async {
      final auth = _RecordingAuthService();
      final vm = AuthViewModel(auth)
        ..updateEmail('  ')
        ..updatePassword('secret1');
      expect(await vm.signInWithEmail(), isFalse);
      expect(vm.errorMessage, vm.missingEmailMessage);
      expect(auth.emails, isEmpty);
      vm.dispose();
    });

    test('a short password shows its own error', () async {
      final vm = AuthViewModel(FakeAuthService())
        ..updateEmail('qa@floww.app')
        ..updatePassword('12345');
      expect(await vm.signInWithEmail(), isFalse);
      expect(vm.errorMessage, vm.shortPasswordMessage);
      vm.dispose();
    });
  });

  group('ONB-11 goal pace projection', () {
    test('Lose Fat and Gain Muscle project a future goal date', () {
      for (final goal in const ['Lose Fat', 'Gain Muscle']) {
        final provider = OnboardingProvider(
          initialAnswers: {'weight': 80.0, 'primary_goal': goal},
        );
        final projection = provider.goalPaceProjectionFor('primary_goal', goal);
        expect(projection, isNotNull, reason: goal);
        provider.dispose();
      }
    });

    test('unknown goals and other questions give no projection', () {
      final provider = OnboardingProvider(initialAnswers: {'weight': 80.0});
      expect(
        provider.goalPaceProjectionFor('primary_goal', 'Unknown goal'),
        isNull,
      );
      expect(provider.goalPaceProjectionFor('other', 'Lose Fat'), isNull);
      provider.dispose();
    });

    test('changing goal resets a pace chosen for the old goal', () {
      final provider = OnboardingProvider(initialAnswers: {'weight': 80.0});
      provider.setAnswer('primary_goal', 'Lose Fat');
      provider.setAnswer('goal_pace', 0.9);
      provider.setAnswer('primary_goal', 'Gain Muscle');
      expect(provider.getAnswer('goal_pace'), isNot(0.9));
      provider.dispose();
    });
  });

  group('CAL-04 every ladder move resolves', () {
    test('with no equipment and with all equipment', () {
      final unresolved = <String>[];
      for (final gear in [<CalGear>{}, CalGear.values.toSet()]) {
        for (final ladder in CalisthenicsLaddersData.all) {
          for (final step in ladder.steps) {
            final move = CalisthenicsPlanMapper.resolveMove(step.moveId, gear);
            if (move == null) {
              unresolved.add('${ladder.id}/${step.moveId} gear=${gear.length}');
            } else if (CalisthenicsPlanMapper.exerciseOf(move, const {}) ==
                null) {
              unresolved.add('${ladder.id}/$move has no catalog entry');
            }
          }
        }
      }
      expect(unresolved, isEmpty, reason: unresolved.take(8).join('\n'));
    });
  });
}
