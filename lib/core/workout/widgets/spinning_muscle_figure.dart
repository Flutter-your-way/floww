import 'package:flutter/material.dart';

import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/services/muscle_targeting.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_figure.dart';
import 'package:floww/core/recovery/widgets/muscle_emphasis_palette.dart';

class SpinningMuscleFigure extends StatelessWidget {
  const SpinningMuscleFigure({
    super.key,
    required this.targets,
    required this.mesh,
    this.interaction = AnatomyInteraction.none,
    this.height,
  });

  final MuscleTargets targets;
  final AnatomyMesh? mesh;
  final AnatomyInteraction interaction;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final mesh = this.mesh;
    final height = this.height;
    final figure = mesh == null
        ? const SizedBox.shrink()
        : AnatomyFigure(
            mesh: mesh,
            palette: targets.paletteOf(context.colors),
            interaction: interaction,
            spin: true,
            glow: true,
          );

    if (height == null) {
      return AspectRatio(
        aspectRatio: AnatomyFigure.aspectRatio,
        child: figure,
      );
    }

    return SizedBox(
      width: height * AnatomyFigure.aspectRatio,
      height: height,
      child: figure,
    );
  }
}
