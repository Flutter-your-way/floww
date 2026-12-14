import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/config/widgets/placeholders/app_spinner.dart';
import 'package:floww/config/widgets/sheets/app_option_sheet.dart';
import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

import '../models/wearable_device.dart';
import '../providers/wearable_setup_provider.dart';
import '../services/onboarding_service.dart';
import '../widgets/wearable_device_pill.dart';
import '../widgets/wearable_setup_steps.dart';
import '../widgets/wearable_troubleshoot_card.dart';

class ConnectWearablesView extends StatelessWidget {
  const ConnectWearablesView({super.key, this.fromApp = false});

  final bool fromApp;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => WearableSetupProvider(
        context.read<HealthProvider>(),
        fromApp: fromApp,
      )..load(),
      child: _ConnectWearablesBody(fromApp: fromApp),
    );
  }
}

class _ConnectWearablesBody extends StatefulWidget {
  const _ConnectWearablesBody({required this.fromApp});

  final bool fromApp;

  @override
  State<_ConnectWearablesBody> createState() => _ConnectWearablesBodyState();
}

class _ConnectWearablesBodyState extends State<_ConnectWearablesBody> {
  final _onboardingService = OnboardingService();

  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _handlePrimary(WearableSetupProvider setup) async {
    setState(() => _errorMessage = null);
    switch (setup.primaryAction) {
      case WearableSetupAction.connect:
        await setup.connect();
      case WearableSetupAction.allowAccess:
        setState(() => _isSubmitting = true);
        final granted = await setup.allowAccess();
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        if (granted) NavigationService.instance.pop();
      case WearableSetupAction.close:
        NavigationService.instance.pop();
      case WearableSetupAction.finish:
        await _finishOnboarding(true);
    }
  }

  Future<void> _finishOnboarding(bool connected) async {
    setState(() {
      _errorMessage = null;
      _isSubmitting = true;
    });

    try {
      await _onboardingService.markWearablesStepDone(connected);
      if (!mounted) return;
      NavigationService.instance.pushAndRemoveUntil(
        AppRouter.notificationPermission,
      );
    } on OnboardingException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _pickDevice(WearableSetupProvider setup) async {
    final picked = await AppOptionSheet.show<WearableDevice>(
      context,
      title: setup.deviceSheetTitle,
      icon: AppIcons.wearable,
      options: [
        for (final device in setup.deviceChoices)
          AppSheetOption(
            icon: setup.iconOf(device),
            label: device.title,
            value: device,
          ),
      ],
    );
    if (picked != null) await setup.selectDevice(picked);
  }

  @override
  Widget build(BuildContext context) {
    final setup = context.watch<WearableSetupProvider>();
    final message = _errorMessage ?? setup.errorMessage;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              children: [
                CustomHeader(
                  title: "Connect Wearables",
                  onBackPressed: widget.fromApp
                      ? () => NavigationService.instance.pop()
                      : null,
                ),
                Expanded(
                  child: setup.isLoading
                      ? Center(child: AppSpinner(color: context.colors.primary))
                      : _WearableSetupContent(
                          setup: setup,
                          onPickDevice: () => _pickDevice(setup),
                        ),
                ),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colors.destructive,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                CustomButton(
                  text: setup.primaryLabel,
                  isLoading: _isSubmitting || setup.isConnecting,
                  isDisabled: setup.isLoading,
                  onPressed: () => _handlePrimary(setup),
                ),
                if (setup.showSkip)
                  TextButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => _finishOnboarding(false),
                    child: Text(
                      setup.skipLabel,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                  ),
                SizedBox(
                  height: MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WearableSetupContent extends StatelessWidget {
  const _WearableSetupContent({
    required this.setup,
    required this.onPickDevice,
  });

  final WearableSetupProvider setup;
  final VoidCallback onPickDevice;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            setup.title,
            textAlign: TextAlign.center,
            style: context.textTheme.displayMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            setup.subtitle,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyLarge?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl3),
          WearableDevicePill(
            icon: setup.deviceIcon,
            label: setup.deviceLabel,
            actionLabel: setup.changeDeviceLabel,
            onTap: onPickDevice,
          ),
          const SizedBox(height: AppSpacing.lg),
          WearableSetupSteps(steps: setup.steps),
          if (setup.showTroubleshoot) ...[
            const SizedBox(height: AppSpacing.xl),
            WearableTroubleshootCard(
              title: setup.troubleshootTitle,
              tips: setup.troubleshootTips,
              checkAgainLabel: setup.checkAgainLabel,
              isChecking: setup.isChecking,
              onCheckAgain: setup.checkAgain,
              openSourceLabel: setup.canOpenSource
                  ? setup.openSourceLabel
                  : null,
              onOpenSource: setup.openSource,
            ),
          ],
        ],
      ),
    );
  }
}
