import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:floww/config/entities/subscription_entity.dart';
import 'package:floww/config/entities/user_model.dart';
import 'package:floww/config/services/legal_link_service.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/core/onboarding/models/health_result.dart';
import 'package:floww/core/onboarding/models/onboarding_health_facts.dart';
import 'package:floww/core/onboarding/models/onboarding_notice.dart';
import 'package:floww/core/onboarding/models/onboarding_paywall.dart';
import 'package:floww/core/onboarding/models/onboarding_result.dart';
import 'package:floww/core/onboarding/models/onboarding_sign_in.dart';
import 'package:floww/core/onboarding/models/plan_blueprint.dart';
import 'package:floww/core/onboarding/models/saved_onboarding.dart';
import 'package:floww/core/onboarding/services/notification_permission_service.dart';
import 'package:floww/core/onboarding/services/onboarding_answer_translator.dart';
import 'package:floww/core/onboarding/services/onboarding_blueprint_builder.dart';
import 'package:floww/core/onboarding/services/onboarding_host.dart';
import 'package:floww/core/onboarding/services/onboarding_progress_store.dart';
import 'package:floww/core/onboarding/services/onboarding_service.dart';
import 'package:floww/core/onboarding/services/web_view_update_service.dart';
import 'package:floww/core/premium/models/store_offer.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/services/premium_service.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

enum OnboardingFlowStage {
  loading,
  running,
  saving,
  saveFailed,
  leaving,
  leaveFailed,
  unsupported,
}

class OnboardingFlowProvider extends ChangeNotifier implements OnboardingHost {
  OnboardingFlowProvider({
    required this._auth,
    required this._health,
    required this._premiumAccess,
    required this._flowMode,
    AuthService? authService,
    OnboardingService? onboardingService,
    OnboardingProgressStore? progressStore,
    PremiumService? premiumService,
    NotificationPermissionService? notifications,
    this._legalLinks = const LegalLinkService(),
    this._webViewUpdates = const WebViewUpdateService(),
    void Function(String route)? leaveTo,
  }) : _authService = authService ?? AuthService(),
       _onboarding = onboardingService ?? OnboardingService(),
       _store = progressStore ?? OnboardingProgressStore(),
       _premium = premiumService ?? PremiumService(),
       _notifications =
           notifications ?? NotificationPermissionService(AuthService()),
       _leaveTo = leaveTo ?? NavigationService.instance.pushAndRemoveUntil;

  static const Map<String, dynamic> _accountScreen = {
    'v': 4,
    'n': 1.4,
    'A': <String, dynamic>{},
  };

