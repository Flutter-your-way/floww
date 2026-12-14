import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/services/muscle_targeting.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/muscle_activation_row.dart';
import 'package:floww/core/workout/widgets/spinning_muscle_figure.dart';
import 'package:floww/core/workout/widgets/workout_chip.dart';

class MuscleFocusCard extends StatelessWidget {
  const MuscleFocusCard({
    super.key,
    required this.muscles,
    required this.targets,
    required this.mesh,
    this.onViewAnatomy,
  });

  final List<MuscleFocusEntry> muscles;
  final MuscleTargets targets;
  final AnatomyMesh? mesh;
  final VoidCallback? onViewAnatomy;

  static const int _figureFlex = 2;
  static const int _listFlex = 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: 'Muscle Focus',
            titleStyle: AppTypography.heading4SemiBold.copyWith(
              color: colors.textPrimary,
            ),
            trailing: WorkoutChip(
              label: 'View Anatomy',
              tone: WorkoutChipTone.accent,
              onTap: onViewAnatomy,
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: _figureFlex,
                child: SpinningMuscleFigure(targets: targets, mesh: mesh),
              ),
              SizedBox(width: AppSpacing.xl),
              Expanded(
                flex: _listFlex,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < muscles.length; i++) ...[
                      if (i > 0) SizedBox(height: AppSpacing.lg),
                      MuscleActivationRow(muscle: muscles[i]),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
