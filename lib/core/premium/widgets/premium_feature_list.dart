import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_icon_tile.dart';
import 'package:floww/config/widgets/layout/fill_width_fit.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/widgets/premium_feature_tone_color.dart';

class PremiumFeatureList extends StatelessWidget {
  const PremiumFeatureList({
    super.key,
    required this.features,
    this.dense = false,
    this.fill = false,
  });

  final List<PremiumFeature> features;
  final bool dense;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final feature in features) ...[
          Divider(
            height: dense ? AppSpacing.lg : AppSpacing.xl2,
            thickness: AppSizes.s1,
            color: context.colors.borderSubtle,
          ),
          if (fill)
            Expanded(
              child: FillWidthFit(
                child: _PremiumFeatureRow(feature: feature, dense: dense),
              ),
            )
          else
            _PremiumFeatureRow(feature: feature, dense: dense),
        ],
      ],
    );
  }
}

class _PremiumFeatureRow extends StatelessWidget {
  const _PremiumFeatureRow({required this.feature, required this.dense});

  final PremiumFeature feature;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        AppIconTile(
          icon: feature.icon,
          size: dense ? AppSizes.s36 : AppSizes.s44,
          iconSize: dense ? AppIconSizes.sm : AppIconSizes.md,
          radius: dense ? AppRadius.sm : AppRadius.md,
          iconColor: feature.tone.resolve(context),
        ),
        SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                feature.title,
                overflow: TextOverflow.ellipsis,
                style:
                    (dense
                            ? AppTypography.bodyMediumSemiBold
                            : AppTypography.bodyLargeSemiBoldTall)
                        .copyWith(color: colors.textPrimary),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                feature.description,
                maxLines: dense ? 1 : null,
                overflow: dense ? TextOverflow.ellipsis : null,
                style: AppTypography.bodySmallRegularTight.copyWith(
                  color: colors.textSubtle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
