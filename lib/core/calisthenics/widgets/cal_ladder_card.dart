import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';

class CalLadderCard extends StatelessWidget {
  const CalLadderCard({super.key, required this.ladder});

  static const double _stepWidth = AppSizes.s28;

  final CalLadderItem ladder;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            ladder.name,
            style: AppTypography.bodyLargeSemiBoldTight.copyWith(
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'Climb a step when you hit the standard on 2 consecutive sessions.',
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textTertiary,
            ),
          ),
          for (final step in ladder.steps) ...[
            SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                SizedBox(
                  width: _stepWidth,
                  child: Text(
                    '${step.step}',
                    style: AppTypography.bodyMediumSemiBold.copyWith(
                      color: step.isYourLevel
                          ? colors.primary
                          : colors.textTertiary,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.name,
                        style: AppTypography.bodyMediumSemiBold.copyWith(
                          color: step.isYourLevel
                              ? colors.textPrimary
                              : colors.textSecondary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${step.levelLabel} · ${step.target} · advance: '
                        '${step.advanceWhen}',
                        style: AppTypography.bodySmallRegularTight.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Regress if: ${step.regressIf} · ${step.cues}',
                        style: AppTypography.bodySmallRegularTight.copyWith(
                          color: colors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
