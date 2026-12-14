import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_figure.dart';
import 'package:floww/core/workout/models/muscle_targets_item.dart';
import 'package:floww/core/workout/views/muscle_targets_preview_sheet.dart';
import 'package:floww/core/workout/widgets/muscle_targets_legend.dart';
import 'package:floww/core/workout/widgets/spinning_muscle_figure.dart';

class MuscleTargetsCard extends StatelessWidget {
  const MuscleTargetsCard({
    super.key,
    required this.item,
    required this.mesh,
    this.figureHeight = AppSizes.s160,
  });

  final MuscleTargetsItem item;
  final AnatomyMesh? mesh;
  final double figureHeight;

  void _openPreview(BuildContext context) {
    HapticManager.light();
    MuscleTargetsPreviewSheet.show(context: context, item: item, mesh: mesh);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: item.title,
            titleStyle: AppTypography.heading4SemiBold.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openPreview(context),
                child: SpinningMuscleFigure(
                  targets: item.targets,
                  mesh: mesh,
                  interaction: AnatomyInteraction.spring,
                  height: figureHeight,
                ),
              ),
              SizedBox(width: AppSpacing.xl3),
              Expanded(child: MuscleTargetsLegend(item: item)),
            ],
          ),
        ],
      ),
    );
  }
}
