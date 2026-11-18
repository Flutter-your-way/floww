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
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/view_models/calisthenics_hub_view_model.dart';
import 'package:floww/core/calisthenics/widgets/cal_gate_input_row.dart';
import 'package:floww/core/calisthenics/widgets/cal_hub_tile_card.dart';
import 'package:floww/core/calisthenics/widgets/cal_ladder_card.dart';
import 'package:floww/core/calisthenics/widgets/cal_placement_card.dart';
import 'package:floww/core/calisthenics/widgets/cal_program_card.dart';
import 'package:floww/core/calisthenics/widgets/cal_routine_card.dart';
import 'package:floww/core/calisthenics/widgets/cal_screen_card.dart';
import 'package:floww/core/calisthenics/widgets/cal_skill_card.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class CalisthenicsHubView extends StatelessWidget {
  const CalisthenicsHubView({super.key});

  static const Map<CalHubSection, String> _titles = {
    CalHubSection.program: 'Your program',
    CalHubSection.retest: 'Gate retest',
    CalHubSection.screening: 'Screening',
    CalHubSection.skills: 'Skills',
    CalHubSection.levels: 'Levels & programs',
    CalHubSection.ladders: 'Progressions',
    CalHubSection.routine: 'Warm-up & cooldown',
    CalHubSection.conditioning: 'Conditioning & mobility',
    CalHubSection.adaptations: 'Adaptations',
    CalHubSection.principles: 'Science & safety',
  };

  static const List<CalHubSection> _more = [
    CalHubSection.conditioning,
    CalHubSection.adaptations,
    CalHubSection.principles,
  ];

  static const Map<CalHubSection, String> _moreSubtitles = {
    CalHubSection.conditioning: 'Zone-2 base and mobility targets for skills.',
    CalHubSection.adaptations:
        'Body size, age, pregnancy, injury, no equipment.',
    CalHubSection.principles: 'The training science and stop rules.',
  };

  Future<void> _open(
    BuildContext context,
    CalisthenicsHubViewModel viewModel,
    CalHubSection section,
  ) async {
    HapticManager.light();
    final result = await NavigationService.instance.push(
      AppRouter.calisthenicsHub,
      arguments: CalHubArgs(
        courseId: viewModel.program.courseId,
        section: section,
      ),
    );
    if (result is CalPathwayDecision && context.mounted) {
      NavigationService.instance.pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CalisthenicsHubViewModel>(
      builder: (context, viewModel, child) {
        final section = viewModel.initialSection;
        return InnerPageScaffold(
          title: section == null ? viewModel.title : _titles[section]!,
          onBack: () => NavigationService.instance.pop(),
          footer: _footerOf(context, viewModel, section),
          children: [
            if (viewModel.isLoading)
              const AppSectionLoader()
            else
              switch (section) {
                null => _Overview(
                  viewModel: viewModel,
                  more: [
                    for (final item in _more)
                      CalHubTileItem(
                        section: item,
                        title: _titles[item]!,
                        subtitle: _moreSubtitles[item]!,
                      ),
                  ],
                  onOpen: (item) => _open(context, viewModel, item),
                ),
                CalHubSection.retest => _Retest(viewModel: viewModel),
                CalHubSection.screening => _Screening(viewModel: viewModel),
                CalHubSection.skills => _Skills(viewModel: viewModel),
                CalHubSection.levels => _Levels(viewModel: viewModel),
                CalHubSection.ladders => _Ladders(viewModel: viewModel),
                CalHubSection.conditioning => _Bullets(
                  rows: viewModel.conditioning,
                  icon: Icons.directions_walk_rounded,
                ),
                CalHubSection.adaptations => _Bullets(
                  rows: viewModel.adaptations,
                  icon: Icons.tune_rounded,
                ),
                CalHubSection.principles => _Principles(viewModel: viewModel),
                CalHubSection.program || CalHubSection.routine => _Overview(
                  viewModel: viewModel,
                  more: const [],
                  onOpen: (item) => _open(context, viewModel, item),
                ),
              },
          ],
        );
      },
    );
  }

  Widget? _footerOf(
    BuildContext context,
    CalisthenicsHubViewModel viewModel,
    CalHubSection? section,
  ) {
    if (viewModel.isLoading) return null;
    return switch (section) {
      CalHubSection.screening => PillButton(
        variant: PillButtonVariant.primary,
        label: 'Save screening',
        icon: Icons.check_rounded,
        isLoading: viewModel.isSaving,
        onPressed: viewModel.hasScreenChanges
            ? () async {
                HapticManager.success();
                final saved = await viewModel.saveScreens();
                if (saved && context.mounted) {
                  NavigationService.instance.pop();
                }
              }
            : null,
      ),
      CalHubSection.retest => PillButton(
        variant: PillButtonVariant.primary,
        label: 'Save retest & apply pathway',
        icon: Icons.route_rounded,
        isLoading: viewModel.isSaving,
        onPressed: () async {
          HapticManager.success();
          final decision = await viewModel.submitRetest();
          if (decision != null && context.mounted) {
            NavigationService.instance.pop(decision);
          }
        },
      ),
      _ => null,
    };
  }
}

class _Overview extends StatelessWidget {
  const _Overview({
    required this.viewModel,
    required this.more,
    required this.onOpen,
  });

