import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/core/recovery/models/muscle_recovery_data.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/models/muscle_recovery_status.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_figure.dart';
import 'package:floww/core/recovery/widgets/muscle_status_palette.dart';

class MuscleRecoveryCard extends StatelessWidget {
  const MuscleRecoveryCard({
    super.key,
    required this.data,
    required this.mesh,
    this.onTap,
  });

  final MuscleRecoveryData data;
  final AnatomyMesh? mesh;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (const bool.fromEnvironment('PERF_OFF_MUSCLE')) return const SizedBox.shrink();
    return PressScale(
      onTap: onTap,
      haptic: true,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardHeader(
              title: 'Muscle Recovery',
              showChevron: true,
              onTap: onTap,
            ),
            SizedBox(height: AppSpacing.xl),
            _MuscleDiagram(mesh: mesh, statuses: data.statuses),
            SizedBox(height: AppSpacing.xl),
            Container(height: 1, color: context.colors.borderSubtle),
            SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                _RecoveryStat(
                  label: 'Days Since Last Workout',
                  value: '${data.daysSinceLastWorkout}',
                ),
                _RecoveryStat(
                  label: 'In Recovery',
                  value: '${data.inRecoveryCount}',
                ),
              ],
            ),
            SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                _RecoveryStat(
                  label: 'Ready Muscles',
                  value: '${data.readyMusclesCount}',
                ),
                _RecoveryStat(
                  label: 'Fatigued Muscles',
                  value: '${data.fatiguedMusclesCount}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MuscleDiagram extends StatelessWidget {
  const _MuscleDiagram({required this.mesh, required this.statuses});

  final AnatomyMesh? mesh;
  final Map<MuscleGroup, MuscleRecoveryStatus> statuses;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mesh = this.mesh;

    return SizedBox(
      height: AppSizes.s200,
      child: mesh == null
          ? const SizedBox.shrink()
          : AnatomyFigure(
              mesh: mesh,
              interaction: AnatomyInteraction.spring,
              spin: true,
              palette: {
                for (final entry in statuses.entries)
                  entry.key: entry.value.mapColor(colors),
              },
            ),
    );
  }
}

class _RecoveryStat extends StatelessWidget {
  const _RecoveryStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(value, style: context.textTheme.titleLarge),
        ],
      ),
    );
  }
}
