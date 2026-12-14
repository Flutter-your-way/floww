import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/placeholders/app_error_card.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/config/widgets/sheets/app_info_sheet.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/view_models/premium_upgrade_view_model.dart';
import 'package:floww/core/premium/views/premium_success_sheet.dart';
import 'package:floww/core/premium/widgets/premium_plan_overview_card.dart';
import 'package:floww/core/premium/widgets/premium_price_card.dart';
import 'package:floww/core/premium/widgets/premium_saved_notice.dart';
import 'package:floww/core/premium/widgets/premium_segmented_tabs.dart';
import 'package:floww/core/premium/widgets/premium_store_links.dart';
import 'package:floww/core/premium/widgets/premium_upgrade_footer.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class PremiumUpgradeView extends StatelessWidget {
  const PremiumUpgradeView({super.key, this.exitsToHome = false});

  final bool exitsToHome;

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
    await PremiumSuccessSheet.show(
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
        final errorMessage = viewModel.errorMessage;
        final noticeMessage = viewModel.noticeMessage;

        return InnerPageScaffold(
          title: viewModel.title,
          onBack: _exit,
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
          ),
          children: [
            if (errorMessage != null) ...[
              AppErrorCard(message: errorMessage),
              SizedBox(height: AppSpacing.xl2),
            ],
            if (noticeMessage != null) ...[
              PremiumSavedNotice(
                message: noticeMessage,
                onDismiss: viewModel.dismissNotice,
              ),
              SizedBox(height: AppSpacing.xl2),
            ],
            PremiumSegmentedTabs<SubscriptionTerm>(
              items: viewModel.terms,
              selected: viewModel.selectedTerm,
              labelOf: viewModel.tabLabel,
              badgeOf: viewModel.tabBadgeLabel,
              onSelected: (term) => _selectTerm(viewModel, term),
            ),
            SizedBox(height: AppSpacing.lg),
            PremiumPriceCard(
              selectionIndex: viewModel.terms.indexOf(viewModel.selectedTerm),
              priceLabel: viewModel.priceLabel,
              periodLabel: viewModel.periodLabel,
              highlightLabel: viewModel.highlightLabel,
              savingsLabel: viewModel.savingsLabel,
            ),
            SizedBox(height: AppSpacing.lg),
            Expanded(
              child: PremiumPlanOverviewCard(
                title: viewModel.planTitle,
                subtitle: viewModel.planSubtitle,
                features: viewModel.features,
                fill: true,
              ),
            ),
          ],
        );
      },
    );
  }
}
