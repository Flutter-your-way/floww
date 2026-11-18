import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/chips/app_status_chip.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';

class CalSkillCard extends StatelessWidget {
  const CalSkillCard({super.key, required this.skill, required this.onOpen});

  final CalSkillCardItem skill;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final goal = skill.isPrimary
        ? 'Primary'
        : skill.isSecondary
        ? 'Secondary'
        : null;

    return PressScale(
      onTap: onOpen,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        borderColor: goal != null ? colors.primary : null,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    skill.name,
                    style: AppTypography.bodyLargeSemiBoldTight.copyWith(
                      color: skill.isLocked
                          ? colors.textTertiary
                          : colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${skill.tierLabel} · ${skill.stageLabel} · ${skill.levels}',
                    style: AppTypography.bodySmallRegularTight.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    skill.statusLabel,
                    style: AppTypography.captionSemiBold.copyWith(
                      color: skill.isLocked
                          ? colors.warning
                          : skill.isReady
                          ? colors.success
                          : colors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            if (goal != null) ...[
              SizedBox(width: AppSpacing.md),
              AppStatusChip(label: goal),
            ],
          ],
        ),
      ),
    );
  }
}
