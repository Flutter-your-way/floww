import 'package:floww/config/entities/user_model.dart';
import 'package:floww/core/auth/models/email_auth_mode.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_services.dart';

class _ModeRecordingAuthService extends FakeAuthService {
  final List<String> calls = [];
  final List<String> resets = [];

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    calls.add('signIn:$email');
    throw AuthException('stop');
  }

  @override
  Future<UserModel> createAccountWithEmail(
    String email,
    String password,
  ) async {
    calls.add('create:$email');
    throw AuthException('stop');
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    resets.add(email);
  }
}

void main() {
  group('email auth modes', () {
    test('sign in mode only signs in', () async {
      final auth = _ModeRecordingAuthService();
      final vm = AuthViewModel(auth)
        ..prepareEmailForm(EmailAuthMode.signIn)
        ..updateEmail('qa@floww.app')
        ..updatePassword('secret1');
      await vm.submitEmail();
      expect(auth.calls, ['signIn:qa@floww.app']);
      vm.dispose();
    });

    test('create mode creates the account', () async {
      final auth = _ModeRecordingAuthService();
      final vm = AuthViewModel(auth)
        ..prepareEmailForm(EmailAuthMode.createAccount)
        ..updateEmail('new@floww.app')
        ..updatePassword('secret1')
        ..updateConfirmPassword('secret1');
      await vm.submitEmail();
      expect(auth.calls, ['create:new@floww.app']);
      vm.dispose();
    });

    test('create mode blocks mismatched passwords', () async {
      final auth = _ModeRecordingAuthService();
      final vm = AuthViewModel(auth)
        ..prepareEmailForm(EmailAuthMode.createAccount)
        ..updateEmail('new@floww.app')
        ..updatePassword('secret1')
        ..updateConfirmPassword('secret2');
      expect(await vm.submitEmail(), isFalse);
      expect(vm.errorMessage, vm.passwordMismatchMessage);
      expect(auth.calls, isEmpty);
      vm.dispose();
    });

    test('switching mode clears the error', () async {
      final vm = AuthViewModel(_ModeRecordingAuthService())
        ..prepareEmailForm(EmailAuthMode.signIn);
      await vm.submitEmail();
      expect(vm.errorMessage, vm.missingEmailMessage);
      vm.setEmailMode(EmailAuthMode.createAccount);
      expect(vm.errorMessage, isNull);
      expect(vm.isCreatingAccount, isTrue);
      vm.dispose();
    });

    test('opening the form clears stale values', () async {
      final auth = _ModeRecordingAuthService();
      final vm = AuthViewModel(auth)
        ..updateEmail('old@floww.app')
        ..updatePassword('secret1')
        ..prepareEmailForm(EmailAuthMode.signIn);
      expect(await vm.submitEmail(), isFalse);
      expect(vm.errorMessage, vm.missingEmailMessage);
      expect(auth.calls, isEmpty);
      vm.dispose();
    });

    test('password reset needs an email and confirms it was sent', () async {
      final auth = _ModeRecordingAuthService();
      final vm = AuthViewModel(auth)..prepareEmailForm(EmailAuthMode.signIn);
      await vm.sendPasswordReset();
      expect(vm.errorMessage, vm.missingEmailMessage);
      vm.updateEmail('qa@floww.app');
      await vm.sendPasswordReset();
      expect(auth.resets, ['qa@floww.app']);
      expect(vm.infoMessage, vm.resetSentMessage);
      expect(vm.errorMessage, isNull);
      vm.dispose();
    });
  });
}
