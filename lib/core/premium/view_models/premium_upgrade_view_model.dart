import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_subscription.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/currency_formatter.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/models/store_offer.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/services/premium_service.dart';

class PremiumUpgradeViewModel extends ChangeNotifier {
  PremiumUpgradeViewModel(this._service, [this._access]) {
    loadOffers();
  }

  static const int _monthsPerYear = 12;
  static const String _offersErrorMessage =
      'Plans could not be loaded from the store. Check your connection '
      'and try again.';
  static const String _offersErrorTitle = 'Plans unavailable';
  static const String _purchaseErrorTitle = 'Purchase unavailable';
  static const String _restoreErrorTitle = 'Restore unavailable';
  static const int _percent = 100;
  static const String _pricePlaceholder = '—';

  String get _termUnavailableMessage =>
      'The ${tabLabel(_term).toLowerCase()} plan is not available in the '
      'store right now. Try another plan or check back shortly.';

  final PremiumService _service;
  final PremiumAccessProvider? _access;

  SubscriptionTerm _term = SubscriptionTerm.yearly;
  Map<SubscriptionTerm, StoreOffer> _offers = const {};
  bool _isLoadingOffers = true;
  bool _isPurchasing = false;
  bool _isRestoring = false;
  bool _disposed = false;
  SubscriptionEntity? _purchased;
  String? _errorMessage;
  String _errorTitle = _purchaseErrorTitle;
  String? _noticeMessage;
  bool _restoreFoundNothing = false;

  String get title => 'Upgrade to Premium';

  List<SubscriptionTerm> get terms => SubscriptionTerm.values;

  SubscriptionTerm get selectedTerm => _term;

  PremiumPlan get plan => _service.planFor(_term);

  StoreOffer? get _offer => _offers[_term];

  bool get isLoadingOffers => _isLoadingOffers;

  bool get hasStoreOffers => _offers.isNotEmpty;

  StoreOffer? offerFor(SubscriptionTerm term) => _offers[term];

  int? get yearlySavingsPercent => _yearlySavingsPercent;

  String tabLabel(SubscriptionTerm term) => _service.planFor(term).tabLabel;

  String? tabBadgeLabel(SubscriptionTerm term) {
    if (term != SubscriptionTerm.yearly) return null;
    final percent = _yearlySavingsPercent;
    return percent != null && percent > 0 ? 'Save $percent%' : null;
  }

  int? get _yearlySavingsPercent {
    final monthly = _offers[SubscriptionTerm.monthly]?.price;
    final yearly = _offers[SubscriptionTerm.yearly]?.price;
    if (monthly == null || yearly == null || monthly <= 0) return null;
    final fullYear = monthly * _monthsPerYear;
    return ((fullYear - yearly) / fullYear * _percent).round();
  }

  String get priceLabel => _offer?.priceLabel ?? _pricePlaceholder;

  String get periodLabel => plan.periodLabel;

  double? get priceAmount => _offer?.price;

  String priceLabelFor(double amount) {
    final offer = _offer;
    if (offer == null) return priceLabel;
    return CurrencyFormatter.likeStore(
      amount,
      offer.currencyCode,
      storeLabel: offer.priceLabel,
    );
  }

  String? get highlightLabel => plan.highlightLabel;

  String? get savingsLabel =>
      _term == SubscriptionTerm.yearly ? _yearlySavingsLabel : null;

  bool get reservesSavingsSpace =>
      _term != SubscriptionTerm.yearly && _yearlySavingsLabel != null;

  String? get _yearlySavingsLabel {
    final monthly = _offers[SubscriptionTerm.monthly];
    final yearly = _offers[SubscriptionTerm.yearly];
    if (monthly == null || yearly == null) return null;
    if (monthly.currencyCode != yearly.currencyCode) return null;

    final savings = monthly.price * _monthsPerYear - yearly.price;
    if (savings <= 0) return null;
    final currency = yearly.currencyCode;
    final perMonth = CurrencyFormatter.likeStore(
      yearly.price / _monthsPerYear,
      currency,
      storeLabel: yearly.priceLabel,
    );
    final saved = CurrencyFormatter.likeStore(
      savings,
      currency,
      storeLabel: yearly.priceLabel,
    );
    return 'Just $perMonth/month · Save $saved';
  }

  String get planEyebrow => 'FLOWW PREMIUM';

  String get planTitle => 'Unlock your full Floww';

  List<PremiumFeature> get features => PremiumService.features;

  String get ctaLabel {
    final trial = _offer?.freeTrialLabel;
    return trial == null ? plan.ctaLabel : 'Start ${_capitalized(trial)}';
  }

