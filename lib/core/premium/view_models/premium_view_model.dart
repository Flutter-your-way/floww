import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/currency_formatter.dart';
import 'package:floww/config/utils/share/share_service.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/services/invoice_pdf_service.dart';
import 'package:floww/core/premium/services/invoice_preview_service.dart';
import 'package:floww/core/premium/services/premium_service.dart';

class PremiumViewModel extends ChangeNotifier {
  PremiumViewModel(
    this._service, [
    this._pdfService = const InvoicePdfService(),
    this._shareService = const ShareService(),
    this._access,
    this._previewService = const InvoicePreviewService(),
  ]) {
    _access?.addListener(_notify);
    _subscription = _service.watchSnapshot().listen(
      (snapshot) {
        _snapshot = snapshot;
        _isLoading = false;
        _errorMessage = null;
        _notify();
      },
      onError: (Object error) {
        debugPrint('premium watch failed: $error');
        _isLoading = false;
        _errorMessage = 'Could not load your subscription.';
        _notify();
      },
    );
    _lifecycle = AppLifecycleListener(onResume: _refreshFromStore);
    _refreshFromStore();
  }

  final PremiumService _service;
  late final AppLifecycleListener _lifecycle;
  final InvoicePdfService _pdfService;
  final ShareService _shareService;
  final PremiumAccessProvider? _access;
  final InvoicePreviewService _previewService;

  PremiumSnapshot _snapshot = PremiumService.catalog;
  StreamSubscription<PremiumSnapshot>? _subscription;
  PremiumTab _tab = PremiumTab.plan;
  bool _tabReverse = false;
  bool _isLoading = true;
  bool _isCancelling = false;
  bool _isExportingAll = false;
  bool _isSyncing = false;
  bool _awaitingStoreReturn = false;
  bool _disposed = false;
  String? _errorMessage;
  String? _busyInvoiceId;
  PremiumInvoiceAction? _busyAction;
  String? _previewId;
  InvoiceDocument? _previewDocument;
  List<Uint8List>? _previewPages;
  bool _isPreviewLoading = false;
  String? _previewError;
  String? _savedMessage;
  Timer? _savedNoticeTimer;

  String get title => 'Floww Premium';

  bool get isLoading => _isLoading && _confirmedSubscription == null;

  bool get isCancelling => _isCancelling;

  String? get errorMessage => _errorMessage;

  List<PremiumTab> get tabs => PremiumTab.values;

  PremiumTab get selectedTab => _tab;

  bool get tabReverse => _tabReverse;

  String tabLabel(PremiumTab tab) => switch (tab) {
    PremiumTab.plan => 'My Plan',
    PremiumTab.payments => 'Payments & Invoice',
  };

  bool get isPlanTab => _tab == PremiumTab.plan;

  SubscriptionEntity? get subscription {
    final stored = _snapshot.subscription;
    if (stored?.hasAccess(DateTime.now()) ?? false) return stored;
    return _confirmedSubscription ?? stored;
  }

  SubscriptionEntity? get _confirmedSubscription {
    final confirmed = _access?.subscription;
    if (confirmed == null || !confirmed.hasAccess(DateTime.now())) return null;
    return confirmed;
  }

  bool get isActive {
    final plan = subscription;
    return plan != null && plan.isActive && plan.hasAccess(DateTime.now());
  }

  bool get hasBillingIssue => subscription?.hasBillingIssue ?? false;

  bool get hasPlan => subscription != null;

  String get statusTitle => isActive
      ? "You're a Floww Pro!"
      : (hasPlan ? 'Premium Cancelled' : 'No Active Plan');

  String get statusMessage {
    if (isActive && hasBillingIssue) {
      return 'The App Store could not renew your plan. Update your payment '
          'method in App Store settings to keep Premium.';
    }
    if (isActive) {
      return 'All premium features are unlocked and active on your account.';
    }
    final plan = subscription;
    if (plan != null && plan.hasAccess(DateTime.now())) {
      return 'Auto-renew is off. Your plan stays active until the end of the '
          'current billing period.';
    }
    if (hasPlan) {
      return 'Your plan has ended. Resubscribe to unlock Premium again.';
    }
    return 'Upgrade to unlock WAVE coaching, adaptive plans and analytics.';
  }

  String? get statusActionLabel => isActive ? null : 'Upgrade to Premium';

  String get planDetailLabel {
    final plan = subscription;
    if (plan == null) return 'Current plan';
    if (isActive) return plan.planLabel;
    return 'Access until';
  }

