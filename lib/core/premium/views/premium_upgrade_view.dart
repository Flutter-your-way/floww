import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/layout/fill_width_fit.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/config/widgets/sheets/app_info_sheet.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/view_models/premium_upgrade_view_model.dart';
import 'package:floww/core/premium/views/premium_welcome_view.dart';
import 'package:floww/core/premium/widgets/premium_plan_overview_card.dart';
import 'package:floww/core/premium/widgets/premium_price_card.dart';
import 'package:floww/core/premium/widgets/premium_savings_reserve.dart';
import 'package:floww/core/premium/widgets/premium_segmented_tabs.dart';
import 'package:floww/core/premium/widgets/premium_store_links.dart';
import 'package:floww/core/premium/widgets/premium_upgrade_footer.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class PremiumUpgradeView extends StatefulWidget {
  const PremiumUpgradeView({super.key, this.exitsToHome = false});

  final bool exitsToHome;

  @override
  State<PremiumUpgradeView> createState() => _PremiumUpgradeViewState();
}

class _PremiumUpgradeViewState extends State<PremiumUpgradeView> {
  late final PremiumUpgradeViewModel _viewModel = context
      .read<PremiumUpgradeViewModel>();
  bool _isShowingPopup = false;

  bool get exitsToHome => widget.exitsToHome;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_showPendingPopup);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showPendingPopup());
  }

  @override
  void dispose() {
    _viewModel.removeListener(_showPendingPopup);
    super.dispose();
  }

  Future<void> _showPendingPopup() async {
    if (!mounted || _isShowingPopup) return;
    final errorMessage = _viewModel.errorMessage;
    final noticeMessage = _viewModel.noticeMessage;
    if (errorMessage == null && noticeMessage == null) return;

    _isShowingPopup = true;
    if (errorMessage != null) {
      await AppInfoSheet.show(
        context,
        title: _viewModel.errorTitle,
        message: errorMessage,
        icon: AppIcons.warning,
      );
      _viewModel.dismissError();
    } else if (noticeMessage != null) {
      await AppInfoSheet.show(
        context,
        title: _viewModel.noticeTitle,
        message: noticeMessage,
        icon: AppIcons.timer,
      );
      _viewModel.dismissNotice();
    }
    _isShowingPopup = false;
    _showPendingPopup();
  }

  void _exit() {
    if (exitsToHome) {
      NavigationService.instance.pushAndRemoveUntil(AppRouter.home);
      return;
    }
    NavigationService.instance.pop();
  }

  Future<void> _celebrate(
    BuildContext context,
    PremiumUpgradeViewModel viewModel,
  ) async {
    HapticManager.success();
    await PremiumWelcomeView.show(
      context: context,
      viewModel: viewModel,
      onAction: exitsToHome ? () {} : null,
    );
    if (exitsToHome) _exit();
  }

  void _selectTerm(PremiumUpgradeViewModel viewModel, SubscriptionTerm term) {
    HapticManager.selection();
    viewModel.selectTerm(term);
  }

  Future<void> _purchase(
    BuildContext context,
    PremiumUpgradeViewModel viewModel,
  ) async {
    final purchased = await viewModel.purchase();
    if (purchased == null) {
      HapticManager.error();
      return;
    }
    if (!context.mounted) return;
    await _celebrate(context, viewModel);
  }

  Future<void> _restore(
    BuildContext context,
    PremiumUpgradeViewModel viewModel,
  ) async {
    HapticManager.light();
    final restored = await viewModel.restore();
    if (!context.mounted) return;
    if (restored == null) {
      if (viewModel.restoreFoundNothing) {
        await AppInfoSheet.show(
          context,
          title: viewModel.restoreMissingTitle,
          message: viewModel.restoreMissingMessage,
          icon: AppIcons.restore,
        );
      }
      return;
    }
    await _celebrate(context, viewModel);
  }

  List<PremiumStoreLink> _links(
    BuildContext context,
    PremiumUpgradeViewModel viewModel,
  ) => [
    PremiumStoreLink(
      label: viewModel.restoreLabel,
      onTap: viewModel.isBusy ? null : () => _restore(context, viewModel),
    ),
    PremiumStoreLink(label: viewModel.termsLabel, onTap: viewModel.openTerms),
    if (viewModel.hasPrivacyLink)
      PremiumStoreLink(
        label: viewModel.privacyLabel,
        onTap: viewModel.openPrivacy,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<PremiumUpgradeViewModel>(
      builder: (context, viewModel, child) {
        final hasSkip = viewModel.skipLabel != null;
        return PopScope(
          canPop: !hasSkip,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !viewModel.isBusy) _exit();
          },
          child: InnerPageScaffold(
            title: viewModel.title,
            onBack: hasSkip ? null : _exit,
            opaqueFooter: true,
            scrollable: false,
            topSpacing: AppSpacing.lg,
            footerBottomSpacing: AppSpacing.xs,
            footer: PremiumUpgradeFooter(
              label: viewModel.ctaLabel,
              footnote: viewModel.footnoteLabel,
              isLoading: viewModel.isPurchasing,
              onPressed: viewModel.isBusy
                  ? null
                  : () => _purchase(context, viewModel),
              links: _links(context, viewModel),
              skipLabel: viewModel.skipLabel,
              onSkip: viewModel.isBusy ? null : _exit,
            ),
            children: [
              PremiumSegmentedTabs<SubscriptionTerm>(
                items: viewModel.terms,
                selected: viewModel.selectedTerm,
                labelOf: viewModel.tabLabel,
                badgeOf: viewModel.tabBadgeLabel,
                onSelected: (term) => _selectTerm(viewModel, term),
              ),
              SizedBox(height: AppSpacing.xl2),
              PremiumPriceCard(
                priceLabel: viewModel.priceLabel,
                priceAmount: viewModel.priceAmount,
                formatPrice: viewModel.priceLabelFor,
                periodLabel: viewModel.periodLabel,
                savingsLabel: viewModel.savingsLabel,
                highlightLabel: viewModel.highlightLabel,
              ),
              SizedBox(height: AppSpacing.lg),
              Expanded(
                child: FillWidthFit(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: PremiumPlanOverviewCard(
                      eyebrow: viewModel.planEyebrow,
                      title: viewModel.planTitle,
                      features: viewModel.features,
                    ),
                  ),
                ),
              ),
              PremiumSavingsReserve(active: viewModel.reservesSavingsSpace),
            ],
          ),
        );
      },
    );
  }
}
