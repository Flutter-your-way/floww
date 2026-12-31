import 'package:flutter/material.dart';
import 'package:floww_onboarding/floww_onboarding.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/onboarding/providers/onboarding_flow_provider.dart';
import 'package:floww/core/onboarding/widgets/onboarding_busy_overlay.dart';
import 'package:floww/core/onboarding/widgets/onboarding_notice_panel.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  bool _isOnStage = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isOnStage = _isOnStage || TickerMode.valuesOf(context).enabled;
  }

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<OnboardingFlowProvider>();
    final notice = flow.notice;

    return Scaffold(
      backgroundColor: context.colors.onboardingBackdrop,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_isOnStage && flow.isLoaded)
            FlowwOnboarding(
              handler: flow,
              prices: flow.prices,
              promoMode: flow.promoMode,
              savedProgress: flow.savedProgress,
              alreadySignedIn: flow.alreadySignedIn,
              googleLogoAsset: AppImages.googleIcon,
              appleLogoAsset: AppImages.appleLogo,
            ),
          if (flow.isWorking) const OnboardingBusyOverlay(),
          if (notice != null)
            OnboardingNoticePanel(
              notice: notice,
              onAction: flow.handleNotice,
              onSecond: flow.restart,
            ),
        ],
      ),
    );
  }
}
