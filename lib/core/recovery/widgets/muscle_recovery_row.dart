import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/recovery/models/muscle_recovery_item.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/widgets/muscle_status_palette.dart';
import 'package:floww/core/recovery/widgets/muscle_thumbnail.dart';

class MuscleRecoveryRow extends StatelessWidget {
  const MuscleRecoveryRow({
    super.key,
    required this.item,
    required this.subtitle,
    required this.mesh,
  });

  final MuscleRecoveryItem item;
  final String subtitle;
  final AnatomyMesh? mesh;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mesh = this.mesh;

    return Row(
      children: [
        if (mesh == null)
          const SizedBox.square(dimension: AppSizes.s40)
        else
          MuscleThumbnail(
            group: item.group,
            color: item.status.mapColor(colors),
            mesh: mesh,
          ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.group.label,
                style: AppTypography.labelMediumSemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                subtitle,
                style: AppTypography.bodyXSmallMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Text(
          '${item.percent}%',
          style: AppTypography.bodyMediumBold.copyWith(
            color: item.status.valueColor(colors),
          ),
        ),
      ],
    );
  }
}