  String get footnoteLabel {
    final offer = _offer;
    if (offer == null) return 'Cancel anytime · No commitment';
    final price = '${offer.priceLabel}${plan.periodLabel}';
    final renewal = offer.freeTrialLabel == null ? price : 'Then $price';
    return '$renewal · Auto-renews · Cancel anytime';
  }

  String get restoreLabel => 'Restore Purchases';

  String get termsLabel => 'Terms of Use';

  String get privacyLabel => 'Privacy Policy';

  Uri get termsUri => Uri.parse(AppSubscription.termsUrl);

  Uri? get privacyUri => AppSubscription.privacyUrl.isEmpty
      ? null
      : Uri.parse(AppSubscription.privacyUrl);

  bool get hasPrivacyLink => privacyUri != null;

  void openTerms() => _service.openLink(termsUri);

  void openPrivacy() {
    final uri = privacyUri;
    if (uri != null) _service.openLink(uri);
  }

  bool get isPurchasing => _isPurchasing;

  bool get isRestoring => _isRestoring;

  bool get isBusy => _isPurchasing || _isRestoring;

  String? get errorMessage => _errorMessage;

  String get errorTitle => _errorTitle;

  String? get noticeMessage => _noticeMessage;

  String get noticeTitle => 'Payment pending';

  bool get restoreFoundNothing => _restoreFoundNothing;

  String get restoreMissingTitle => 'No purchase found';

  String get restoreMissingMessage =>
      'We couldn\'t find an active Floww Premium purchase for this store '
      'account. Make sure you\'re signed in with the account you subscribed '
      'with, then try again.';

  SubscriptionEntity? get purchased => _purchased;

  String get successTitle => 'Welcome to Premium';

  String get successMessage => 'Every WAVE feature is now unlocked for you.';

  String get successActionLabel => "Let's go";

  String? get skipLabel => null;

  String get unlockedTitle => 'Unlocked for you';

  String get memberCardBrand => 'FLOWW PREMIUM';

  String get memberName => _service.customer.displayName;

  String get memberPlanLabel => tabLabel(_purchased?.term ?? _term);

  String get memberSinceCaption => 'MEMBER SINCE';

  String get memberSinceLabel => AppDateUtils.monthYear(
    _purchased?.startedAt ?? DateTime.now(),
  ).toUpperCase();

  void selectTerm(SubscriptionTerm term) {
    if (_term == term) return;
    _term = term;
    _notify();
  }

  Future<void> loadOffers() async {
    _isLoadingOffers = true;
    _notify();
    final offers = await _service.loadOffers();
    _offers = {for (final offer in offers) offer.term: offer};
    _isLoadingOffers = false;
    if (_offers.isEmpty) {
      _errorMessage = _offersErrorMessage;
      _errorTitle = _offersErrorTitle;
    } else if (_errorMessage == _offersErrorMessage) {
      _errorMessage = null;
    }
    _notify();
  }

  Future<SubscriptionEntity?> purchase() async {
    if (isBusy) return null;
    if (_offer == null) {
      await loadOffers();
      if (_offer == null) {
        if (hasStoreOffers) {
          _errorMessage = _termUnavailableMessage;
          _errorTitle = _purchaseErrorTitle;
          _notify();
        }
        return null;
      }
    }
    _isPurchasing = true;
    _errorMessage = null;
    _noticeMessage = null;
    _notify();

    try {
      final purchased = await _service.subscribe(_term);
      _purchased = purchased;
      _access?.apply(purchased);
      return purchased;
    } on PremiumException catch (e) {
      if (e.isPending) {
        _noticeMessage = e.message;
      } else if (!e.isCancelled) {
        _errorMessage = e.message;
        _errorTitle = _purchaseErrorTitle;
      }
      return null;
    } finally {
      _isPurchasing = false;
      _notify();
    }
  }

  Future<SubscriptionEntity?> restore() async {
    if (isBusy) return null;
    _isRestoring = true;
    _restoreFoundNothing = false;
    _errorMessage = null;
    _noticeMessage = null;
    _notify();

    try {
      final restored = await _service.restore();
      if (restored != null && restored.hasAccess(DateTime.now())) {
        _purchased = restored;
        _access?.apply(restored);
        return restored;
      }
      _restoreFoundNothing = true;
      return null;
    } on PremiumException catch (e) {
      if (!e.isCancelled) {
        _errorMessage = e.message;
        _errorTitle = _restoreErrorTitle;
      }
      return null;
    } finally {
      _isRestoring = false;
      _notify();
    }
  }

  void dismissError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _notify();
  }

  void dismissNotice() {
    if (_noticeMessage == null) return;
    _noticeMessage = null;
    _notify();
  }

  String _capitalized(String text) =>
      text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
