import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_body_side.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/services/muscle_targeting.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_figure.dart';
import 'package:floww/core/recovery/widgets/muscle_emphasis_palette.dart';

class MuscleFigures extends StatelessWidget {
  const MuscleFigures({
    super.key,
    required this.targets,
    required this.mesh,
    this.height = AppSizes.s108,
    this.spacing = AppSpacing.md,
    this.labelled = false,
  });

  final MuscleTargets targets;
  final AnatomyMesh? mesh;
  final double height;
  final double spacing;
  final bool labelled;

  @override
  Widget build(BuildContext context) {
    final palette = targets.paletteOf(context.colors);
    final front = _MuscleFigure(
      side: MuscleBodySide.front,
      mesh: mesh,
      palette: palette,
      labelled: labelled,
      height: height,
    );
    final back = _MuscleFigure(
      side: MuscleBodySide.back,
      mesh: mesh,
      palette: palette,
      labelled: labelled,
      height: height,
    );

    if (!labelled) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          front,
          SizedBox(width: spacing),
          back,
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: front),
        SizedBox(width: spacing),
        Expanded(child: back),
      ],
    );
  }
}

class _MuscleFigure extends StatelessWidget {
  const _MuscleFigure({
    required this.side,
    required this.mesh,
    required this.palette,
    required this.height,
    required this.labelled,
  });

  final MuscleBodySide side;
  final AnatomyMesh? mesh;
  final Map<MuscleGroup, Color> palette;
  final double height;
  final bool labelled;

  @override
  Widget build(BuildContext context) {
    final mesh = this.mesh;
    final figure = SizedBox(
      width: labelled ? null : height * AnatomyFigure.aspectRatio,
      height: height,
      child: mesh == null
          ? null
          : AnatomyFigure(
              mesh: mesh,
              palette: palette,
              side: side,
              glow: labelled,
            ),
    );

    if (!labelled) return figure;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          side.label.toUpperCase(),
          style: AppTypography.captionSemiBold.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        figure,
      ],
    );
  }
}