  final CalisthenicsHubViewModel viewModel;
  final List<CalHubTileItem> more;
  final ValueChanged<CalHubSection> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final overview = viewModel.overview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          overview.programTitle,
          style: AppTypography.bodyXLargeBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          overview.programSubtitle,
          style: AppTypography.bodySmallRegularTight.copyWith(
            color: colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        CalPlacementCard(
          label: CalisthenicsHubViewModel.placementLabel,
          level: viewModel.placementLevel,
          program: viewModel.placementProgram,
        ),
        for (final tile in [...overview.tiles, ...more]) ...[
          SizedBox(height: AppSpacing.lg),
          CalHubTileCard(tile: tile, onOpen: onOpen),
        ],
        SizedBox(height: AppSpacing.xl3),
        SectionLabel(label: '${overview.dayName} · day routine'),
        SizedBox(height: AppSpacing.lg),
        CalRoutineCard(
          title: 'Warm-up',
          icon: Icons.local_fire_department_outlined,
          items: overview.warmUp,
        ),
        SizedBox(height: AppSpacing.lg),
        CalRoutineCard(
          title: 'Cooldown',
          icon: Icons.spa_outlined,
          items: overview.coolDown,
        ),
        SizedBox(height: AppSpacing.xl3),
        AppBulletCard(
          title: 'Pathway',
          icon: Icons.route_rounded,
          items: [
            for (final row in viewModel.pathway)
              '${row.title}: ${row.lines.where((l) => l.isNotEmpty).join(' · ')}',
          ],
        ),
      ],
    );
  }
}

class _Retest extends StatelessWidget {
  const _Retest({required this.viewModel});

  final CalisthenicsHubViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final preview = viewModel.previewDecision();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(label: viewModel.retestTitle),
        SizedBox(height: AppSpacing.md),
        AppBulletCard(
          title: 'How to test',
          icon: Icons.rule_rounded,
          items: viewModel.gateRules,
        ),
        for (final gate in viewModel.retestGates) ...[
          SizedBox(height: AppSpacing.md),
          CalGateInputRow(
            gate: gate,
            onChanged: (value) => viewModel.setGate(gate.id, value),
          ),
        ],
        SizedBox(height: AppSpacing.lg),
        TipCard.inline(
          title: viewModel.retestSummary,
          message: '${preview.title}. ${preview.message}',
          icon: Icons.route_rounded,
        ),
        if (viewModel.errorMessage case final error?) ...[
          SizedBox(height: AppSpacing.lg),
          TipCard.note(title: error, icon: Icons.error_outline_rounded),
        ],
      ],
    );
  }
}

class _Screening extends StatelessWidget {
  const _Screening({required this.viewModel});

  final CalisthenicsHubViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TipCard.note(title: viewModel.screeningIntro),
        for (final screen in viewModel.screens) ...[
          SizedBox(height: AppSpacing.lg),
          CalScreenCard(
            screen: screen,
            onSet: (passed) {
              HapticManager.selection();
              viewModel.setScreen(screen.id, passed);
            },
          ),
        ],
        if (viewModel.errorMessage case final error?) ...[
          SizedBox(height: AppSpacing.lg),
          TipCard.note(title: error, icon: Icons.error_outline_rounded),
        ],
      ],
    );
  }
}

class _Skills extends StatelessWidget {
  const _Skills({required this.viewModel});

  final CalisthenicsHubViewModel viewModel;

  Future<void> _open(String id) async {
    HapticManager.light();
    await NavigationService.instance.push(
      AppRouter.calisthenicsSkill,
      arguments: CalSkillArgs(
        skillId: id,
        courseId: viewModel.program.courseId,
      ),
    );
    await viewModel.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppBulletCard(
          title: 'How skill goals work',
          icon: Icons.flag_outlined,
          items: viewModel.priorityModel,
        ),
        for (final skill in viewModel.skills) ...[
          SizedBox(height: AppSpacing.lg),
          CalSkillCard(skill: skill, onOpen: () => _open(skill.id)),
        ],
        SizedBox(height: AppSpacing.lg),
        Text(
          viewModel.skillsFootnote,
          style: AppTypography.bodySmallItalic.copyWith(
            color: context.colors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _Levels extends StatelessWidget {
  const _Levels({required this.viewModel});

  final CalisthenicsHubViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final level in viewModel.levels) ...[
          SectionLabel(
            label: level.isYourLevel ? '${level.title} · you' : level.title,
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            '${level.intro} ${level.gatesLine}',
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
          for (final program in level.programs) ...[
            SizedBox(height: AppSpacing.lg),
            CalProgramCard(program: program),
          ],
          SizedBox(height: AppSpacing.xl3),
        ],
      ],
    );
  }
}

class _Ladders extends StatelessWidget {
  const _Ladders({required this.viewModel});

  final CalisthenicsHubViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final ladder in viewModel.ladders) ...[
          CalLadderCard(ladder: ladder),
          SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.rows, required this.icon});

  final List<CalInfoRowItem> rows;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows) ...[
          AppBulletCard(
            title: row.title,
            icon: icon,
            items: [
              for (final line in row.lines)
                if (line.isNotEmpty) line,
            ],
          ),
          SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }
}

class _Principles extends StatelessWidget {
  const _Principles({required this.viewModel});

  final CalisthenicsHubViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppBulletCard(
          title: 'How to train',
          icon: Icons.bolt_rounded,
          items: viewModel.principles,
        ),
        SizedBox(height: AppSpacing.lg),
        AppBulletCard(
          title: 'Safety & scope',
          icon: Icons.health_and_safety_outlined,
          items: viewModel.safety,
        ),
      ],
    );
  }
}
