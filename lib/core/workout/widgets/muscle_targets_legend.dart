import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/recovery/models/muscle_emphasis.dart';
import 'package:floww/core/recovery/widgets/muscle_emphasis_palette.dart';
import 'package:floww/core/workout/models/muscle_targets_item.dart';

class MuscleTargetsLegend extends StatelessWidget {
  const MuscleTargetsLegend({super.key, required this.item});

  final MuscleTargetsItem item;

  @override
  Widget build(BuildContext context) {
    final primaryLabel = item.primaryLabel;
    final secondaryLabel = item.secondaryLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (primaryLabel != null)
          _EmphasisLegend(
            emphasis: MuscleEmphasis.primary,
            muscles: primaryLabel,
          ),
        if (primaryLabel != null && secondaryLabel != null)
          SizedBox(height: AppSpacing.xl),
        if (secondaryLabel != null)
          _EmphasisLegend(
            emphasis: MuscleEmphasis.secondary,
            muscles: secondaryLabel,
          ),
      ],
    );
  }
}

class _EmphasisLegend extends StatelessWidget {
  const _EmphasisLegend({required this.emphasis, required this.muscles});

  final MuscleEmphasis emphasis;
  final String muscles;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: AppSizes.s10,
              height: AppSizes.s10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: emphasis.mapColor(colors),
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Text(
              emphasis.label.toUpperCase(),
              style: AppTypography.captionSemiBold.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          muscles,
          style: AppTypography.bodySmallMediumTight.copyWith(
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
