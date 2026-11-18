import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';

class CalStageCard extends StatelessWidget {
  const CalStageCard({
    super.key,
    required this.stage,
    required this.onOpen,
    this.onSetCurrent,
  });

  final CalStageItem stage;
  final VoidCallback onOpen;
  final VoidCallback? onSetCurrent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final muted = stage.isLocked ? colors.textTertiary : colors.textPrimary;

    return PressScale(
      onTap: onOpen,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        borderColor: stage.isCurrent ? colors.primary : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    stage.title,
                    style: AppTypography.bodyMediumSemiBold.copyWith(
                      color: muted,
                    ),
                  ),
                ),
                Text(
                  stage.isCurrent
                      ? 'Current · ${stage.levelLabel}'
                      : stage.isLocked
                      ? 'Locked · ${stage.levelLabel}'
                      : stage.levelLabel,
                  style: AppTypography.captionSemiBold.copyWith(
                    color: stage.isCurrent
                        ? colors.primary
                        : colors.textTertiary,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              stage.prescription,
              style: AppTypography.bodySmallRegularTight.copyWith(
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.xxs),
            Text(
              'Advance when: ${stage.advanceWhen}',
              style: AppTypography.bodySmallRegularTight.copyWith(
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.xxs),
            Text(
              'Cues: ${stage.cues} · Errors: ${stage.errors}',
              style: AppTypography.bodySmallRegularTight.copyWith(
                color: colors.textTertiary,
              ),
            ),
            if (onSetCurrent != null &&
                !stage.isCurrent &&
                !stage.isLocked) ...[
              SizedBox(height: AppSpacing.md),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSetCurrent,
                child: Text(
                  'This is my current stage',
                  style: AppTypography.captionSemiBold.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