  static const List<Duration> _priceRetries = [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 30),
  ];

  static const Duration _accessLimit = Duration(seconds: 10);

  static const String _noPurchaseMessage =
      'We could not find an active plan for this store account.';
  static const String _redeemMessage =
      'Redeemed a code? Tap Restore purchases.';
  static const String _pendingMessage =
      'Payment received. Tap Restore purchases in a minute.';
  static const String _leaveFailedMessage =
      'We could not delete your details. Check your connection and try again.';

  final AuthViewModel _auth;
  final HealthProvider _health;
  final PremiumAccessProvider _premiumAccess;
  final FlowModeController _flowMode;
  final AuthService _authService;
  final OnboardingService _onboarding;
  final OnboardingProgressStore _store;
  final PremiumService _premium;
  final NotificationPermissionService _notifications;
  final LegalLinkService _legalLinks;
  final WebViewUpdateService _webViewUpdates;
  final void Function(String route) _leaveTo;

  final Completer<void> _signedIn = Completer<void>();
  @override
  late final Future<PaywallPrices> prices = _loadPrices()..ignore();

  OnboardingFlowStage _stage = OnboardingFlowStage.loading;
  OnboardingHealthFacts _facts = OnboardingHealthFacts.empty;
  OnboardingResult? _result;
  Map<String, dynamic>? _savedProgress;
  String? _failure;
  bool _alreadySignedIn = false;
  bool _submitted = false;
  bool _disposed = false;

  bool get isLoaded => _stage != OnboardingFlowStage.loading;

  bool get isWorking =>
      _stage == OnboardingFlowStage.saving ||
      _stage == OnboardingFlowStage.leaving;

  @override
  Map<String, dynamic>? get savedProgress => _savedProgress;

  @override
  bool get alreadySignedIn => _alreadySignedIn;

  @override
  PromoMode get promoMode => defaultTargetPlatform == TargetPlatform.iOS
      ? PromoMode.storeSheet
      : PromoMode.off;

  OnboardingNotice? get notice => switch (_stage) {
    OnboardingFlowStage.saveFailed => OnboardingNotice(
      title: 'Your plan is not saved yet',
      message: _failure ?? 'Could not save your answers. Please try again.',
      actionLabel: 'Try again',
    ),
    OnboardingFlowStage.leaveFailed => OnboardingNotice(
      title: 'One more step',
      message: _failure ?? _leaveFailedMessage,
      actionLabel: 'Try again',
    ),
    OnboardingFlowStage.unsupported => const OnboardingNotice(
      title: 'This phone needs a small update',
      message:
          'Update Android System WebView from the Play Store, then come back '
          'to finish your setup.',
      actionLabel: 'Open Play Store',
      secondLabel: 'I updated it',
    ),
    _ => null,
  };

  Future<void> load() async {
    final uid = _auth.currentUser?.uid;
    final saved = await _store.load(uid);
    if (uid != null) {
      _facts = saved?.health ?? OnboardingHealthFacts.empty;
      _savedProgress = saved?.progress;
      _alreadySignedIn = true;
      _signedIn.complete();
    } else if (await _authService.hasSeenIntro()) {
      _savedProgress = _accountScreen;
    }
    _setStage(OnboardingFlowStage.running);
  }

  void handleNotice() {
    switch (_stage) {
      case OnboardingFlowStage.saveFailed:
        unawaited(_finish());
      case OnboardingFlowStage.leaveFailed:
        unawaited(_leaveUnderAge());
      case OnboardingFlowStage.unsupported:
        unawaited(_webViewUpdates.openStore());
      case _:
    }
  }

  void restart() => _leaveTo(AppRouter.onboarding);

  @override
  Future<SignInResult> signIn(SignInRequest request) async {
    final signedIn = await switch (request.method) {
      SignInMethod.google => _auth.signInWithGoogle(),
      SignInMethod.apple => _auth.signInWithApple(),
      SignInMethod.email => _auth.signInWithEmail(
        email: request.email ?? '',
        password: request.password ?? '',
        createAccount: request.createAccount,
      ),
    };
    final user = _auth.currentUser;
    if (!signedIn || user == null) {
      return _auth.signInCancelled
          ? const SignInResult.cancelled()
          : SignInResult.failed(_auth.errorMessage);
    }
    await _authService.markIntroSeen();
    _alreadySignedIn = true;
    if (!_signedIn.isCompleted) _signedIn.complete();
    _notify();
    return SignInResult.success(existingUser: _isDone(user));
  }

  static bool _isDone(UserModel user) =>
      user.onboardingCompleted || user.answersSubmitted;

  @override
  Future<String?> resetPassword(String email) async {
    try {
      await _authService.sendPasswordReset(email);
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  @override
  Future<HealthResult> connectHealth({String? wearable}) async {
    await _health.requestAllPermissions();
    if (!_health.isConnected) return HealthResult.denied(_health.errorMessage);
    final prefill = await _health.prefill();
    final today = await _health.syncedSnapshot();
    if (wearable == null) _facts = OnboardingHealthFacts.fromPrefill(prefill);
    return HealthResult.granted(
      weightKg: prefill.weightKg,
      heightCm: prefill.heightCm,
      birthDate: prefill.birthDate,
      stepsToday: today.steps > 0 ? today.steps : null,
      lastSleep: today.sleepMinutes > 0
          ? Duration(minutes: today.sleepMinutes)
          : null,
      restingBpm: today.restingHeartRate,
    );
  }

  @override
  Future<PlanResult> createPlan(Map<String, dynamic> answers) async {
    final translated = OnboardingAnswerTranslator.translate(
      answers,
      health: _facts,
    );
    try {
      final analysis = await _onboarding.analyzeOnboardingAnswers(translated);
      return PlanResult.ready(
        OnboardingBlueprintBuilder.build(translated, analysis),
      );
    } on OnboardingException catch (e) {
      return PlanResult.failed(e.message);
    }
  }

  @override
  Future<bool> requestNotifications() => _notifications.requestPermission();

  Future<PaywallPrices> _loadPrices() async {
    await _signedIn.future;
    if (await _hasPremium()) throw StateError('Premium is already active');
    for (final wait in [..._priceRetries, null]) {
      final offers = await _premium.loadOffers();
      final yearly = _offerOf(offers, SubscriptionTerm.yearly);
      final monthly = _offerOf(offers, SubscriptionTerm.monthly);
      if (yearly != null && monthly != null) {
        return PaywallPrices(
          yearly: yearly.price,
          monthly: monthly.price,
          currencyCode: yearly.currencyCode,
          trialDays: await _trialDaysOf(yearly, monthly),
        );
      }
      if (wait == null || _disposed) break;
      await Future<void>.delayed(wait);
    }
    throw StateError('Store prices are not available');
  }

  Future<bool> _hasPremium() async {
    try {
      final subscription = await _premium.watchSubscription().first.timeout(
        _accessLimit,
      );
      return subscription?.hasAccess(DateTime.now()) ?? false;
    } catch (e) {
      debugPrint('onboarding premium check failed: ${e.runtimeType}');
      return _premiumAccess.hasAccess;
    }
  }

  static StoreOffer? _offerOf(List<StoreOffer> offers, SubscriptionTerm term) {
    for (final offer in offers) {
      if (offer.term == term) return offer;
    }
    return null;
  }

  Future<int> _trialDaysOf(StoreOffer yearly, StoreOffer monthly) async {
    final days = min(yearly.freeTrialDays ?? 0, monthly.freeTrialDays ?? 0);
    if (days <= 0) return 0;
    return await _premium.canStartTrial([yearly, monthly]) ? days : 0;
  }

  @override
  Future<PurchaseResult> purchase(PaywallPlan plan) => _purchased(
    () => _premium.subscribe(
      plan == PaywallPlan.yearly
          ? SubscriptionTerm.yearly
          : SubscriptionTerm.monthly,
    ),
    missing: _noPurchaseMessage,
  );

  @override
  Future<PurchaseResult> restorePurchases() =>
      _purchased(_premium.restore, missing: _noPurchaseMessage);

  @override
  Future<PurchaseResult> redeemStoreCode() =>
      _purchased(_premium.redeemOfferCode, missing: _redeemMessage);

  Future<PurchaseResult> _purchased(
    Future<SubscriptionEntity?> Function() action, {
    required String missing,
  }) async {
    try {
      final subscription = await action();
      if (subscription == null || !subscription.hasAccess(DateTime.now())) {
        return PurchaseResult.failed(missing);
      }
      _premiumAccess.apply(subscription);
      return PurchaseResult.success(
        subscription.term == SubscriptionTerm.monthly
            ? PaywallPlan.monthly
            : PaywallPlan.yearly,
      );
    } on PremiumException catch (e) {
      if (e.isCancelled) return const PurchaseResult.cancelled();
      return PurchaseResult.failed(e.isPending ? _pendingMessage : e.message);
    }
  }

  @override
  void openLink(OnboardingLink link) => unawaited(
    link == OnboardingLink.terms
        ? _legalLinks.openTerms()
        : _legalLinks.openPrivacy(),
  );

  @override
  void onProgress(Map<String, dynamic> progress) {
    final uid = _auth.currentUser?.uid;
    if (uid == null || _stage != OnboardingFlowStage.running) return;
    unawaited(
      _store.save(
        SavedOnboarding(uid: uid, progress: progress, health: _facts),
      ),
    );
  }

  @override
  void onExistingUser() {
    unawaited(_store.clear());
    _leaveTo(AppRouter.home);
  }

  @override
  void onUnderAge() => unawaited(_leaveUnderAge());

  Future<void> _leaveUnderAge() async {
    _setStage(OnboardingFlowStage.leaving);
    await _store.clear();
    try {
      await _authService.deleteAccount(needsAppleConfirmation: false);
    } on AuthException catch (e) {
      _setStage(OnboardingFlowStage.leaveFailed, failure: e.message);
      return;
    }
    _facts = OnboardingHealthFacts.empty;
    _flowMode.clearAccountMode();
    await _health.disconnect();
    await _auth.forgetRemovedAccount();
    _leaveTo(AppRouter.onboarding);
  }

  @override
  void onUnsupported() {
    if (_auth.currentUser == null) {
      _leaveTo(AppRouter.accountSetup);
      return;
    }
    _setStage(OnboardingFlowStage.unsupported);
  }

  @override
  void onFinished(OnboardingResult result) {
    _result = result;
    unawaited(_finish());
  }

  Future<void> _finish() async {
    final result = _result;
    if (result == null || _stage == OnboardingFlowStage.saving) return;
    _setStage(OnboardingFlowStage.saving);
    try {
      if (!_submitted) {
        await _onboarding.submitOnboardingAnswers(
          OnboardingAnswerTranslator.translate(
            result.answers,
            health: _facts,
            targetEdits: result.editedTargets,
            wearable: result.wearable,
          ),
        );
        _submitted = true;
      }
      await _onboarding.markWearablesStepDone(_health.isConnected);
    } on OnboardingException catch (e) {
      _setStage(OnboardingFlowStage.saveFailed, failure: e.message);
      return;
    }
    await _store.clear();
    _leaveTo(AppRouter.home);
  }

  void _setStage(OnboardingFlowStage stage, {String? failure}) {
    _stage = stage;
    _failure = failure;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
