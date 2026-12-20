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
import 'package:floww/core/recovery/widgets/orbiting_glint_border.dart';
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
    if (const bool.fromEnvironment('PERF_OFF_MUSCLE')) {
      return const SizedBox.shrink();
    }
    return PressScale(
      onTap: onTap,
      haptic: true,
      child: AppCard(
        borderColor: Colors.transparent,
        padding: EdgeInsets.zero,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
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
                ],
              ),
            ),
            const Positioned.fill(child: OrbitingGlintBorder()),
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
