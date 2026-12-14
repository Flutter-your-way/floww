import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_bullet_card.dart';
import 'package:floww/config/widgets/cards/tip_card.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/core/calisthenics/view_models/calisthenics_hub_view_model.dart';
import 'package:floww/core/calisthenics/widgets/cal_guide_section.dart';
import 'package:floww/core/calisthenics/widgets/cal_stage_card.dart';
import 'package:floww/core/workout/view_models/exercise_library_view_model.dart';
import 'package:floww/core/workout/views/exercise_detail_sheet.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class CalSkillDetailView extends StatelessWidget {
  const CalSkillDetailView({super.key, required this.skillId});

  final String skillId;

  void _openExercise(BuildContext context, String id) {
    HapticManager.light();
    ExerciseDetailSheet.show(
      context: context,
      viewModel: context.read<ExerciseLibraryViewModel>(),
      exerciseId: id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CalisthenicsHubViewModel>(
      builder: (context, viewModel, child) {
        final skill = viewModel.skillOf(skillId);
        final card = viewModel.skillCardOf(skillId);
        return InnerPageScaffold(
          title: skill?.name ?? 'Skill',
          onBack: () => NavigationService.instance.pop(),
          footer: viewModel.isLoading || card == null || !card.canBeGoal
              ? null
              : Row(
                  children: [
                    Expanded(
                      child: PillButton(
                        variant: card.isSecondary
                            ? PillButtonVariant.primary
                            : PillButtonVariant.neutral,
                        large: true,
                        label: card.isSecondary ? 'Secondary ✓' : 'Secondary',
                        onPressed: card.isPrimary
                            ? null
                            : () {
                                HapticManager.selection();
                                viewModel.setGoal(skillId, primary: false);
                              },
                      ),
                    ),
                    SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: PillButton(
                        variant: PillButtonVariant.primary,
                        label: card.isPrimary ? 'Primary ✓' : 'Make primary',
                        isLoading: viewModel.isSaving,
                        onPressed: card.isPrimary
                            ? null
                            : () {
                                HapticManager.success();
                                viewModel.setGoal(skillId, primary: true);
                              },
                      ),
                    ),
                  ],
                ),
          children: [
            if (viewModel.isLoading || skill == null || card == null)
              const AppSectionLoader()
            else
              _SkillContent(
                skillId: skillId,
                viewModel: viewModel,
                onOpenExercise: (id) => _openExercise(context, id),
              ),
          ],
        );
      },
    );
  }
}

class _SkillContent extends StatelessWidget {
  const _SkillContent({
    required this.skillId,
    required this.viewModel,
    required this.onOpenExercise,
  });

  final String skillId;
  final CalisthenicsHubViewModel viewModel;
  final ValueChanged<String> onOpenExercise;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final skill = viewModel.skillOf(skillId)!;
    final card = viewModel.skillCardOf(skillId)!;
    final missing = viewModel.missingOf(skillId);
    final lock = viewModel.lockNoteOf(skillId);
    final guide = viewModel.guideOf(skillId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${card.tierLabel} · ${skill.levelsCovered} · ${card.stageLabel}',
          style: AppTypography.bodySmallMedium.copyWith(
            color: colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        AppBulletCard(
          title: 'About this track',
          icon: AppIcons.calisthenics,
          items: [
            'Prerequisite: ${skill.prerequisite}',
            'Main joint stress: ${skill.jointStress}',
            'Typical time to master: ${skill.timeToMaster}',
            'Equipment: ${skill.equipment}',
            skill.notes,
            viewModel.slotNoteOf(skillId),
          ],
        ),
        if (missing.isNotEmpty) ...[
          SizedBox(height: AppSpacing.lg),
          TipCard.inline(
            title: 'Build first',
            message: missing.join(' · '),
            icon: AppIcons.settings,
          ),
        ],
        if (lock != null) ...[
          SizedBox(height: AppSpacing.lg),
          TipCard.inline(
            title: 'Body check',
            message: lock,
            icon: AppIcons.shield,
          ),
        ],
        SizedBox(height: AppSpacing.xl3),
        const SectionLabel(label: 'Stages'),
        for (final stage in viewModel.stagesOf(skillId)) ...[
          SizedBox(height: AppSpacing.lg),
          CalStageCard(
            stage: stage,
            onOpen: () => onOpenExercise(stage.exerciseId),
            onSetCurrent: () {
              HapticManager.selection();
              viewModel.setStage(
                skillId,
                int.parse(stage.title.split(' ').first),
              );
            },
          ),
        ],
        if (guide != null) ...[
          SizedBox(height: AppSpacing.xl3),
          CalGuideSection(
            guide: guide,
            readinessValues: [
              for (var i = 0; i < guide.readiness.length; i++)
                viewModel.readinessValueOf(skillId, i) ?? 0,
            ],
            verdict: viewModel.readinessVerdictOf(skillId),
            onReadiness: (index, value) =>
                viewModel.setReadiness(skillId, index, value),
          ),
        ],
      ],
    );
  }
}
