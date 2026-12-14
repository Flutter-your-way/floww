import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class HealthMetricAboutCard extends StatelessWidget {
  const HealthMetricAboutCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.recommendedLabel,
    this.recommendedValue,
  });

  final IconData icon;
  final String title;
  final String message;
  final String recommendedLabel;
  final String? recommendedValue;

  @override
  Widget build(BuildContext context) {
    final recommendedValue = this.recommendedValue;

    return AppCard(
      variant: AppCardVariant.subtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: title,
            icon: icon,
            titleStyle: context.textTheme.titleLarge,
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            message,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          if (recommendedValue != null) ...[
            SizedBox(height: AppSpacing.xl),
            HealthMetricRecommendedTile(
              label: recommendedLabel,
              value: recommendedValue,
            ),
          ],
        ],
      ),
    );
  }
}

class HealthMetricRecommendedTile extends StatelessWidget {
  const HealthMetricRecommendedTile({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      decoration: AppShapes.decoration(
        color: colors.backgroundSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: Row(
        children: [
          AppGlyph(AppIcons.target, size: AppIconSizes.sm),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodySmallMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Text(
            value,
            style: AppTypography.bodyMediumSemiBold.copyWith(
              color: colors.primaryAlt,
            ),
          ),
        ],
      ),
    );
  }
}
