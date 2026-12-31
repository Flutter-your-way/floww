import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/entities/user_model.dart';
import 'package:floww/config/services/avatar_cache_service.dart';
import 'package:floww/config/services/legal_link_service.dart';
import 'package:floww/core/auth/models/email_auth_mode.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/onboarding/services/onboarding_service.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(
    this._authService, {
    LegalLinkService? legalLinks,
    OnboardingService? onboardingService,
  }) : _legalLinks = legalLinks ?? const LegalLinkService(),
       _onboardingService = onboardingService ?? OnboardingService();

  final AuthService _authService;
  final LegalLinkService _legalLinks;
  final OnboardingService _onboardingService;

  void openTerms() => _legalLinks.openTerms();

  void openPrivacy() => _legalLinks.openPrivacy();

  bool isGoogleLoading = false;
  bool isAppleLoading = false;
  bool signInCancelled = false;
  String? errorMessage;
  Timer? _cancelTimer;

  String _signInCancelledMessage(String provider) =>
      '$provider sign-in cancelled. Please try again.';

  void _showSignInCancelled(String provider) {
    final message = _signInCancelledMessage(provider);
    signInCancelled = true;
    errorMessage = message;
    _cancelTimer?.cancel();
    _cancelTimer = Timer(AppMotion.notice, () {
      if (_disposed || errorMessage != message) return;
      errorMessage = null;
      notifyListeners();
    });
  }

  void _clearNotice() {
    signInCancelled = false;
    _cancelTimer?.cancel();
  }

  Future<void> _openSession(UserModel user) async {
    currentUser = user;
    await _authService.registerFcmToken(user.uid);
    unawaited(_authService.syncDeviceClock(user.uid));
    _completeSubmittedOnboarding(user);
    _watchAvatar();
  }

  void _completeSubmittedOnboarding(UserModel user) {
    if (user.onboardingCompleted || !user.answersSubmitted) return;
    unawaited(_onboardingService.completeSubmitted());
  }

  UserModel? currentUser;
  StreamSubscription<String?>? _avatarSubscription;
  bool _disposed = false;

  bool isEmailLoading = false;
  bool isResetLoading = false;
  bool isSigningOut = false;
  bool resetLinkSent = false;
  String? infoMessage;
  EmailAuthMode emailMode = EmailAuthMode.signIn;
  String _email = '';
  String _password = '';
  String _confirmPassword = '';

  bool get isBusy =>
      isGoogleLoading ||
      isAppleLoading ||
      isEmailLoading ||
      isResetLoading ||
      isSigningOut;

  bool get isCreatingAccount => emailMode == EmailAuthMode.createAccount;

  String get emailTitle =>
      isCreatingAccount ? 'Create your account' : 'Welcome back';

  String get emailSubtitle => isCreatingAccount
      ? 'Use your email and a password to save your plan and progress.'
      : 'Sign in with the email and password you used before.';

  String get emailHint => 'Email address';

  String get passwordHint => 'Password';

  String get confirmPasswordHint => 'Confirm password';

  String get signInTabLabel => 'Sign In';

  String get createAccountTabLabel => 'Create Account';

  String get forgotPasswordLabel => 'Forgot password?';

  String get emailSubmitLabel =>
      isCreatingAccount ? 'Create account' : 'Sign in';

  String get passwordRuleHint => 'Use at least $minPasswordLength characters.';

  String emailModeLabel(EmailAuthMode mode) =>
      mode == EmailAuthMode.signIn ? signInTabLabel : createAccountTabLabel;

  static const int minPasswordLength = 6;

  String get missingEmailMessage => 'Enter your email address.';

  String get shortPasswordMessage =>
      'Password must be at least $minPasswordLength characters.';

  String get passwordMismatchMessage => 'Passwords do not match.';

  String get resetSentMessage =>
      'If an account exists for this email, a reset link is on its way.';

  String get resetHeaderTitle => 'Forgot Password';

  String get resetTitle => 'Reset your password';

  String get resetSubtitle =>
      'Enter the email you signed up with and we will send you a link to set a new password.';

  String get resetSubmitLabel =>
      resetLinkSent ? 'Resend link' : 'Send reset link';

  String get backToSignInLabel => 'Back to sign in';

  String get email => _email;

  bool get canSubmitEmail => !isBusy;

  String? get _emailFormError {
    if (_email.trim().isEmpty) return missingEmailMessage;
    if (_password.length < minPasswordLength) return shortPasswordMessage;
    if (isCreatingAccount && _password != _confirmPassword) {
      return passwordMismatchMessage;
    }
    return null;
  }

  void prepareEmailForm(EmailAuthMode mode) {
    emailMode = mode;
    errorMessage = null;
    infoMessage = null;
    _email = '';
    _password = '';
    _confirmPassword = '';
  }

  void setEmailMode(EmailAuthMode mode) {
    if (emailMode == mode) return;
    emailMode = mode;
    errorMessage = null;
    infoMessage = null;
    notifyListeners();
  }

  void updateEmail(String value) {
    _email = value;
    notifyListeners();
  }

  void updatePassword(String value) {
    _password = value;
    notifyListeners();
  }

  void updateConfirmPassword(String value) {
    _confirmPassword = value;
    notifyListeners();
  }

  void clearError() {
    if (errorMessage == null && infoMessage == null) return;
    errorMessage = null;
    infoMessage = null;
    notifyListeners();
  }

  Future<bool> submitEmail() async {
    if (!canSubmitEmail) return false;
    final formError = _emailFormError;
    if (formError != null) {
      errorMessage = formError;
      infoMessage = null;
      notifyListeners();
      return false;
    }
    final signedIn = await signInWithEmail(
      email: _email,
      password: _password,
      createAccount: isCreatingAccount,
    );
    if (signedIn) {
      _password = '';
      _confirmPassword = '';
    }
    return signedIn;
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
    required bool createAccount,
  }) async {
    errorMessage = null;
    infoMessage = null;
    _clearNotice();
    isEmailLoading = true;
    notifyListeners();

    try {
      await _openSession(
        createAccount
            ? await _authService.createAccountWithEmail(email, password)
            : await _authService.signInWithEmail(email, password),
      );
      return true;
    } on AuthException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isEmailLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  void prepareResetForm() {
    errorMessage = null;
    infoMessage = null;
    resetLinkSent = false;
  }

  Future<void> sendPasswordReset() async {
    if (isBusy) return;
    if (_email.trim().isEmpty) {
      errorMessage = missingEmailMessage;
      infoMessage = null;
      notifyListeners();
      return;
    }
    errorMessage = null;
    infoMessage = null;
    isResetLoading = true;
    notifyListeners();

    try {
      await _authService.sendPasswordReset(_email);
      infoMessage = resetSentMessage;
      resetLinkSent = true;
    } on AuthException catch (e) {
      errorMessage = e.message;
    } finally {
      isResetLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  String get logOutTitle => 'Log out?';

  String get logOutMessage =>
      'Your onboarding progress will not be saved. You will need to sign in again to continue.';

  String get logOutLabel => 'Log Out';

  String get cancelLabel => 'Cancel';

  String get createAccountTitle => 'Create your account';

  String get createAccountSubtitle =>
      'Sign in to save your plan and sync your progress across devices.';

  String get haveAccountPrompt => 'Already have an account? ';

  String get haveAccountAction => 'Sign in';

  String? get avatarUrl => currentUser?.avatarUrl;

  String? get avatarInitial {
    final name = currentUser?.displayName.trim();
    if (name == null || name.isEmpty) return null;
    return name.characters.first.toUpperCase();
  }

  void _preloadAvatar() {
    final avatarUrl = this.avatarUrl;
    if (avatarUrl == null) return;
    AvatarCacheService.instance.prefetch(avatarUrl);
    unawaited(AvatarCacheService.instance.retainOnly(avatarUrl));
  }

  void _watchAvatar() {
    _avatarSubscription?.cancel();
    if (currentUser == null) return;
    _preloadAvatar();

    _avatarSubscription = _authService.watchAvatarUrl().listen((avatarUrl) {
      final user = currentUser;
      if (user == null || user.avatarUrl == avatarUrl) return;
      currentUser = user.withAvatarUrl(avatarUrl);
      _preloadAvatar();
      if (!_disposed) notifyListeners();
    }, onError: (Object error) => debugPrint('avatar watch failed: $error'));
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelTimer?.cancel();
    _avatarSubscription?.cancel();
    super.dispose();
  }

  Future<bool> hasSeenIntro() => _authService.hasSeenIntro();

  Future<void> markIntroSeen() => _authService.markIntroSeen();

  Future<UserModel?> restoreSession() async {
    try {
      currentUser = await _authService.fetchCurrentUserProfile();
      if (currentUser case final user?) {
        unawaited(_authService.syncDeviceClock(user.uid));
        unawaited(_authService.registerFcmToken(user.uid));
        _completeSubmittedOnboarding(user);
      }
    } catch (_) {
      currentUser = null;
    }
    _watchAvatar();
    notifyListeners();
    return currentUser;
  }

  Future<bool> signInWithGoogle() async {
    errorMessage = null;
    _clearNotice();
    isGoogleLoading = true;
    notifyListeners();

    try {
      await _openSession(await _authService.signInWithGoogle());
      return true;
    } on AuthCancelledException {
      _showSignInCancelled('Google');
      return false;
    } on AuthException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isGoogleLoading = false;
      notifyListeners();
    }
  }

  Future<void> forgetRemovedAccount() async {
    await _avatarSubscription?.cancel();
    _avatarSubscription = null;
    currentUser = null;
    errorMessage = null;
    if (!_disposed) notifyListeners();
  }

  Future<bool> signOut() async {
    if (isSigningOut) return false;
    errorMessage = null;
    isSigningOut = true;
    notifyListeners();

    try {
      await _authService.signOut();
      await _avatarSubscription?.cancel();
      _avatarSubscription = null;
      currentUser = null;
      return true;
    } on AuthException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isSigningOut = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> signInWithApple() async {
    errorMessage = null;
    _clearNotice();
    isAppleLoading = true;
    notifyListeners();

    try {
      await _openSession(await _authService.signInWithApple());
      return true;
    } on AuthCancelledException {
      _showSignInCancelled('Apple');
      return false;
    } on AuthException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isAppleLoading = false;
      notifyListeners();
    }
  }
}
