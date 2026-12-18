import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_info_note.dart';
import 'package:floww/config/widgets/cards/app_toggle_card.dart';
import 'package:floww/config/widgets/cards/tip_card.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/core/calisthenics/widgets/cal_gate_input_row.dart';
import 'package:floww/core/calisthenics/widgets/cal_placement_card.dart';
import 'package:floww/core/calisthenics/widgets/cal_screen_card.dart';
import 'package:floww/core/gym/view_models/gym_placement_view_model.dart';
import 'package:floww/core/gym/widgets/gym_lift_input_card.dart';
import 'package:floww/core/gym/widgets/gym_placement_progress.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class GymPlacementView extends StatelessWidget {
  const GymPlacementView({super.key});

  static const String _recentLabel = 'Last 4 wk';
  static const String _resultLabel = 'Your tests place you at';

  Future<void> _save(
    BuildContext context,
    GymPlacementViewModel viewModel,
  ) async {
    HapticManager.success();
    final outcome = await viewModel.save();
    if (outcome != null && context.mounted) {
      NavigationService.instance.pop(outcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GymPlacementViewModel>(
      builder: (context, viewModel, child) {
        return InnerPageScaffold(
          title: viewModel.title,
          onBack: () => NavigationService.instance.pop(),
          footer: viewModel.isLoading
              ? null
              : PillButton(
                  variant: PillButtonVariant.primary,
                  label: viewModel.saveLabel,
                  icon: AppIcons.check,
                  isLoading: viewModel.isSaving,
                  onPressed: viewModel.canSave
                      ? () => _save(context, viewModel)
                      : null,
                ),
          children: [
            if (viewModel.isLoading)
              const AppSectionLoader()
            else
              _Body(viewModel: viewModel),
          ],
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.viewModel});

  final GymPlacementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final summary = viewModel.summary;
    final screens = viewModel.screens;
    final lifts = viewModel.lifts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TipCard.note(title: viewModel.intro),
        if (viewModel.bloodPressureNote case final note?) ...[
          SizedBox(height: AppSpacing.lg),
          TipCard.note(title: note, icon: AppIcons.heartRate),
        ],
        if (screens.isNotEmpty) ...[
          SizedBox(height: AppSpacing.xl3),
          SectionLabel(label: viewModel.screensTitle),
          SizedBox(height: AppSpacing.md),
          TipCard.note(title: viewModel.screensNote, icon: AppIcons.shield),
          for (final screen in screens) ...[
            SizedBox(height: AppSpacing.lg),
            CalScreenCard(
              screen: screen,
              onSet: (passed) {
                HapticManager.selection();
                viewModel.setScreen(screen.id, passed);
              },
            ),
          ],
        ],
        SizedBox(height: AppSpacing.xl3),
        SectionLabel(label: viewModel.gatesTitle),
        for (final gate in viewModel.gates) ...[
          SizedBox(height: AppSpacing.md),
          CalGateInputRow(
            gate: gate,
            onChanged: (value) => viewModel.setGate(gate.id, value),
          ),
        ],
        if (lifts.isNotEmpty) ...[
          SizedBox(height: AppSpacing.xl3),
          SectionLabel(label: viewModel.liftsTitle),
          SizedBox(height: AppSpacing.md),
          TipCard.note(title: viewModel.liftsNote, icon: AppIcons.skillLevel),
          if (viewModel.bodyweightNote case final note?) ...[
            SizedBox(height: AppSpacing.md),
            TipCard.note(title: note, icon: AppIcons.warning),
          ],
          for (final lift in lifts) ...[
            SizedBox(height: AppSpacing.md),
            GymLiftInputCard(
              lift: lift,
              recentLabel: GymPlacementView._recentLabel,
              onLoad: (steps) => viewModel.adjustLoad(lift.id, steps),
              onReps: (delta) => viewModel.adjustReps(lift.id, delta),
              onRecent: (value) {
                HapticManager.selection();
                viewModel.setTrainedRecently(lift.id, value);
              },
            ),
          ],
        ],
        SizedBox(height: AppSpacing.xl3),
        CalPlacementCard(
          label: GymPlacementView._resultLabel,
          level: summary.level,
          program: summary.program,
          footer: GymPlacementProgress(
            summary: summary,
            note: viewModel.rebuildNote,
          ),
        ),
        if (viewModel.canStartLower) ...[
          SizedBox(height: AppSpacing.lg),
          AppToggleCard(
            icon: AppIcons.skillLevel,
            title: viewModel.lowerLabel,
            subtitle: viewModel.lowerNote,
            value: viewModel.startLower,
            onChanged: viewModel.setStartLower,
          ),
        ],
        if (!viewModel.canSave && !viewModel.isSaving) ...[
          SizedBox(height: AppSpacing.xl),
          Center(
            child: AppInfoNote(
              text: viewModel.screensPending,
              icon: AppIcons.info,
            ),
          ),
        ],
        if (viewModel.errorMessage case final error?) ...[
          SizedBox(height: AppSpacing.lg),
          TipCard.note(title: error, icon: AppIcons.warning),
        ],
      ],
    );
  }
}
