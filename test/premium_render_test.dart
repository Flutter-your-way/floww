import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/widgets/placeholders/app_error_card.dart';
import 'package:floww/config/widgets/sheets/app_info_sheet.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/services/premium_service.dart';
import 'package:floww/core/premium/view_models/premium_upgrade_view_model.dart';
import 'package:floww/core/premium/view_models/premium_view_model.dart';
import 'package:floww/core/premium/views/premium_invoices_view.dart';
import 'package:floww/core/premium/views/premium_upgrade_view.dart';
import 'package:floww/core/premium/views/premium_view.dart';
import 'package:floww/navigation/services/navigation_service.dart';

import 'support/settle.dart';
import 'support/test_app.dart';
import 'support/fake_services.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/core/premium/widgets/premium_price_card.dart';

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(
      File(path).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  await loader.load();
}

Future<void> _pumpView(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390 * 3, 2400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    TestApp(
      mode: AppThemeMode.flow,
      navigatorKey: NavigationService.navigatorKey,
      home: child,
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(() async {
    await _loadFont(
      'HankenGrotesk',
      'assets/fonts/HankenGrotesk-VariableFont_wght.ttf',
    );
    await _loadFont(
      'PlusJakartaSans',
      'assets/fonts/PlusJakartaSans-VariableFont_wght.ttf',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('haptic_feedback'),
          (call) async => false,
        );
  });

  Future<PremiumViewModel> pumpPremium(
    WidgetTester tester,
    FakePremiumService service, {
    FakeInvoicePdfService? pdfService,
    FakeShareService? shareService,
  }) async {
    final viewModel = PremiumViewModel(
      service,
      pdfService ?? FakeInvoicePdfService(),
      shareService ?? FakeShareService(),
      null,
      FakeInvoicePreviewService(),
    );
    addTearDown(viewModel.dispose);

    await _pumpView(
      tester,
      ChangeNotifierProvider.value(
        value: viewModel,
        child: const PremiumView(),
      ),
    );
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    return viewModel;
  }

  Future<PremiumUpgradeViewModel> pumpUpgrade(
    WidgetTester tester,
    FakePremiumService service,
  ) async {
    final viewModel = PremiumUpgradeViewModel(service);
    addTearDown(viewModel.dispose);

    await _pumpView(
      tester,
      ChangeNotifierProvider.value(
        value: viewModel,
        child: const PremiumUpgradeView(),
      ),
    );
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    return viewModel;
  }

  testWidgets('premium view renders the active plan from Firestore', (
    tester,
  ) async {
    final subscription = buildSubscription();
    await pumpPremium(tester, FakePremiumService(subscription: subscription));

    expect(find.text('Floww Premium'), findsOneWidget);
    expect(find.text('My Plan'), findsOneWidget);
    expect(find.text("You're a Floww Pro!"), findsOneWidget);
    expect(find.text('Yearly Plan'), findsOneWidget);
    expect(find.text('₹3,999/year'), findsOneWidget);
    expect(find.text('Your Active Features'), findsOneWidget);
    expect(find.text('WAVE AI Coaching'), findsOneWidget);
    expect(
      find.text(
        'Renews on · ${AppDateUtils.monthDayYear(subscription.renewsOn)} '
        '· ₹3,999/year',
      ),
      findsOneWidget,
    );
    expect(find.text('Manage Subscription'), findsOneWidget);
  });

  testWidgets(
    'a fresh purchase shows the active plan before Firestore catches up',
    (tester) async {
      final service = FakePremiumService();
      final access = PremiumAccessProvider(service);
      addTearDown(access.dispose);
      final viewModel = PremiumViewModel(
        service,
        FakeInvoicePdfService(),
        FakeShareService(),
        access,
      );
      addTearDown(viewModel.dispose);

      await _pumpView(
        tester,
        ChangeNotifierProvider.value(
          value: viewModel,
          child: const PremiumView(),
        ),
      );
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
      expect(find.text('No Active Plan'), findsOneWidget);

      access.apply(buildSubscription());
      await tester.pump();

      expect(find.text("You're a Floww Pro!"), findsOneWidget);
      expect(find.text('Manage Subscription'), findsOneWidget);
      expect(find.text('No Active Plan'), findsNothing);
    },
  );

  testWidgets('a user without a plan sees the upgrade prompt', (tester) async {
    await pumpPremium(tester, FakePremiumService());

    expect(find.text('No Active Plan'), findsOneWidget);
    expect(find.text('Free plan'), findsOneWidget);
    expect(find.text('Premium Features'), findsOneWidget);
    expect(find.text('Upgrade to Premium'), findsOneWidget);
    expect(find.text('Manage Subscription'), findsNothing);
  });

  testWidgets('premium view renders invoices recorded in Firestore', (
    tester,
  ) async {
    final viewModel = await pumpPremium(
      tester,
      FakePremiumService(
        subscription: buildSubscription(),
        invoices: [
          buildInvoice(id: 'inv_1', paidAt: DateTime(2026, 7, 12)),
          buildInvoice(id: 'inv_2', paidAt: DateTime(2025, 7, 12)),
        ],
      ),
    );

    viewModel.selectTab(PremiumTab.payments);
    await tester.pump();

    expect(find.text('₹7,998'), findsOneWidget);
    expect(find.text('Total paid to date'), findsOneWidget);
    expect(find.text('2 payments'), findsOneWidget);
    expect(find.text('Since Jul 2025'), findsOneWidget);
    expect(find.text('Yearly Plan · Jul 12, 2026'), findsOneWidget);
    expect(find.text('Sandbox'), findsNWidgets(2));
    expect(find.text('Payment Method'), findsOneWidget);
    expect(find.text('App Store Sandbox'), findsOneWidget);
  });

  testWidgets(
    'the payments tab shows recent invoices and the full list opens',
    (tester) async {
      final service = FakePremiumService(
        subscription: buildSubscription(),
        invoices: [
          for (var year = 2026; year >= 2023; year--)
            buildInvoice(id: 'inv_$year', paidAt: DateTime(year, 7, 12)),
        ],
      );
      final viewModel = await pumpPremium(tester, service);

      viewModel.selectTab(PremiumTab.payments);
      await tester.pump();

      expect(find.text('View'), findsNWidgets(3));
      expect(find.text('Yearly Plan · Jul 12, 2023'), findsNothing);

      await _pumpView(
        tester,
        ChangeNotifierProvider.value(
          value: viewModel,
          child: const PremiumInvoicesView(),
        ),
      );

      expect(find.text('Payments & Invoices'), findsOneWidget);
      expect(find.text('All Invoices'), findsOneWidget);
      expect(find.text('4 payments'), findsOneWidget);
      expect(find.text('View'), findsNWidgets(4));
      expect(find.text('Yearly Plan · Jul 12, 2023'), findsOneWidget);
      expect(find.text('Export All Invoices'), findsOneWidget);
    },
  );

  testWidgets('the payments tab is empty until a plan is bought', (
    tester,
  ) async {
    final viewModel = await pumpPremium(tester, FakePremiumService());

    viewModel.selectTab(PremiumTab.payments);
    await tester.pump();

    expect(find.text('No payments yet'), findsOneWidget);
    expect(find.text('Export All Invoices'), findsNothing);
  });

  testWidgets('managing the subscription opens the App Store page', (
    tester,
  ) async {
    final service = FakePremiumService(subscription: buildSubscription());
    final viewModel = await pumpPremium(tester, service);

    await tester.tap(find.text('Manage Subscription'));
    await settle(tester);

    expect(find.text('Keep Premium'), findsOneWidget);
    await tester.tap(find.text('Open App Store'));
    await settle(tester);

    expect(service.didOpenManage, isTrue);
    expect(viewModel.errorMessage, isNull);
  });

  testWidgets(
    'viewing an invoice offers download and share, export all sends a statement',
    (tester) async {
      final pdfService = FakeInvoicePdfService();
      final shareService = FakeShareService();
      final viewModel = await pumpPremium(
        tester,
        FakePremiumService(
          subscription: buildSubscription(),
          invoices: [
            buildInvoice(id: 'invoice-1', paidAt: DateTime(2026, 7, 12)),
          ],
        ),
        pdfService: pdfService,
        shareService: shareService,
      );

      viewModel.selectTab(PremiumTab.payments);
      await tester.pump();

      await tester.tap(find.text('View'));
      await settle(tester);

      expect(find.text('INV-INVOICE1'), findsOneWidget);
      expect(pdfService.builtInvoice?.id, 'invoice-1');
      expect(find.byType(Image), findsWidgets);

      await tester.tap(find.text('Download PDF'));
      await settle(tester);

      expect(pdfService.builtInvoice?.id, 'invoice-1');
      expect(shareService.sharedNames, ['invoice.pdf']);
      expect(find.textContaining('Invoice saved to'), findsWidgets);

      await tester.tap(find.text('Share'));
      await settle(tester);

      expect(shareService.sharedNames, ['invoice.pdf', 'invoice.pdf']);

      await tester.tap(find.byType(CircularHeaderButton).last);
      await settle(tester);

      await tester.tap(find.text('Export All Invoices'));
      await settle(tester);

      expect(pdfService.builtStatement?.length, 1);
      expect(shareService.sharedNames, [
        'invoice.pdf',
        'invoice.pdf',
        'statement.pdf',
      ]);
      expect(viewModel.errorMessage, isNull);
      await settle(tester, const Duration(seconds: 6));
    },
  );

  testWidgets('upgrade view opens on yearly and switches to monthly', (
    tester,
  ) async {
    final viewModel = await pumpUpgrade(tester, FakePremiumService());

    expect(find.text('Upgrade to Premium'), findsOneWidget);
    expect(viewModel.selectedTerm, SubscriptionTerm.yearly);
    expect(find.text('BEST VALUE'), findsOneWidget);
    expect(find.text('₹3,999'), findsOneWidget);
    expect(find.text('/year'), findsOneWidget);
    expect(find.text('Just ₹333/month · Save ₹1,989'), findsOneWidget);
    expect(find.text('Start Yearly Plan'), findsOneWidget);

    final yearlyHeight = tester.getSize(find.byType(PremiumPriceCard)).height;
    viewModel.selectTerm(SubscriptionTerm.monthly);
    await tester.pump();

    await tester.pump(AppMotion.paywallSwitch ~/ 4);
    expect(find.text('₹3,999'), findsNothing);
    expect(find.text('₹499'), findsNothing);
    expect(find.textContaining('₹'), findsWidgets);
    final midHeight = tester.getSize(find.byType(PremiumPriceCard)).height;
    await tester.pump(AppMotion.paywallSwitch * 2);
    final monthlyHeight = tester.getSize(find.byType(PremiumPriceCard)).height;
    expect(monthlyHeight, lessThan(yearlyHeight));
    expect(midHeight, lessThan(yearlyHeight));
    expect(midHeight, greaterThan(monthlyHeight));
    await tester.pump();
    expect(find.text('₹499'), findsOneWidget);
    expect(find.text('/month'), findsOneWidget);
    expect(find.text('Start 7-day free trial'), findsOneWidget);
    expect(
      find.text('Then ₹499/month · Auto-renews · Cancel anytime'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(PremiumPriceCard),
        matching: find.text('BEST VALUE'),
      ),
      findsNothing,
    );
  });

  testWidgets('purchasing a plan records it and opens the success sheet', (
    tester,
  ) async {
    final service = FakePremiumService();
    final viewModel = await pumpUpgrade(tester, service);

    await tester.tap(find.text('Start Yearly Plan'));
    await settle(tester);
    expect(find.text('Welcome to Premium'), findsOneWidget);
    expect(
      find.text('Every WAVE feature is now unlocked for you.'),
      findsOneWidget,
    );
    expect(find.text("Let's go"), findsOneWidget);
    expect(find.text('Unlocked for you'), findsOneWidget);
    expect(service.subscribedTerm, SubscriptionTerm.yearly);
    expect(viewModel.purchased?.isActive, isTrue);
    expect(viewModel.purchased?.term, SubscriptionTerm.yearly);
    expect(viewModel.purchased?.isSimulated, isTrue);
  });

  testWidgets('a failed purchase shows a popup instead of an inline banner', (
    tester,
  ) async {
    const message = 'Purchases are not available on this device yet.';
    final service = FakePremiumService()
      ..subscribeError = PremiumException(message);
    final viewModel = await pumpUpgrade(tester, service);

    await tester.tap(find.text('Start Yearly Plan'));
    await settle(tester);

    expect(find.byType(AppErrorCard), findsNothing);
    expect(find.byType(AppInfoSheet), findsOneWidget);
    expect(find.text('Purchase unavailable'), findsOneWidget);
    expect(find.text(message), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await settle(tester);

    expect(find.byType(AppInfoSheet), findsNothing);
    expect(find.text(message), findsNothing);
    expect(viewModel.errorMessage, isNull);
    expect(find.text('Start Yearly Plan'), findsOneWidget);
  });

  testWidgets('plans failing to load show a popup when the paywall opens', (
    tester,
  ) async {
    final service = FakePremiumService()..offers = const [];
    await pumpUpgrade(tester, service);
    await settle(tester);

    expect(find.byType(AppErrorCard), findsNothing);
    expect(find.text('Plans unavailable'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await settle(tester);

    expect(find.text('Plans unavailable'), findsNothing);
  });
}
