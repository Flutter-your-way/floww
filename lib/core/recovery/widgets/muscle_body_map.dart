import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_body_side.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/models/muscle_recovery_item.dart';
import 'package:floww/core/recovery/models/muscle_recovery_status.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_figure.dart';
import 'package:floww/core/recovery/widgets/muscle_recovery_tooltip.dart';
import 'package:floww/core/recovery/widgets/muscle_status_palette.dart';

class MuscleBodyMap extends StatelessWidget {
  const MuscleBodyMap({
    super.key,
    required this.mesh,
    required this.statuses,
    required this.side,
    required this.onSelect,
    required this.onSideChanged,
    this.selected,
  });

  final AnatomyMesh mesh;
  final Map<MuscleGroup, MuscleRecoveryStatus> statuses;
  final MuscleBodySide side;
  final ValueChanged<MuscleGroup> onSelect;
  final ValueChanged<MuscleBodySide> onSideChanged;
  final MuscleRecoveryItem? selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = this.selected;

    return AnatomyFigure(
      mesh: mesh,
      palette: {
        for (final entry in statuses.entries)
          entry.key: entry.value.mapColor(colors),
      },
      side: side,
      interaction: AnatomyInteraction.free,
      selected: selected?.group,
      onSelect: onSelect,
      onSideChanged: onSideChanged,
      glow: true,
      intro: true,
      labelColor: selected?.status.highlightColor(colors),
      label: selected == null
          ? null
          : _TooltipPop(
              key: ValueKey(selected.group),
              child: MuscleRecoveryTooltip(item: selected),
            ),
    );
  }
}

class _TooltipPop extends StatelessWidget {
  const _TooltipPop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.expand,
      curve: AppMotion.expandCurve,
      child: child,
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.scale(
          scale:
              AppMotion.tooltipStartScale +
              (1 - AppMotion.tooltipStartScale) * progress,
          child: child,
        ),
      ),
    );
  }
}
