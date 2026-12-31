enum PaywallPlan {
  yearly('year'),
  monthly('month');

  const PaywallPlan(this.id);

  final String id;

  static PaywallPlan fromId(Object? id) =>
      id == monthly.id ? PaywallPlan.monthly : PaywallPlan.yearly;
}

enum PromoMode {
  storeSheet('store'),
  off('off');

  const PromoMode(this.id);

  final String id;
}

class PaywallPrices {
  const PaywallPrices({
    required this.yearly,
    required this.monthly,
    required this.currencyCode,
    this.trialDays = 0,
  });

  static const String _rupee = 'INR';
  static const String _rupeeLocale = 'en-IN';

  final double yearly;
  final double monthly;
  final String currencyCode;
  final int trialDays;

  Map<String, Object?> toJson(String deviceLocale) => {
    'year': yearly,
    'month': monthly,
    'code': currencyCode,
    'trialDays': trialDays,
    'locale': currencyCode == _rupee ? _rupeeLocale : deviceLocale,
  };
}

class PurchaseResult {
  const PurchaseResult.success(PaywallPlan this.plan)
    : ok = true,
      cancelled = false,
      message = null;

  const PurchaseResult.cancelled()
    : ok = false,
      cancelled = true,
      plan = null,
      message = null;

  const PurchaseResult.failed([this.message])
    : ok = false,
      cancelled = false,
      plan = null;

  final bool ok;
  final bool cancelled;
  final PaywallPlan? plan;
  final String? message;

  Map<String, Object?> toJson() => {
    'ok': ok,
    'cancelled': cancelled,
    'plan': plan?.id,
    'message': message,
  };
}
