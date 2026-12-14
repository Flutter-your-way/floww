import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/utils/formatters/currency_formatter.dart';
import 'package:floww/core/premium/models/paywall_view_data.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/services/premium_service.dart';
import 'package:floww/core/premium/view_models/premium_upgrade_view_model.dart';

class OnboardingPaywallViewModel extends PremiumUpgradeViewModel {
  OnboardingPaywallViewModel(this._premium, [PremiumAccessProvider? access])
    : super(_premium, access) {
    selectTerm(SubscriptionTerm.yearly);
  }

  final PremiumService _premium;

  static const int _monthsPerYear = 12;

  String get eyebrow => 'FLOWW PREMIUM';

  String get _firstName {
    final name = _premium.customer.name.trim();
    if (name.isEmpty) return '';
    return name.split(' ').first;
  }

  String get headline {
    final name = _firstName;
    return name.isEmpty ? 'Your plan is ready' : '$name, your plan is ready';
  }

  String get subtitle =>
      'Unlock WAVE so your plan adapts to your sleep, recovery and meals '
      'every single day.';

  String get plansTitle => 'Choose your plan';

  String get featuresTitle => 'Everything in Premium';

  String get closeLabel => 'Not now';

  @override
  String get successTitle => 'Welcome to Premium';

  @override
  String get successMessage =>
      'WAVE is fully unlocked. Your plan adapts from today.';

  @override
  String get successActionLabel => 'Start my plan';

  List<PaywallPlanOption> get planOptions => [
    for (final term in terms.reversed) _optionFor(term),
  ];

  PaywallPlanOption _optionFor(SubscriptionTerm term) {
    final offer = offerFor(term);
    final plan = _premium.planFor(term);
    return PaywallPlanOption(
      term: term,
      title: plan.tabLabel,
      priceLabel: offer == null
          ? '—'
          : '${offer.priceLabel}${plan.periodLabel}',
      caption: _captionFor(term),
      badge: tabBadgeLabel(term),
    );
  }

  String _captionFor(SubscriptionTerm term) {
    final offer = offerFor(term);
    if (term == SubscriptionTerm.monthly || offer == null) {
      return term == SubscriptionTerm.monthly
          ? 'Billed monthly'
          : 'Billed yearly';
    }
    final perMonth = CurrencyFormatter.forCurrency(
      offer.price / _monthsPerYear,
      offer.currencyCode,
    );
    return 'Only $perMonth/mo, billed yearly';
  }

  int? get _trialDays => offerFor(selectedTerm)?.freeTrialDays;

  bool get hasTrial => (_trialDays ?? 0) > 0;

  String get timelineTitle => 'How your free trial works';

  List<PaywallTimelineStep> get timeline {
    final days = _trialDays;
    final offer = offerFor(selectedTerm);
    if (days == null || days <= 0 || offer == null) return const [];
    return [
      const PaywallTimelineStep(
        icon: AppIcons.premium,
        label: 'Today',
        title: 'Full Premium unlocked',
        caption: 'WAVE coaching, AI food scan and adaptive workouts.',
      ),
      if (days > 1)
        PaywallTimelineStep(
          icon: AppIcons.wave,
          label: 'Day 1–$days',
          title: 'WAVE learns you',
          caption: 'Your plan tunes itself to every log and check-in.',
        ),
      PaywallTimelineStep(
        icon: AppIcons.calendar,
        label: 'Day $days',
        title: 'Your plan begins',
        caption:
            'Billed ${offer.priceLabel}${plan.periodLabel}. '
            'Cancel anytime before, no charge.',
      ),
    ];
  }
}
