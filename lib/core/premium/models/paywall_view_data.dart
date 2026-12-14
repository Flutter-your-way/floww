import 'package:flutter/widgets.dart';

import 'package:floww/config/entities/subscription_entity.dart';

class PaywallPlanOption {
  const PaywallPlanOption({
    required this.term,
    required this.title,
    required this.priceLabel,
    required this.caption,
    this.badge,
  });

  final SubscriptionTerm term;
  final String title;
  final String priceLabel;
  final String caption;
  final String? badge;
}

class PaywallTimelineStep {
  const PaywallTimelineStep({
    required this.icon,
    required this.label,
    required this.title,
    required this.caption,
  });

  final IconData icon;
  final String label;
  final String title;
  final String caption;
}