  String get planDetailValue {
    final plan = subscription;
    if (plan == null) return 'Free plan';
    if (isActive) {
      final price = subscriptionPriceLabel;
      return price.isEmpty
          ? 'Active till ${AppDateUtils.monthDayYear(plan.renewsOn)}'
          : price;
    }
    return AppDateUtils.monthDayYear(plan.renewsOn);
  }

  String get subscriptionPriceLabel {
    final plan = subscription;
    if (plan == null || plan.price <= 0) return '';
    return '${CurrencyFormatter.forCurrency(plan.price, plan.currency)}'
        '${plan.periodLabel}';
  }

  String get featuresTitle =>
      isActive ? 'Your Active Features' : 'Premium Features';

  List<PremiumFeature> get features => _snapshot.features;

  String get renewalLabel {
    final plan = subscription;
    if (plan == null) return '';
    if (!isActive) {
      return 'Ends on · ${AppDateUtils.monthDayYear(plan.renewsOn)}';
    }
    final renews = 'Renews on · ${AppDateUtils.monthDayYear(plan.renewsOn)}';
    final price = subscriptionPriceLabel;
    return price.isEmpty ? renews : '$renews · $price';
  }

  bool get showsRenewal => subscription?.hasAccess(DateTime.now()) ?? false;

  String get cancelLabel => 'Manage Subscription';

  String get cancelTitle => 'Manage Subscription';

  String get cancelMessage {
    final plan = subscription;
    final until = plan == null
        ? 'the end of your billing period'
        : AppDateUtils.monthDayYear(plan.renewsOn);
    return 'Your plan is billed by $_storeName, so you can switch plans or '
        'cancel from your $_storeName subscriptions. If you cancel, you keep '
        'every premium feature until $until.';
  }

  bool get _isGooglePlay => Platform.isAndroid;

  InvoiceStore get _invoiceStore =>
      _isGooglePlay ? InvoiceStore.googlePlay : InvoiceStore.appStore;

  String get _storeName => _isGooglePlay ? 'Google Play' : 'the App Store';

  String get cancelConfirmLabel =>
      _isGooglePlay ? 'Open Google Play' : 'Open App Store';

  String get cancelDismissLabel => 'Keep Premium';

  PremiumPaymentsSummary? get paymentsSummary => _snapshot.paymentsSummary;

  bool get hasPayments => paymentsSummary != null;

  String get _paymentsCurrency =>
      _snapshot.invoices.firstOrNull?.currency ?? '';

  String get totalPaidLabel => CurrencyFormatter.forCurrency(
    paymentsSummary?.totalPaid ?? 0,
    _paymentsCurrency,
  );

  String get totalPaidCaption => 'Total paid to date';

  String get paymentCountLabel {
    final count = paymentsSummary?.paymentCount ?? 0;
    return '$count ${count == 1 ? 'payment' : 'payments'}';
  }

  String get paymentsSinceLabel {
    final since = paymentsSummary?.since;
    return since == null
        ? 'No payments yet'
        : 'Since ${AppDateUtils.shortMonthYear(since)}';
  }

  static const int recentInvoiceCount = 3;

  String get invoicesTitle => 'Payments & Invoice';

  String get allInvoicesPageTitle => 'Payments & Invoices';

  String get allInvoicesTitle => 'All Invoices';

  List<PremiumInvoiceItem> get recentInvoices =>
      invoices.take(recentInvoiceCount).toList();

  String get emptyPaymentsTitle => 'No payments yet';

  String get emptyPaymentsMessage =>
      'Invoices appear here once you start a Floww Premium plan.';

  List<PremiumInvoiceItem> get invoices => [
    for (final invoice in _snapshot.invoices)
      PremiumInvoiceItem(
        id: invoice.id,
        amountLabel: CurrencyFormatter.forCurrency(
          invoice.amount,
          invoice.currency,
        ),
        subtitle:
            '${invoice.planLabel} · '
            '${AppDateUtils.monthDayYear(invoice.paidAt)}',
        statusLabel: _statusOf(invoice),
        actionLabel: invoiceViewLabel,
        isDownloading: _busyInvoiceId == invoice.id,
      ),
  ];

  String get invoiceViewLabel => 'View';

  String _statusOf(SubscriptionInvoiceEntity invoice) => invoice.isRefunded
      ? 'Refunded'
      : invoice.isSimulated
      ? 'Sandbox'
      : (invoice.isPaid ? 'Paid' : 'Due');

  SubscriptionInvoiceEntity? _invoiceById(String id) =>
      _snapshot.invoices.where((entry) => entry.id == id).firstOrNull;

  String invoiceTitle(String id) => InvoicePdfService.invoiceNumber(id);

