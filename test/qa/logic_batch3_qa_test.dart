import 'package:floww/config/entities/user_model.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/calisthenics/data/generated/cal_routines_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_sessions_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_skills_data.dart';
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

  group('CAL-04 every calisthenics move resolves to a catalog entry', () {
    test('session rows, skill stages and warm-up drills', () {
      final ids = {
        for (final row in CalSessionsData.rows) row.exerciseId,
        for (final stage in CalSkillsData.stages) stage.exerciseId,
        for (final drill in CalRoutinesData.drills) drill.id,
      };
      final unresolved = [
        for (final id in ids)
          if (CalisthenicsPlanMapper.exerciseOf(id, const {}) == null) id,
      ];
      expect(unresolved, isEmpty, reason: unresolved.take(8).join('\n'));
    });
  });
}
