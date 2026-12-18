import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/workout/widgets/segmented_level_bar.dart';
import 'package:floww/core/yoga/models/yoga_class_view_data.dart';

class YogaStepGuide extends StatelessWidget {
  const YogaStepGuide({super.key, required this.step});

  final YogaStepItem step;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedLevelBar(filled: step.position, total: step.count),
        SizedBox(height: AppSpacing.lg),
        Text(
          step.counterLabel.toUpperCase(),
          style: AppTypography.labelSmallSemiBold.copyWith(
            color: colors.primary,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          step.title,
          style: AppTypography.bodyLargeSemiBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          step.instruction,
          style: AppTypography.bodyMediumRegular.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