  String? invoiceCaption(String id) {
    final invoice = _invoiceById(id);
    if (invoice == null) return null;
    return '${AppDateUtils.monthDayYear(invoice.paidAt)} · '
        '${InvoicePdfService.amountLabel(invoice)}';
  }

  List<Uint8List>? invoicePreviewPages(String id) =>
      _previewId == id ? _previewPages : null;

  bool isInvoicePreviewLoading(String id) =>
      _previewId == id && _isPreviewLoading;

  String? invoicePreviewError(String id) =>
      _previewId == id ? _previewError : null;

  Future<void> loadInvoicePreview(String id) async {
    if (_previewId == id && (_isPreviewLoading || _previewPages != null)) {
      return;
    }
    final invoice = _invoiceById(id);
    _previewId = id;
    _previewDocument = null;
    _previewPages = null;
    _previewError = null;
    if (invoice == null) {
      _previewError = 'That invoice is no longer available.';
      _notify();
      return;
    }
    _isPreviewLoading = true;
    _notify();

    try {
      final document = await _pdfService.buildInvoice(
        invoice,
        customer: _service.customer,
        store: _invoiceStore,
      );
      final pages = await _previewService.rasterize(document.bytes);
      if (_previewId != id) return;
      _previewDocument = document;
      _previewPages = pages;
    } catch (e, stackTrace) {
      debugPrint('invoice preview failed: $e\n$stackTrace');
      if (_previewId != id) return;
      _previewError =
          'Could not preview this invoice. You can still '
          'download it below.';
    } finally {
      if (_previewId == id) _isPreviewLoading = false;
      _notify();
    }
  }

  void clearInvoicePreview() {
    _previewId = null;
    _previewDocument = null;
    _previewPages = null;
    _previewError = null;
    _isPreviewLoading = false;
  }

  String invoiceActionLabel(PremiumInvoiceAction action) => switch (action) {
    PremiumInvoiceAction.download => 'Download PDF',
    PremiumInvoiceAction.share => 'Share',
    PremiumInvoiceAction.open => 'Open',
  };

  PremiumInvoiceAction? busyInvoiceAction(String id) =>
      _busyInvoiceId == id ? _busyAction : null;

  String get exportInvoicesLabel => 'Export All Invoices';

  bool get isExportingAll => _isExportingAll;

  bool get isBusyWithPdf => _isExportingAll || _busyInvoiceId != null;

  String? get savedMessage => _savedMessage;

  String savedLocationLabel(SavedFileLocation location) => switch (location) {
    SavedFileLocation.downloads => 'Downloads › Floww',
    SavedFileLocation.appFolder when Platform.isAndroid =>
      'the Floww app folder',
    SavedFileLocation.appFolder => 'Files › On My iPhone › Floww',
  };

  Future<bool> downloadInvoice(String invoiceId) => _runInvoiceAction(
    invoiceId,
    PremiumInvoiceAction.download,
    (document) => _saveOnly(document, label: 'Invoice'),
  );

  Future<bool> shareInvoice(String invoiceId) => _runInvoiceAction(
    invoiceId,
    PremiumInvoiceAction.share,
    (document) => _shareService.shareFile(
      document.bytes,
      name: document.fileName,
      extension: InvoicePdfService.fileExtension,
      mimeType: InvoicePdfService.mimeType,
    ),
  );

  Future<bool> openInvoice(String invoiceId) =>
      _runInvoiceAction(invoiceId, PremiumInvoiceAction.open, (document) async {
        final file = await _shareService.writeTempFile(
          document.bytes,
          name: document.fileName,
          extension: InvoicePdfService.fileExtension,
        );
        await _shareService.openFile(
          file.path,
          mimeType: InvoicePdfService.mimeType,
        );
      });

  Future<bool> _runInvoiceAction(
    String invoiceId,
    PremiumInvoiceAction action,
    Future<void> Function(InvoiceDocument document) run,
  ) async {
    if (isBusyWithPdf) return false;

    final invoice = _invoiceById(invoiceId);
    if (invoice == null) {
      _errorMessage = 'That invoice is no longer available.';
      _notify();
      return false;
    }

    _busyInvoiceId = invoiceId;
    _busyAction = action;
    _errorMessage = null;
    _notify();

    try {
      final cached = _previewId == invoiceId ? _previewDocument : null;
      final document =
          cached ??
          await _pdfService.buildInvoice(
            invoice,
            customer: _service.customer,
            store: _invoiceStore,
          );
      await run(document);
      return true;
    } catch (e) {
      _errorMessage = _pdfErrorOf(e);
      return false;
    } finally {
      _busyInvoiceId = null;
      _busyAction = null;
      _notify();
    }
  }

