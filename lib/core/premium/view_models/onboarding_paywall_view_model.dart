import 'package:floww/core/premium/view_models/premium_upgrade_view_model.dart';

class OnboardingPaywallViewModel extends PremiumUpgradeViewModel {
  OnboardingPaywallViewModel(super.service, [super.access]);

  @override
  String get successMessage =>
      'WAVE is fully unlocked. Your plan adapts from today.';

  @override
  String get successActionLabel => 'Start my plan';

  @override
  String get skipLabel => 'Not now';
}
