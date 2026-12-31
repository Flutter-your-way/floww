import 'models.dart';

/// The real world behind the onboarding: your accounts, health data, store and
/// navigation. Extend this and connect each method to your own service.
///
/// Every method may take as long as it needs, the screen shows that it is
/// working. If a method throws, the person sees a short "please try again".
abstract class FlowwOnboardingHandler {
  const FlowwOnboardingHandler();

  /// Google, Apple, or email and password.
  Future<SignInResult> signIn(SignInRequest request);

  /// Send the reset email. Return null when it went out, or a message to show.
  /// Do not say whether an account exists.
  Future<String?> resetPassword(String email);

  /// Show the Apple Health or Health Connect permission and read what you can.
  /// Called on "Can I read Apple Health?" and again on the wearables screen,
  /// where [wearable] is what the person wears.
  Future<HealthResult> connectHealth({String? wearable});

  Future<PlanResult> createPlan(Map<String, dynamic> answers);

  /// Show the system notification permission. True when it was allowed.
  Future<bool> requestNotifications();

  /// Buy through the store. [promoCode] is one [checkPromo] said yes to, so buy
  /// the matching store offer.
  Future<PurchaseResult> purchase(FlowwPlan plan, {String? promoCode});

  /// Restore purchases. Name the plan in [PurchaseResult.success].
  Future<PurchaseResult> restorePurchases();

  /// [PromoMode.ticket]: what is this code worth? Ask your server, never keep a
  /// list of codes in the app.
  Future<PromoResult> checkPromo(String code, FlowwPlan selected) async =>
      const PromoResult.invalid();

  /// [PromoMode.storeSheet]: open the App Store's code sheet and wait for the
  /// result.
  Future<PurchaseResult> redeemStoreCode() async =>
      const PurchaseResult.cancelled();

  /// Speech to text for "What made you start today?". Only used when
  /// `FlowwOnboarding.dictation` is true. Return null when nothing was heard.
  Future<String?> dictate() async => null;

  /// The person tapped the microphone again, or left the screen.
  void stopDictation() {}

  /// Open your Terms or Privacy Policy.
  void openLink(FlowwLink link);

  /// After every new screen. Save it if people should be able to carry on later.
  void onProgress(FlowwProgress progress) {}

  /// Signed in with [SignInResult.existingUser]: go to your home screen.
  void onExistingUser() {}

  /// Under 18, and Close was tapped. Leave the onboarding and delete anything
  /// saved: the screen promises that nothing is kept.
  void onUnderAge();

  /// The end: "Start my plan", or the paywall was closed.
  void onFinished(FlowwOnboardingResult result);

  /// The phone's web engine is too old for this design (before iOS 16.4, or
  /// Android System WebView 111). Show your simple sign-up instead.
  void onUnsupported() {}
}
