import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/staggered_reveal_mixin.dart';
import 'package:floww/config/widgets/animations/step_reveal_item.dart';
import 'package:floww/config/widgets/placeholders/app_error_card.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/view_models/onboarding_paywall_view_model.dart';
import 'package:floww/core/premium/views/premium_success_sheet.dart';
import 'package:floww/core/premium/widgets/paywall_close_button.dart';
import 'package:floww/core/premium/widgets/paywall_feature_grid.dart';
import 'package:floww/core/premium/widgets/paywall_hero.dart';
import 'package:floww/core/premium/widgets/paywall_plan_card.dart';
import 'package:floww/core/premium/widgets/paywall_trial_timeline.dart';
import 'package:floww/core/premium/widgets/premium_saved_notice.dart';
import 'package:floww/core/premium/widgets/premium_store_links.dart';
import 'package:floww/core/premium/widgets/premium_upgrade_footer.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class OnboardingPaywallView extends StatefulWidget {
  const OnboardingPaywallView({super.key});

  @override
  State<OnboardingPaywallView> createState() => _OnboardingPaywallViewState();
}

class _OnboardingPaywallViewState extends State<OnboardingPaywallView>
    with SingleTickerProviderStateMixin, StaggeredRevealMixin {
  @override
  int get revealCount => 6;

  void _enterApp() =>
      NavigationService.instance.pushAndRemoveUntil(AppRouter.home);

  void _close() {
    HapticManager.light();
    _enterApp();
  }

  void _selectTerm(
    OnboardingPaywallViewModel viewModel,
    SubscriptionTerm term,
  ) {
    HapticManager.selection();
    viewModel.selectTerm(term);
  }

  Future<void> _purchase(OnboardingPaywallViewModel viewModel) async {
    final purchased = await viewModel.purchase();
    if (purchased == null) {
      HapticManager.error();
      return;
    }
    await _celebrate(viewModel);
  }

  Future<void> _restore(OnboardingPaywallViewModel viewModel) async {
    HapticManager.light();
    final restored = await viewModel.restore();
    if (restored == null) return;
    await _celebrate(viewModel);
  }

  Future<void> _celebrate(OnboardingPaywallViewModel viewModel) async {
    HapticManager.success();
    if (!mounted) return;
    await PremiumSuccessSheet.show(
      context: context,
      viewModel: viewModel,
      onAction: () {},
    );
    if (mounted) _enterApp();
  }

  List<PremiumStoreLink> _links(OnboardingPaywallViewModel viewModel) => [
    PremiumStoreLink(
      label: viewModel.restoreLabel,
      onTap: viewModel.isBusy ? null : () => _restore(viewModel),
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
    final viewModel = context.watch<OnboardingPaywallViewModel>();
    final errorMessage = viewModel.errorMessage;
    final noticeMessage = viewModel.noticeMessage;
    final timeline = viewModel.timeline;

    return Scaffold(
      body: AppBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.md,
                      ),
                      child: _FitToScreen(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PaywallHero(
                              eyebrow: viewModel.eyebrow,
                              headline: viewModel.headline,
                              subtitle: viewModel.subtitle,
                              orbPresence: presence(0),
                              textPresence: presence(1),
                            ),
                            SizedBox(height: AppSpacing.xl2),
                            if (errorMessage != null) ...[
                              AppErrorCard(message: errorMessage),
                              SizedBox(height: AppSpacing.lg),
                            ],
                            if (noticeMessage != null) ...[
                              PremiumSavedNotice(
                                message: noticeMessage,
                                onDismiss: viewModel.dismissNotice,
                              ),
                              SizedBox(height: AppSpacing.lg),
                            ],
                            StepRevealItem(
                              presence: presence(2),
                              child: _PlanOptions(
                                viewModel: viewModel,
                                onSelected: (term) =>
                                    _selectTerm(viewModel, term),
                              ),
                            ),
                            if (timeline.isNotEmpty) ...[
                              SizedBox(height: AppSpacing.lg),
                              StepRevealItem(
                                presence: presence(3),
                                child: PaywallTrialTimeline(
                                  title: viewModel.timelineTitle,
                                  steps: timeline,
                                ),
                              ),
                            ],
                            SizedBox(height: AppSpacing.lg),
                            StepRevealItem(
                              presence: presence(4),
                              child: PaywallFeatureGrid(
                                title: viewModel.featuresTitle,
                                features: viewModel.features,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  StepRevealItem(
                    presence: presence(5),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.md,
                      ),
                      child: PremiumUpgradeFooter(
                        label: viewModel.ctaLabel,
                        footnote: viewModel.footnoteLabel,
                        isLoading: viewModel.isPurchasing,
                        onPressed: viewModel.isBusy
                            ? null
                            : () => _purchase(viewModel),
                        links: _links(viewModel),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.md,
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: PaywallCloseButton(
                    semanticLabel: viewModel.closeLabel,
                    onPressed: _close,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FitToScreen extends StatelessWidget {
  const _FitToScreen({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: SizedBox(width: constraints.maxWidth, child: child),
      ),
    );
  }
}

class _PlanOptions extends StatelessWidget {
  const _PlanOptions({required this.viewModel, required this.onSelected});

  final OnboardingPaywallViewModel viewModel;
  final ValueChanged<SubscriptionTerm> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = viewModel.planOptions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          viewModel.plansTitle,
          style: AppTypography.bodyLargeSemiBold.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) SizedBox(height: AppSpacing.lg),
          PaywallPlanCard(
            option: options[i],
            isSelected: options[i].term == viewModel.selectedTerm,
            onTap: () => onSelected(options[i].term),
          ),
        ],
      ],
    );
  }
}
