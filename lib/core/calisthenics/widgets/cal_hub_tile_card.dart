import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';

class CalHubTileCard extends StatelessWidget {
  const CalHubTileCard({super.key, required this.tile, required this.onOpen});

  static const Map<CalHubSection, IconData> _icons = {
    CalHubSection.program: Icons.event_note_rounded,
    CalHubSection.retest: Icons.fact_check_outlined,
    CalHubSection.screening: Icons.health_and_safety_outlined,
    CalHubSection.skills: Icons.sports_gymnastics,
    CalHubSection.levels: Icons.stairs_outlined,
    CalHubSection.ladders: Icons.trending_up_rounded,
    CalHubSection.routine: Icons.local_fire_department_outlined,
    CalHubSection.conditioning: Icons.directions_walk_rounded,
    CalHubSection.adaptations: Icons.tune_rounded,
    CalHubSection.principles: Icons.menu_book_outlined,
  };

  final CalHubTileItem tile;
  final ValueChanged<CalHubSection> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: () => onOpen(tile.section),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        borderColor: tile.isAlert ? colors.warning : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardHeader(
              title: tile.title,
              icon: _icons[tile.section],
              iconColor: tile.isAlert ? colors.warning : colors.primary,
              showChevron: true,
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              tile.subtitle,
              style: AppTypography.bodySmallRegularTight.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
