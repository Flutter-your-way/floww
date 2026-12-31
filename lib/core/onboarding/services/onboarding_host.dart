import 'package:floww/core/onboarding/models/health_result.dart';
import 'package:floww/core/onboarding/models/onboarding_paywall.dart';
import 'package:floww/core/onboarding/models/onboarding_result.dart';
import 'package:floww/core/onboarding/models/onboarding_sign_in.dart';
import 'package:floww/core/onboarding/models/plan_blueprint.dart';

abstract interface class OnboardingHost {
  Future<PaywallPrices> get prices;

  PromoMode get promoMode;

  Map<String, dynamic>? get savedProgress;

  bool get alreadySignedIn;

  Future<SignInResult> signIn(SignInRequest request);

  Future<String?> resetPassword(String email);

  Future<HealthResult> connectHealth({String? wearable});

  Future<PlanResult> createPlan(Map<String, dynamic> answers);

  Future<bool> requestNotifications();

  Future<PurchaseResult> purchase(PaywallPlan plan);

  Future<PurchaseResult> restorePurchases();

  Future<PurchaseResult> redeemStoreCode();

  void openLink(OnboardingLink link);

  void onProgress(Map<String, dynamic> progress);

  void onExistingUser();

  void onUnderAge();

  void onUnsupported();

  void onFinished(OnboardingResult result);
}
