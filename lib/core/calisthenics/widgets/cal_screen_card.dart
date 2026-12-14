import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/config/constants/app_icons.dart';

class CalScreenCard extends StatelessWidget {
  const CalScreenCard({super.key, required this.screen, required this.onSet});

  final CalScreenItem screen;
  final ValueChanged<bool> onSet;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final passed = screen.passed;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      borderColor: screen.isDue ? colors.warning : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            screen.title,
            style: AppTypography.bodyLargeSemiBoldTight.copyWith(
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            screen.how,
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'Pass: ${screen.pass}',
            style: AppTypography.bodySmallMedium.copyWith(
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'If it fails: ${screen.onFail}',
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textTertiary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'Locks: ${screen.locks} · Check again: ${screen.retest}',
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textTertiary,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: PillButton(
                  variant: passed == true
                      ? PillButtonVariant.primary
                      : PillButtonVariant.neutral,
                  large: false,
                  label: 'Pass',
                  icon: AppIcons.check,
                  onPressed: () => onSet(true),
                ),
              ),
              SizedBox(width: AppSpacing.lg),
              Expanded(
                child: PillButton(
                  variant: passed == false
                      ? PillButtonVariant.primary
                      : PillButtonVariant.neutral,
                  large: false,
                  label: 'Not yet',
                  icon: AppIcons.close,
                  onPressed: () => onSet(false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
