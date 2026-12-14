import 'package:floww/config/widgets/animations/app_card_pop.dart';
import 'package:flutter/material.dart';
import 'package:floww/config/widgets/animations/animated_count_text.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/progress/models/progress_view_data.dart';
import 'package:floww/core/progress/widgets/progress_tone_color.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class ProgressOverviewRow extends StatelessWidget {
  const ProgressOverviewRow({super.key, required this.stats});

  final List<ProgressOverviewStat> stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final stat in stats) ...[
          Expanded(child: ProgressOverviewCard(stat: stat)),
          if (stat != stats.last) SizedBox(width: AppSpacing.md),
        ],
      ],
    );
  }
}

class ProgressOverviewCard extends StatelessWidget {
  const ProgressOverviewCard({super.key, required this.stat});

  static const double _height = AppSizes.s80;
  static const double _iconSize = AppIconSizes.sm;

  final ProgressOverviewStat stat;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCardPop(
      child: Container(
        height: _height,
        clipBehavior: Clip.antiAlias,
        decoration: AppShapes.decoration(
          gradient: context.gradients.darkGlow.withOpacity(
            AppOpacity.frostedCard,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: AppShapes.decoration(
                gradient: context.gradients.cardSheen.withOpacity(
                  AppOpacity.frostedCard,
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppGlyph(
                        stat.icon,
                        size: _iconSize,
                        color: stat.tone.resolve(context),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          stat.label,
                          style: AppTypography.captionSemiBoldMicro.copyWith(
                            color: colors.textSubtle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xs),
                  AnimatedCountLabel(
                    label: stat.value,
                    style: AppTypography.bodyXLargeBold.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
