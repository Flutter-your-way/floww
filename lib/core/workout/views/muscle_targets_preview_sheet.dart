import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_figure.dart';
import 'package:floww/core/workout/models/muscle_targets_item.dart';
import 'package:floww/core/workout/widgets/muscle_targets_legend.dart';
import 'package:floww/core/workout/widgets/spinning_muscle_figure.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class MuscleTargetsPreviewSheet extends StatelessWidget {
  const MuscleTargetsPreviewSheet({
    super.key,
    required this.item,
    required this.mesh,
  });

  static Future<void> show({
    required BuildContext context,
    required MuscleTargetsItem item,
    required AnatomyMesh? mesh,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      centered: true,
      builder: (_) => MuscleTargetsPreviewSheet(item: item, mesh: mesh),
    );
  }

  final MuscleTargetsItem item;
  final AnatomyMesh? mesh;

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheet(
      alignment: Alignment.center,
      child: AppSheetPanel(
        title: item.title,
        onClose: () => NavigationService.instance.pop(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppCard(
              variant: AppCardVariant.sunken,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(
                child: SpinningMuscleFigure(
                  targets: item.targets,
                  mesh: mesh,
                  interaction: AnatomyInteraction.free,
                  height: AppSizes.s360,
                ),
              ),
            ),
            SizedBox(height: AppSpacing.xl),
            MuscleTargetsLegend(item: item),
          ],
        ),
      ),
    );
  }
}