  Future<bool> exportAllInvoices() async {
    if (isBusyWithPdf) return false;
    if (_snapshot.invoices.isEmpty) {
      _errorMessage = 'There are no invoices to export yet.';
      _notify();
      return false;
    }

    _isExportingAll = true;
    _errorMessage = null;
    _notify();

    try {
      final document = await _pdfService.buildStatement(
        _snapshot.invoices,
        customer: _service.customer,
        store: _invoiceStore,
      );
      await _save(document, label: 'Statement');
      return true;
    } catch (e) {
      _errorMessage = _pdfErrorOf(e);
      return false;
    } finally {
      _isExportingAll = false;
      _notify();
    }
  }

  Future<void> _saveOnly(
    InvoiceDocument document, {
    required String label,
  }) async {
    final saved = await _shareService.saveFile(
      document.bytes,
      name: document.fileName,
      extension: InvoicePdfService.fileExtension,
      failureMessage: 'Could not save the PDF. Please try again.',
    );
    _showSaved(
      '$label saved to ${savedLocationLabel(saved.location)} · ${saved.name}',
    );
    _notify();
  }

  Future<void> _save(InvoiceDocument document, {required String label}) async {
    final saved = await _shareService.saveFile(
      document.bytes,
      name: document.fileName,
      extension: InvoicePdfService.fileExtension,
      failureMessage: 'Could not save the PDF. Please try again.',
    );
    _showSaved(
      '$label saved to ${savedLocationLabel(saved.location)} · ${saved.name}',
    );

    try {
      await _shareService.openFile(
        saved.path,
        mimeType: InvoicePdfService.mimeType,
      );
    } on ShareException catch (error) {
      _errorMessage = error.message;
    }
  }

  void _showSaved(String message) {
    _savedNoticeTimer?.cancel();
    _savedMessage = message;
    _savedNoticeTimer = Timer(AppMotion.notice, () {
      _savedMessage = null;
      _notify();
    });
  }

  void dismissSavedMessage() {
    if (_savedMessage == null) return;
    _savedNoticeTimer?.cancel();
    _savedMessage = null;
    _notify();
  }

  String _pdfErrorOf(Object error) => switch (error) {
    InvoicePdfException(:final message) => message,
    ShareException(:final message) => message,
    _ => 'Could not create the PDF. Please try again.',
  };

  String get paymentMethodTitle => 'Payment Method';

  bool get _isSandbox => subscription?.isSimulated ?? false;

  String get paymentMethodLabel => _paymentMethodFor(sandbox: _isSandbox);

  String _paymentMethodFor({required bool sandbox}) =>
      switch ((_isGooglePlay, sandbox)) {
        (true, true) => 'Google Play Test',
        (true, false) => 'Google Play',
        (false, true) => 'App Store Sandbox',
        (false, false) => 'App Store',
      };

  String get paymentMethodExpiryLabel => switch ((_isGooglePlay, _isSandbox)) {
    (true, true) =>
      'Test purchase with a license tester account · no real charge',
    (true, false) => 'Billed securely to your Google account',
    (false, true) => 'Test purchase with a sandbox Apple ID · no real charge',
    (false, false) => 'Billed securely to your Apple ID',
  };

  String get paymentMethodActionLabel => 'Manage';

  Future<void> openManageSubscription() async {
    _awaitingStoreReturn = true;
    final opened = await _service.openManageSubscription();
    if (opened) return;
    _awaitingStoreReturn = false;
    _errorMessage = 'Could not open $_storeName subscriptions.';
    _notify();
  }

  Future<void> _refreshFromStore() async {
    if (_isSyncing || _service.userId == null) return;
    _isSyncing = true;
    try {
      await _service.sync(
        failureMessage: 'Could not refresh your subscription.',
      );
    } on PremiumException catch (e) {
      if (_awaitingStoreReturn) {
        _errorMessage = e.message;
        _notify();
      }
    } finally {
      _isSyncing = false;
      _awaitingStoreReturn = false;
    }
  }

  void selectTab(PremiumTab tab) {
    if (_tab == tab) return;
    _tabReverse = tab.index < _tab.index;
    _tab = tab;
    _notify();
  }

  Future<bool> cancelSubscription() async {
    if (!hasPlan || _isCancelling) return false;
    _isCancelling = true;
    _errorMessage = null;
    _notify();
    try {
      await openManageSubscription();
      return true;
    } finally {
      _isCancelling = false;
      _notify();
    }
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _access?.removeListener(_notify);
    _savedNoticeTimer?.cancel();
    _subscription?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }
}
