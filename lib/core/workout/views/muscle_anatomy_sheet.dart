import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/cards/tip_card.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/muscle_activation_card.dart';
import 'package:floww/core/workout/widgets/muscle_figures.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class MuscleAnatomySheet extends StatelessWidget {
  const MuscleAnatomySheet({
    super.key,
    required this.anatomy,
    required this.mesh,
  });

  static Future<void> show({
    required BuildContext context,
    required MuscleAnatomyItem anatomy,
    required AnatomyMesh? mesh,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => MuscleAnatomySheet(anatomy: anatomy, mesh: mesh),
    );
  }

  final MuscleAnatomyItem anatomy;
  final AnatomyMesh? mesh;

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheet(
      child: AppSheetPanel(
        title: 'Muscle Anatomy',
        subtitle: anatomy.subtitle,
        onClose: () => NavigationService.instance.pop(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppCard(
              variant: AppCardVariant.sunken,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xl,
              ),
              child: MuscleFigures(
                targets: anatomy.targets,
                mesh: mesh,
                height: AppSizes.s160,
                spacing: AppSpacing.xl,
                labelled: true,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            MuscleActivationCard(muscles: anatomy.muscles),
            SizedBox(height: AppSpacing.lg),
            TipCard.stacked(
              title: 'Recovery Tip',
              message: anatomy.recoveryTip,
              icon: AppIcons.insight,
            ),
          ],
        ),
      ),
    );
  }
}
