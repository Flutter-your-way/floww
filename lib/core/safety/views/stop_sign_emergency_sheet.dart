import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/destructive_pill_button.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/safety/data/stop_signs.dart';
import 'package:floww/navigation/services/navigation_service.dart';

enum StopSignEmergencyAction { call, close }

class StopSignEmergencySheet extends StatelessWidget {
  const StopSignEmergencySheet({super.key, required this.isStopSign});

  static Future<StopSignEmergencyAction?> show(
    BuildContext context, {
    required bool isStopSign,
  }) => showAppFloatingSheet<StopSignEmergencyAction>(
    context: context,
    builder: (_) => StopSignEmergencySheet(isStopSign: isStopSign),
  );

  final bool isStopSign;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bodyStyle = AppTypography.bodyMediumMedium.copyWith(
      color: colors.textSubtle,
    );
    final lines = [
      if (isStopSign) StopSigns.lockAdvice,
      StopSigns.emergencyAdvice,
      StopSigns.urineAdvice,
    ];

    return AppFloatingSheet(
      child: AppSheetPanel(
        title: isStopSign ? 'Stop training now' : 'Session ended',
        icon: AppIcons.warning,
        onClose: () =>
            NavigationService.instance.pop(StopSignEmergencyAction.close),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final line in lines) ...[
              if (line != lines.first) SizedBox(height: AppSpacing.lg),
              Text(line, style: bodyStyle),
            ],
          ],
        ),
        footer: Row(
          children: [
            Expanded(
              child: PillButton(
                variant: PillButtonVariant.outline,
                label: 'Close',
                height: AppSizes.s56,
                labelStyle: AppTypography.labelLargeSemiBold,
                onPressed: () => NavigationService.instance.pop(
                  StopSignEmergencyAction.close,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              child: DestructivePillButton(
                label: 'Call ${StopSigns.emergencyNumber}',
                onPressed: () => NavigationService.instance.pop(
                  StopSignEmergencyAction.call,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
