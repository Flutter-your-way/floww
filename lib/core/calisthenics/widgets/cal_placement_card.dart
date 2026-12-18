import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';

class CalPlacementCard extends StatelessWidget {
  const CalPlacementCard({
    super.key,
    required this.label,
    required this.level,
    required this.program,
    this.footer,
  });

  final String label;
  final String level;
  final String program;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final footer = this.footer;

    final result = Row(
      children: [
        const WaveAvatarBadge(size: AppSizes.s48, contained: true),
        SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelMediumSemiBold.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                level,
                style: AppTypography.heading3Bold.copyWith(
                  color: colors.primaryAlt,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                program,
                style: AppTypography.bodyLargeMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return AppCard(
      variant: AppCardVariant.innerGlow,
      child: footer == null
          ? result
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                result,
                SizedBox(height: AppSpacing.xl),
                Container(height: AppSizes.s1, color: colors.borderSubtle),
                SizedBox(height: AppSpacing.xl),
                footer,
              ],
            ),
    );
  }
}
