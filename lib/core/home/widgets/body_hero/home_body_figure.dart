import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_layout.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/models/muscle_recovery_status.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_figure.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_renderer.dart';
import 'package:floww/core/recovery/widgets/muscle_status_palette.dart';

class HomeBodyFigure extends StatelessWidget {
  const HomeBodyFigure({
    super.key,
    required this.mesh,
    required this.statuses,
    required this.yaw,
  });

  static const Size _ring = Size(152, AppSizes.s24);

  final AnatomyMesh? mesh;
  final Map<MuscleGroup, MuscleRecoveryStatus> statuses;
  final ValueNotifier<double> yaw;

  @override
  Widget build(BuildContext context) {
    final mesh = this.mesh;
    if (mesh == null) return const SizedBox.expand();
    final colors = context.colors;

    return AnatomyFigure(
      mesh: mesh,
      palette: {
        for (final entry in statuses.entries)
          entry.key: entry.value.mapColor(colors),
      },
      glow: true,
      intro: !MediaQuery.disableAnimationsOf(context),
      introTurn: 0,
      returnsHome: false,
      yaw: yaw,
      floorRing: AnatomyFloorRing(
        size: _ring,
        inset: HomeBodyLayout.floorInset,
        stroke: AppSizes.s1,
        color: colors.bodyMarker.withValues(alpha: AppOpacity.iconGlow),
      ),
    );
  }
}
