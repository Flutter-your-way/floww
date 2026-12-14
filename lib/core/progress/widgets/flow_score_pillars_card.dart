import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class FlowScorePillarsCard extends StatelessWidget {
  const FlowScorePillarsCard({
    super.key,
    required this.title,
    required this.caption,
    required this.pillars,
    this.insight,
  });

  final String title;
  final String caption;
  final List<FlowScorePillar> pillars;
  final String? insight;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final insight = this.insight;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: title,
            titleStyle: AppTypography.heading4SemiBold,
            trailing: Text(
              caption,
              style: AppTypography.captionMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          for (final pillar in pillars) ...[
            SizedBox(height: AppSpacing.xl),
            _FlowPillarRow(pillar: pillar),
          ],
          if (insight != null) ...[
            SizedBox(height: AppSpacing.xl),
            Text(
              insight,
              style: AppTypography.bodySmallMedium.copyWith(
                color: colors.primaryAlt,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FlowPillarRow extends StatelessWidget {
  const _FlowPillarRow({required this.pillar});

  final FlowScorePillar pillar;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppGlyph(
              pillar.icon,
              size: AppIconSizes.sm,
              color: colors.primaryAlt,
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                pillar.label,
                style: AppTypography.bodySmallSemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            Text(
              '${pillar.percent}%',
              style: AppTypography.bodySmallBoldTight.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        AppProgressBar(progress: pillar.fraction, animated: true),
      ],
    );
  }
}
