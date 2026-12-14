import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/sheets/app_confirm_sheet.dart';
import 'package:floww/core/safety/providers/safety_provider.dart';
import 'package:floww/core/safety/services/safety_service.dart';

class SafetyLockCard extends StatelessWidget {
  const SafetyLockCard({super.key, this.bottomGap = 0});

  static const String clearedLabel = 'A doctor cleared me';

  final double bottomGap;

  Future<void> _confirm(BuildContext context, SafetyProvider safety) async {
    HapticManager.light();
    final choice = await AppConfirmSheet.show(
      context,
      title: 'Did a doctor clear you?',
      message:
          'Only confirm this after a doctor has checked you and said you can '
          'exercise. WAVE restarts you gently.',
      confirmLabel: 'Yes, cleared',
      alternateLabel: 'Not yet',
      icon: AppIcons.shield,
    );
    if (choice != AppConfirmChoice.confirm) return;
    try {
      await safety.confirmDoctorClearance();
      HapticManager.success();
    } on SafetyException catch (error) {
      debugPrint('SafetyLockCard clearance failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyProvider>();
    if (!safety.isLocked) return const SizedBox.shrink();
    final colors = context.colors;
    final reasons = safety.lockReasons;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        borderColor: colors.destructiveOutline,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardHeader(
              title: safety.lockTitle,
              icon: AppIcons.lock,
              iconColor: colors.destructiveBorder,
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              safety.lockMessage,
              style: AppTypography.bodyMediumRegular.copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (reasons.isNotEmpty) ...[
              SizedBox(height: AppSpacing.md),
              Text(
                'Flagged: ${reasons.join(', ')}.',
                style: AppTypography.bodySmallItalic.copyWith(
                  color: colors.textTertiary,
                ),
              ),
            ],
            SizedBox(height: AppSpacing.xl),
            PillButton(
              variant: PillButtonVariant.outline,
              label: clearedLabel,
              icon: AppIcons.shield,
              height: AppSizes.s48,
              labelStyle: AppTypography.labelLargeSemiBold,
              isLoading: safety.isBusy,
              onPressed: () => _confirm(context, safety),
            ),
          ],
        ),
      ),
    );
  }
}
