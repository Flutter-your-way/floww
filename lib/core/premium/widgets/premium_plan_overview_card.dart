import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/cards/app_icon_tile.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/widgets/premium_feature_list.dart';
import 'package:floww/config/constants/app_icons.dart';

class PremiumPlanOverviewCard extends StatelessWidget {
  const PremiumPlanOverviewCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.features,
    this.fill = false,
  });

  static const IconData crownIcon = AppIcons.premium;

  final String title;
  final String subtitle;
  final List<PremiumFeature> features;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      variant: AppCardVariant.accentOutline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIconTile(
                icon: crownIcon,
                size: AppSizes.s52,
                iconSize: AppIconSizes.md,
                radius: AppRadius.md,
                backgroundColor: colors.bgTinted,
                borderColor: colors.borderGlow,
                iconColor: colors.primary,
              ),
              SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.heading4SemiBold,
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmallRegularTight.copyWith(
                        color: colors.textSubtle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (fill)
            Expanded(
              child: PremiumFeatureList(
                features: features,
                dense: true,
                fill: true,
              ),
            )
          else
            PremiumFeatureList(features: features, dense: true),
        ],
      ),
    );
  }
}
