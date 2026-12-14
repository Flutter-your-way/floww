import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class CalHubTileCard extends StatelessWidget {
  const CalHubTileCard({super.key, required this.tile, required this.onOpen});

  static const Map<CalHubSection, IconData> _icons = {
    CalHubSection.program: AppIcons.calendar,
    CalHubSection.retest: AppIcons.program,
    CalHubSection.screening: AppIcons.shield,
    CalHubSection.skills: AppIcons.calisthenics,
    CalHubSection.levels: AppIcons.skillLevel,
    CalHubSection.ladders: AppIcons.trendUp,
    CalHubSection.routine: AppIcons.streak,
    CalHubSection.conditioning: AppIcons.walk,
    CalHubSection.adaptations: AppIcons.filter,
    CalHubSection.principles: AppIcons.read,
  };

  final CalHubTileItem tile;
  final ValueChanged<CalHubSection> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final what = tile.what;
    final when = tile.when;
    final actionLabel = tile.actionLabel;
    final accent = tile.isAlert ? colors.warning : colors.primary;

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
              iconColor: accent,
              showChevron: actionLabel == null,
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              tile.subtitle,
              style: AppTypography.bodySmallSemiBold.copyWith(
                color: tile.isAlert ? colors.warning : colors.textSecondary,
              ),
            ),
            if (what != null) ...[
              SizedBox(height: AppSpacing.lg),
              _ExplainLine(label: 'What it is', text: what),
            ],
            if (when != null) ...[
              SizedBox(height: AppSpacing.md),
              _ExplainLine(label: 'When', text: when),
            ],
            if (actionLabel != null) ...[
              SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Text(
                    actionLabel,
                    style: AppTypography.bodyMediumBold.copyWith(color: accent),
                  ),
                  SizedBox(width: AppSpacing.xs),
                  AppGlyph(
                    AppIcons.arrowRight,
                    size: AppIconSizes.sm,
                    color: accent,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExplainLine extends StatelessWidget {
  const _ExplainLine({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.bodySmallExtraBold.copyWith(
            color: colors.textTertiary,
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(
          text,
          style: AppTypography.bodySmallRegularTight.copyWith(
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
