import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/widgets/premium_crown_medallion.dart';
import 'package:floww/core/premium/widgets/premium_feature_list.dart';

class PremiumPlanOverviewCard extends StatelessWidget {
  const PremiumPlanOverviewCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.features,
  });

  final String eyebrow;
  final String title;
  final List<PremiumFeature> features;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.accentOutline,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OverviewHeader(eyebrow: eyebrow, title: title),
          SizedBox(height: AppSpacing.xs),
          PremiumFeatureList(features: features, dense: true),
        ],
      ),
    );
  }
}

class _OverviewHeader extends StatelessWidget {
  const _OverviewHeader({required this.eyebrow, required this.title});

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      decoration: AppShapes.decoration(
        color: colors.tintStrong,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderAccent, width: AppSizes.s1),
        shadows: [
          BoxShadow(
            color: colors.primary.withValues(alpha: AppOpacity.softGlow),
            blurRadius: AppSizes.s24,
            spreadRadius: -AppSizes.s4,
          ),
        ],
      ),
      child: Row(
        children: [
          const PremiumCrownMedallion(
            size: AppSizes.s52,
            iconSize: AppIconSizes.lg,
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: AppTypography.captionSemiBold.copyWith(
                    color: colors.primary,
                    letterSpacing: AppSizes.s2,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.heading3SmallBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
