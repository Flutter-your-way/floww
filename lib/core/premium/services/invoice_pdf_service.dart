import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/constants/app_subscription.dart';
import 'package:floww/config/entities/subscription_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/formatters/currency_formatter.dart';
import 'package:floww/core/premium/models/premium_customer.dart';

class InvoiceDocument {
  const InvoiceDocument({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}

enum InvoiceStore { appStore, googlePlay }

extension InvoiceStoreLabels on InvoiceStore {
  String get billingName => switch (this) {
    InvoiceStore.appStore => 'Apple App Store',
    InvoiceStore.googlePlay => 'Google Play Billing',
  };

  String get shortName => switch (this) {
    InvoiceStore.appStore => 'the App Store',
    InvoiceStore.googlePlay => 'Google Play',
  };

  String get manageUrl => switch (this) {
    InvoiceStore.appStore => AppSubscription.appleManageUrl,
    InvoiceStore.googlePlay => AppSubscription.googleManageUrl,
  };

  String get manageSteps => switch (this) {
    InvoiceStore.appStore =>
      'Settings > Apple ID > Subscriptions > Floww Premium',
    InvoiceStore.googlePlay =>
      'Google Play > Profile > Payments & subscriptions > Subscriptions',
  };
}

class InvoicePdfException implements Exception {
  InvoicePdfException(this.message);

  final String message;

  @override
  String toString() => message;
}

class InvoicePdfService {
  const InvoicePdfService();

  static const String fileExtension = '.pdf';
  static const String mimeType = 'application/pdf';
  static const String brandName = 'FLOWW';
  static const String brandTagline = 'WAVE - AI Fitness Coaching';
  static const String invoicePrefix = 'INV-';
  static const int invoiceNumberLength = 8;

  static const String itemTitle = 'Floww Premium';
  static const String itemSummary =
      'WAVE AI coaching, adaptive workouts, AI food scan and advanced '
      'analytics.';
  static const String thanksLine = 'Thanks for training with Floww.';

  static const PdfColor _night = PdfColor.fromInt(0xFF0A0A0A);
  static const PdfColor _nightSoft = PdfColor.fromInt(0xFF1A1D16);
  static const PdfColor _ink = PdfColor.fromInt(0xFF0A0A0A);
  static const PdfColor _inkSubtle = PdfColor.fromInt(0xFF6B6B6B);
  static const PdfColor _inkFaint = PdfColor.fromInt(0xFF9A9A9A);
  static const PdfColor _paper = PdfColor.fromInt(0xFFFFFFFF);
  static const PdfColor _accent = PdfColor.fromInt(0xFFC3FF3D);
  static const PdfColor _accentInk = PdfColor.fromInt(0xFF3D5A00);
  static const PdfColor _rule = PdfColor.fromInt(0xFFE6E6E6);
  static const PdfColor _surface = PdfColor.fromInt(0xFFF5F6F2);

  static const double _displaySize = 26;
  static const double _titleSize = 20;
  static const double _headingSize = 12;
  static const double _bodySize = 10;
  static const double _captionSize = 8;
  static const double _gutter = 36;
  static const double _gap = 8;
  static const double _blockGap = 24;
  static const double _logoSize = 34;
  static const double _footerLogoSize = 14;
  static const double _radius = 8;
  static const double _pillRadius = 9;
  static const double _bandPadding = 22;

  static String invoiceNumber(String id) {
    final trimmed = id.replaceAll('-', '');
    final take = trimmed.length < invoiceNumberLength
        ? trimmed.length
        : invoiceNumberLength;
    return '$invoicePrefix${trimmed.substring(0, take).toUpperCase()}';
  }

  static String invoiceFileName(SubscriptionInvoiceEntity invoice) =>
      'floww_invoice_${AppDateUtils.dateKey(invoice.paidAt)}'
      '_${invoiceNumber(invoice.id).toLowerCase()}';

  static String statementFileName(DateTime generatedOn) =>
      'floww_payment_statement_${AppDateUtils.dateKey(generatedOn)}';

  static String billingPeriod(SubscriptionInvoiceEntity invoice) {
    final term = SubscriptionTermFields.fromPlanId(invoice.planId);
    final end = term.periodEndFrom(invoice.paidAt);
    return '${AppDateUtils.monthDayYear(invoice.paidAt)} to '
        '${AppDateUtils.monthDayYear(end)}';
  }

  static String amountLabel(SubscriptionInvoiceEntity invoice) =>
      CurrencyFormatter.withCode(invoice.amount, invoice.currency);

  Future<pw.Widget?> _logo(double size) async {
    try {
      final svg = await rootBundle.loadString(AppImages.appIconSvg);
      return pw.SvgImage(svg: svg, width: size, height: size);
    } catch (e) {
      debugPrint('invoice logo unavailable: $e');
      return null;
    }
  }

  Future<InvoiceDocument> buildInvoice(
    SubscriptionInvoiceEntity invoice, {
    required PremiumCustomer customer,
    InvoiceStore store = InvoiceStore.appStore,
  }) async {
    final logo = await _logo(_logoSize);
    final footerLogo = await _logo(_footerLogoSize);
    final paid = invoice.isPaid && !invoice.isRefunded;
    final document = pw.Document(title: invoiceNumber(invoice.id));

    document.addPage(
      pw.Page(
        pageTheme: _pageTheme(pw.EdgeInsets.zero),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _band(
              logo: logo,
              label: 'INVOICE',
              reference: invoiceNumber(invoice.id),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(horizontal: _gutter),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  pw.SizedBox(height: _blockGap),
                  _metaRow(
                    [
                      ('Invoice number', invoiceNumber(invoice.id)),
                      ('Issue date', AppDateUtils.monthDayYear(invoice.paidAt)),
                      ('Billing period', billingPeriod(invoice)),
                    ],
                    status: _statusLabel(invoice),
                    statusFilled: paid,
                  ),
                  pw.SizedBox(height: _blockGap),
                  _parties(customer, store),
                  pw.SizedBox(height: _blockGap),
                  _itemTable(invoice),
                  pw.SizedBox(height: _blockGap - _gap),
                  _totals(
                    rows: [('Subtotal', amountLabel(invoice))],
                    label: paid ? 'Total paid' : 'Amount due',
                    value: amountLabel(invoice),
                  ),
                  pw.SizedBox(height: _blockGap),
                  _paymentDetails(invoice, store),
                ],
              ),
            ),
            pw.Spacer(),
            _footer(
              logo: footerLogo,
              notes: [invoice.isSimulated ? _sandboxNote : _liveNote(store)],
            ),
          ],
        ),
      ),
    );

    return _save(document, invoiceFileName(invoice));
  }

  Future<InvoiceDocument> buildStatement(
    List<SubscriptionInvoiceEntity> invoices, {
    required PremiumCustomer customer,
    DateTime? generatedOn,
    InvoiceStore store = InvoiceStore.appStore,
  }) async {
    if (invoices.isEmpty) {
      throw InvoicePdfException('There are no invoices to export yet.');
    }

    final logo = await _logo(_logoSize);
    final footerLogo = await _logo(_footerLogoSize);
    final issuedOn = generatedOn ?? DateTime.now();
    final ordered = [...invoices]..sort((a, b) => b.paidAt.compareTo(a.paidAt));
    final paid = ordered
        .where((invoice) => invoice.isPaid && !invoice.isRefunded)
        .toList();
    final total = paid.fold(0.0, (sum, invoice) => sum + invoice.amount);
    final currency = ordered.first.currency;
    final since = ordered.last.paidAt;
    final totalLabel = CurrencyFormatter.withCode(total, currency);
    final countLabel =
        '${paid.length} ${paid.length == 1 ? 'payment' : 'payments'}';

    final document = pw.Document(title: 'Floww Payment Statement');

    document.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(const pw.EdgeInsets.only(bottom: _gutter)),
        header: (context) => context.pageNumber == 1
            ? _band(logo: logo, label: 'STATEMENT', reference: countLabel)
            : pw.SizedBox(height: _gutter),
        footer: (context) => _pageFooter(context),
        build: (context) => [
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: _gutter),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.SizedBox(height: _blockGap),
                _metaRow([
                  ('Generated', AppDateUtils.monthDayYear(issuedOn)),
                  ('Member since', AppDateUtils.shortMonthYear(since)),
                  ('Payments', countLabel),
                ]),
                pw.SizedBox(height: _blockGap),
                _parties(customer, store),
                pw.SizedBox(height: _blockGap),
                _statementTable(ordered),
                pw.SizedBox(height: _blockGap - _gap),
                _totals(
                  rows: [('Payments', countLabel)],
                  label: 'Total paid to date',
                  value: totalLabel,
                ),
                pw.SizedBox(height: _blockGap),
                _footer(
                  logo: footerLogo,
                  notes: [
                    'All payments were billed through ${store.billingName}.',
                    if (ordered.any((invoice) => invoice.isSimulated))
                      _sandboxNote
                    else
                      _liveNote(store),
                  ],
                  padded: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return _save(document, statementFileName(issuedOn));
  }

  pw.PageTheme _pageTheme(pw.EdgeInsets margin) => pw.PageTheme(
    pageFormat: PdfPageFormat.a4,
    margin: margin,
    buildBackground: (context) =>
        pw.FullPage(ignoreMargins: true, child: pw.Container(color: _paper)),
  );

  static const String _sandboxNote =
      'Sandbox purchase made with a test store account. No real payment was '
      'charged and this document is for testing only.';

  String _liveNote(InvoiceStore store) =>
      'Payment was processed by ${store.shortName}. Refunds and billing '
      'disputes follow the ${store.shortName} refund policy.';

  String _renewalLabel(SubscriptionInvoiceEntity invoice) {
    final term = SubscriptionTermFields.fromPlanId(invoice.planId);
    final unit = term == SubscriptionTerm.yearly ? 'year' : 'month';
    final next = term.periodEndFrom(invoice.paidAt);
    return 'Auto-renews every $unit · next on '
        '${AppDateUtils.monthDayYear(next)}';
  }

  pw.Widget _paymentDetails(
    SubscriptionInvoiceEntity invoice,
    InvoiceStore store,
  ) => pw.Container(
    padding: const pw.EdgeInsets.all(16),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _rule),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(_radius)),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _sectionLabel('Payment details'),
        pw.SizedBox(height: _gap + 2),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _detail('Paid via', store.billingName),
                  _detail(
                    'Environment',
                    invoice.isSimulated
                        ? 'Sandbox (test purchase)'
                        : 'Live (real charge)',
                    highlight: !invoice.isSimulated,
                  ),
                  _detail('Product ID', invoice.planId),
                ],
              ),
            ),
            pw.SizedBox(width: _blockGap),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _detail('Transaction ref', invoice.id),
                  _detail('Renewal', _renewalLabel(invoice)),
                  _detail('Manage or cancel', store.manageSteps),
                ],
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        _link(store.manageUrl, store.manageUrl),
      ],
    ),
  );

  pw.Widget _detail(String label, String value, {bool highlight = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: _gap),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: const pw.TextStyle(
                fontSize: _captionSize,
                color: _inkSubtle,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: _bodySize - 0.5,
                fontWeight: pw.FontWeight.bold,
                color: highlight ? _accentInk : _ink,
              ),
            ),
          ],
        ),
      );

  pw.Widget _link(String label, String url) => pw.UrlLink(
    destination: url,
    child: pw.Text(
      label,
      style: const pw.TextStyle(
        fontSize: _captionSize,
        color: _accentInk,
        decoration: pw.TextDecoration.underline,
      ),
    ),
  );

  pw.Widget _linksRow() => pw.Wrap(
    spacing: 14,
    runSpacing: 4,
    children: [
      _link(_bare(AppSubscription.websiteUrl), AppSubscription.websiteUrl),
      _link('Terms of Use', AppSubscription.termsUrl),
      _link('Privacy Policy', AppSubscription.privacyUrl),
    ],
  );

  String _bare(String url) =>
      url.replaceFirst(RegExp(r'^https?://'), '').replaceFirst('www.', '');

  String _statusLabel(SubscriptionInvoiceEntity invoice) => invoice.isRefunded
      ? 'REFUNDED'
      : invoice.isPaid
      ? 'PAID'
      : 'DUE';

  Future<InvoiceDocument> _save(pw.Document document, String fileName) async {
    try {
      final bytes = await document.save();
      return InvoiceDocument(bytes: bytes, fileName: fileName);
    } catch (e, stackTrace) {
      debugPrint('invoice pdf failed: $e\n$stackTrace');
      throw InvoicePdfException('Could not create the PDF. Please try again.');
    }
  }

  pw.Widget _band({
    required pw.Widget? logo,
    required String label,
    required String reference,
  }) => pw.Container(
    color: _night,
    padding: const pw.EdgeInsets.symmetric(
      horizontal: _gutter,
      vertical: _bandPadding,
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        ?logo,
        if (logo != null) pw.SizedBox(width: _gap + 4),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                brandName,
                style: pw.TextStyle(
                  fontSize: _titleSize,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 3,
                  color: _paper,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                brandTagline,
                style: const pw.TextStyle(
                  fontSize: _captionSize,
                  color: _accent,
                ),
              ),
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: _displaySize,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 2,
                color: _paper,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              reference,
              style: const pw.TextStyle(fontSize: _bodySize, color: _inkFaint),
            ),
          ],
        ),
      ],
    ),
  );

  pw.Widget _metaRow(
    List<(String, String)> cells, {
    String? status,
    bool statusFilled = false,
  }) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: const pw.BoxDecoration(
      color: _surface,
      borderRadius: pw.BorderRadius.all(pw.Radius.circular(_radius)),
    ),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        for (final (label, value) in cells)
          pw.Expanded(child: _labelled(label, value)),
        if (status != null) _pill(status, filled: statusFilled),
      ],
    ),
  );

  pw.Widget _labelled(String label, String value) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _sectionLabel(label),
      pw.SizedBox(height: 4),
      pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: _bodySize,
          fontWeight: pw.FontWeight.bold,
          color: _ink,
        ),
      ),
    ],
  );

  pw.Widget _pill(String label, {required bool filled}) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: pw.BoxDecoration(
      color: filled ? _accent : _paper,
      border: filled ? null : pw.Border.all(color: _inkSubtle),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(_pillRadius)),
    ),
    child: pw.Text(
      label,
      style: pw.TextStyle(
        fontSize: _captionSize + 1,
        fontWeight: pw.FontWeight.bold,
        letterSpacing: 1.2,
        color: filled ? _ink : _inkSubtle,
      ),
    ),
  );

  pw.Widget _parties(PremiumCustomer customer, InvoiceStore store) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(
        child: _party('Billed to', customer.displayName, [
          if (customer.email.isNotEmpty) customer.email,
          if (customer.uid.isNotEmpty) 'Account ${customer.uid}',
        ]),
      ),
      pw.SizedBox(width: _blockGap),
      pw.Expanded(
        child: _party('From', 'Floww', [
          brandTagline,
          _bare(AppSubscription.websiteUrl),
          'Billed through ${store.billingName}',
        ]),
      ),
    ],
  );

  pw.Widget _party(String label, String name, List<String> details) =>
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _sectionLabel(label),
          pw.SizedBox(height: _gap - 2),
          pw.Text(
            name,
            style: pw.TextStyle(
              fontSize: _headingSize,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),
          for (final detail in details) ...[
            pw.SizedBox(height: 2),
            pw.Text(
              detail,
              style: const pw.TextStyle(fontSize: _bodySize, color: _inkSubtle),
            ),
          ],
        ],
      );

  pw.Widget _itemTable(SubscriptionInvoiceEntity invoice) => pw.Table(
    columnWidths: const {
      0: pw.FlexColumnWidth(5),
      1: pw.FlexColumnWidth(1),
      2: pw.FlexColumnWidth(2),
    },
    children: [
      _tableHeader(const ['Description', 'Qty', 'Amount']),
      pw.TableRow(
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: _rule)),
        ),
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 12,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '$itemTitle - ${invoice.planLabel}',
                  style: pw.TextStyle(
                    fontSize: _bodySize + 1,
                    fontWeight: pw.FontWeight.bold,
                    color: _ink,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  itemSummary,
                  style: const pw.TextStyle(
                    fontSize: _captionSize + 0.5,
                    color: _inkSubtle,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  billingPeriod(invoice),
                  style: const pw.TextStyle(
                    fontSize: _captionSize + 0.5,
                    color: _accentInk,
                  ),
                ),
              ],
            ),
          ),
          _cell('1'),
          _cell(amountLabel(invoice), bold: true, alignRight: true),
        ],
      ),
    ],
  );

  pw.Widget _statementTable(List<SubscriptionInvoiceEntity> invoices) =>
      pw.Table(
        columnWidths: const {
          0: pw.FlexColumnWidth(2.2),
          1: pw.FlexColumnWidth(2.2),
          2: pw.FlexColumnWidth(2.6),
          3: pw.FlexColumnWidth(1.6),
          4: pw.FlexColumnWidth(2),
        },
        children: [
          _tableHeader(const ['Date', 'Invoice', 'Plan', 'Status', 'Amount']),
          for (final invoice in invoices)
            pw.TableRow(
              decoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: _rule)),
              ),
              children: [
                _cell(AppDateUtils.monthDayYear(invoice.paidAt)),
                _cell(invoiceNumber(invoice.id)),
                _cell(invoice.planLabel),
                _cell(_statusLabel(invoice)),
                _cell(amountLabel(invoice), bold: true, alignRight: true),
              ],
            ),
        ],
      );

  pw.Widget _cell(String text, {bool bold = false, bool alignRight = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: pw.Text(
          text,
          textAlign: alignRight ? pw.TextAlign.right : pw.TextAlign.left,
          style: pw.TextStyle(
            fontSize: _bodySize,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: _ink,
          ),
        ),
      );

  pw.TableRow _tableHeader(List<String> cells) => pw.TableRow(
    decoration: const pw.BoxDecoration(color: _nightSoft),
    children: [
      for (var i = 0; i < cells.length; i++)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: pw.Text(
            cells[i].toUpperCase(),
            textAlign: i == cells.length - 1
                ? pw.TextAlign.right
                : pw.TextAlign.left,
            style: pw.TextStyle(
              fontSize: _captionSize,
              fontWeight: pw.FontWeight.bold,
              letterSpacing: 1,
              color: _paper,
            ),
          ),
        ),
    ],
  );

  pw.Widget _totals({
    required List<(String, String)> rows,
    required String label,
    required String value,
  }) => pw.Row(
    children: [
      pw.Spacer(flex: 4),
      pw.Expanded(
        flex: 5,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            for (final (rowLabel, rowValue) in rows)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      rowLabel,
                      style: const pw.TextStyle(
                        fontSize: _bodySize,
                        color: _inkSubtle,
                      ),
                    ),
                    pw.Text(
                      rowValue,
                      style: const pw.TextStyle(
                        fontSize: _bodySize,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            pw.SizedBox(height: 4),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              decoration: const pw.BoxDecoration(
                color: _night,
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(_radius)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    label,
                    style: pw.TextStyle(
                      fontSize: _bodySize + 1,
                      fontWeight: pw.FontWeight.bold,
                      color: _paper,
                    ),
                  ),
                  pw.Text(
                    value,
                    style: pw.TextStyle(
                      fontSize: _headingSize + 3,
                      fontWeight: pw.FontWeight.bold,
                      color: _accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );

  pw.Widget _footer({
    required pw.Widget? logo,
    required List<String> notes,
    bool padded = true,
  }) => pw.Padding(
    padding: padded
        ? const pw.EdgeInsets.fromLTRB(_gutter, 0, _gutter, _gutter)
        : pw.EdgeInsets.zero,
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Container(height: 1, color: _rule),
        pw.SizedBox(height: _gap + 4),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            ?logo,
            if (logo != null) pw.SizedBox(width: _gap),
            pw.Text(
              thanksLine,
              style: pw.TextStyle(
                fontSize: _bodySize,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
          ],
        ),
        for (final note in notes) ...[
          pw.SizedBox(height: 4),
          pw.Text(
            note,
            style: const pw.TextStyle(
              fontSize: _captionSize,
              color: _inkSubtle,
            ),
          ),
        ],
        pw.SizedBox(height: _gap),
        _linksRow(),
        pw.SizedBox(height: 4),
        pw.Text(
          'Generated by the Floww app. Questions? Reply to your Floww account '
          'email and we will help.',
          style: const pw.TextStyle(fontSize: _captionSize, color: _inkFaint),
        ),
      ],
    ),
  );

  pw.Widget _pageFooter(pw.Context context) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: _gutter),
    child: pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        'Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: _captionSize, color: _inkFaint),
      ),
    ),
  );

  pw.Widget _sectionLabel(String label) => pw.Text(
    label.toUpperCase(),
    style: pw.TextStyle(
      fontSize: _captionSize - 0.5,
      fontWeight: pw.FontWeight.bold,
      letterSpacing: 1.2,
      color: _inkSubtle,
    ),
  );
}
