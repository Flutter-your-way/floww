import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/placeholders/app_spinner.dart';
import 'package:floww/config/widgets/sheets/app_option_sheet.dart';
import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/navigation/services/navigation_service.dart';

import '../models/wearable_device.dart';
import '../providers/wearable_setup_provider.dart';
import '../widgets/wearable_device_pill.dart';
import '../widgets/wearable_setup_actions.dart';
import '../widgets/wearable_setup_steps.dart';
import '../widgets/wearable_troubleshoot_card.dart';

class ConnectWearablesView extends StatelessWidget {
  const ConnectWearablesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          WearableSetupProvider(context.read<HealthProvider>())..load(),
      child: const _ConnectWearablesBody(),
    );
  }
}

class _ConnectWearablesBody extends StatefulWidget {
  const _ConnectWearablesBody();

  @override
  State<_ConnectWearablesBody> createState() => _ConnectWearablesBodyState();
}

class _ConnectWearablesBodyState extends State<_ConnectWearablesBody> {
  bool _isSubmitting = false;

  Future<void> _handlePrimary(WearableSetupProvider setup) async {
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

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              children: [
                CustomHeader(
                  title: "Connect Wearables",
                  onBackPressed: () => NavigationService.instance.pop(),
                ),
                Expanded(
                  child: setup.isLoading
                      ? Center(child: AppSpinner(color: context.colors.primary))
                      : _WearableSetupContent(
                          setup: setup,
                          onPickDevice: () => _pickDevice(setup),
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                WearableSetupActions(
                  errorMessage: setup.errorMessage,
                  primaryLabel: setup.primaryLabel,
                  isPrimaryLoading: _isSubmitting || setup.isConnecting,
                  isPrimaryDisabled: setup.isLoading,
                  onPrimary: () => _handlePrimary(setup),
                  checkAgainLabel: setup.showCheckAgain
                      ? setup.checkAgainLabel
                      : null,
                  isChecking: setup.isChecking,
                  onCheckAgain: setup.checkAgain,
                ),
                const SizedBox(height: AppSpacing.xl),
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
          SectionLabel(label: setup.deviceSectionLabel),
          const SizedBox(height: AppSpacing.md),
          WearableDevicePill(
            icon: setup.deviceIcon,
            label: setup.deviceLabel,
            caption: setup.deviceCaption,
            actionLabel: setup.changeDeviceLabel,
            onTap: onPickDevice,
          ),
          const SizedBox(height: AppSpacing.xl2),
          SectionLabel(label: setup.stepsSectionLabel),
          const SizedBox(height: AppSpacing.md),
          WearableSetupSteps(steps: setup.steps),
          if (setup.showTroubleshoot) ...[
            const SizedBox(height: AppSpacing.xl),
            WearableTroubleshootCard(
              title: setup.troubleshootTitle,
              tips: setup.troubleshootTips,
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
