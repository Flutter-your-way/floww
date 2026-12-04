import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_figure.dart';

class MuscleThumbnail extends StatelessWidget {
  const MuscleThumbnail({
    super.key,
    required this.group,
    required this.color,
    required this.mesh,
    this.focused = false,
  });

  static const double _focusTurn = 0.4;

  final MuscleGroup group;
  final Color color;
  final AnatomyMesh mesh;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: AppSizes.s40,
      height: AppSizes.s40,
      padding: focused
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(vertical: AppSpacing.xs),
      clipBehavior: Clip.antiAlias,
      decoration: AppShapes.decoration(
        color: colors.backgroundPrimary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(color: colors.borderGlow, width: AppSizes.s1),
      ),
      child: AnatomyFigure(
        mesh: mesh,
        palette: {group: color},
        side: group.primarySide,
        turn: focused ? _focusTurn : 0,
        focus: focused ? group : null,
        interaction: AnatomyInteraction.none,
      ),
    );
  }
}
