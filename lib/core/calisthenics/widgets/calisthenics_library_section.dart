import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/calisthenics/widgets/cal_hub_tile_card.dart';
import 'package:floww/core/calisthenics/widgets/cal_principles_hero_card.dart';
import 'package:floww/core/calisthenics/widgets/cal_routine_card.dart';

class CalisthenicsLibrarySection extends StatelessWidget {
  const CalisthenicsLibrarySection({
    super.key,
    required this.overview,
    required this.principlesTitle,
    required this.principlesSummary,
    required this.showPrinciplesBadge,
    required this.onOpenPrinciples,
    required this.onOpenSection,
    required this.onOpenMove,
  });

  final CalLibraryOverview overview;
  final String principlesTitle;
  final String principlesSummary;
  final bool showPrinciplesBadge;
  final VoidCallback onOpenPrinciples;
  final ValueChanged<CalHubSection> onOpenSection;
  final ValueChanged<String> onOpenMove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalPrinciplesHeroCard(
          title: principlesTitle,
          summary: principlesSummary,
          showBadge: showPrinciplesBadge,
          onOpen: onOpenPrinciples,
        ),
        SizedBox(height: AppSpacing.xl),
        SectionLabel(label: overview.programTitle),
        SizedBox(height: AppSpacing.xs),
        Text(
          overview.programSubtitle,
          style: AppTypography.bodySmallRegularTight.copyWith(
            color: colors.textSecondary,
          ),
        ),
        for (final tile in overview.tiles) ...[
          SizedBox(height: AppSpacing.lg),
          CalHubTileCard(tile: tile, onOpen: onOpenSection),
        ],
        SizedBox(height: AppSpacing.lg),
        CalHubTileCard(
          tile: const CalHubTileItem(
            section: CalHubSection.program,
            title: 'Calisthenics hub',
            subtitle:
                'Pathway, conditioning, adaptations and the science behind '
                'every rule.',
          ),
          onOpen: onOpenSection,
        ),
        SizedBox(height: AppSpacing.xl3),
        SectionLabel(label: '${overview.dayName} · day routine'),
        SizedBox(height: AppSpacing.lg),
        CalRoutineCard(
          title: 'Warm-up',
          icon: Icons.local_fire_department_outlined,
          items: overview.warmUp,
          onOpen: onOpenMove,
        ),
        SizedBox(height: AppSpacing.lg),
        CalRoutineCard(
          title: 'Cooldown',
          icon: Icons.spa_outlined,
          items: overview.coolDown,
          onOpen: onOpenMove,
        ),
      ],
    );
  }
}
