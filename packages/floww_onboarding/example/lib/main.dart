import 'package:floww_onboarding/floww_onboarding.dart';
import 'package:flutter/material.dart';

/// Run this first, before you connect anything: it shows the whole onboarding
/// with pretend answers.  cd example && flutter create . && flutter run --profile
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlowwOnboarding.warmUp();
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Demo()));
}

class Demo extends StatefulWidget {
  const Demo({super.key});

  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  late final _handler = DemoHandler(
    onDone: (text) => setState(() => _text = text),
  );
  final _prices = Future.value(const FlowwPrices(
    yearly: 3999,
    monthly: 499,
    currencyCode: 'INR',
    trialDays: 7,
  ));
  String? _text;

  @override
  Widget build(BuildContext context) {
    final text = _text;
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
      body: text == null
          ? FlowwOnboarding(handler: _handler, prices: _prices)
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child:
                    Text(text, style: const TextStyle(color: Colors.white)),
              ),
            ),
    );
  }
}

class DemoHandler extends FlowwOnboardingHandler {
  DemoHandler({required this.onDone});

  final void Function(String text) onDone;

  Future<void> _wait() => Future<void>.delayed(const Duration(seconds: 1));

  @override
  Future<SignInResult> signIn(SignInRequest request) async {
    await _wait();
    return SignInResult.success(email: request.email ?? 'demo@example.com');
  }

  @override
  Future<String?> resetPassword(String email) async => null;

  @override
  Future<HealthResult> connectHealth({String? wearable}) async {
    await _wait();
    return const HealthResult.granted(
      weightKg: 72,
      heightCm: 176,
      stepsToday: 8214,
      lastSleep: Duration(hours: 7, minutes: 26),
      restingBpm: 58,
    );
  }

  @override
  Future<PlanResult> createPlan(Map<String, dynamic> answers) async {
    await _wait();
    return const PlanResult.ready(
      FlowwBlueprint(
        programName: 'Demo program',
        split: 'Upper Lower',
        daysPerWeek: 4,
        optionalDays: 1,
        week1Volume: 80,
        week1Label: '80% volume',
        score: 72,
        scoreReason: 'Demo numbers. Your app sends the real ones.',
        calories:
            FlowwTarget(value: 2100, min: 1800, max: 2400, why: 'Demo target.'),
        proteinG:
            FlowwTarget(value: 140, min: 110, max: 180, why: 'Demo target.'),
        waterLiters: FlowwTarget(value: 2.6, min: 2, max: 4, why: 'Demo target.'),
        sleepHours: FlowwTarget(value: 8, min: 7, max: 9, why: 'Demo target.'),
        steps:
            FlowwTarget(value: 9000, min: 5000, max: 12000, why: 'Demo target.'),
      ),
    );
  }

  @override
  Future<bool> requestNotifications() async => true;

  @override
  Future<PromoResult> checkPromo(String code, FlowwPlan selected) async {
    await _wait();
    return switch (code) {
      'FLOWW30' => const PromoResult.valid(PromoOffer.percentOff(
          percent: 30, plan: FlowwPlan.yearly, price: 2799)),
      'COACH50' => const PromoResult.valid(PromoOffer.percentOff(
          percent: 50, plan: FlowwPlan.monthly, months: 3, price: 249)),
      'WAVEFREE' => const PromoResult.valid(
          PromoOffer.free(amount: 3, unit: PromoUnit.month)),
      'NEWYEAR25' => const PromoResult.invalid('This code has ended.'),
      _ => const PromoResult.invalid(),
    };
  }

  @override
  Future<PurchaseResult> purchase(FlowwPlan plan, {String? promoCode}) async {
    await _wait();
    return PurchaseResult.success(plan);
  }

  @override
  Future<PurchaseResult> restorePurchases() async =>
      const PurchaseResult.failed();

  @override
  void openLink(FlowwLink link) => debugPrint('Open ${link.name}');

  @override
  void onUnderAge() => onDone('Under 18');

  @override
  void onExistingUser() => onDone('Existing user');

  @override
  void onUnsupported() => onDone('This phone needs an update first.');

  @override
  void onFinished(FlowwOnboardingResult result) => onDone(
      'Subscribed: ${result.subscribed}\n\n${result.answers.entries.map((e) => '${e.key}: ${e.value}').join('\n')}');
}
