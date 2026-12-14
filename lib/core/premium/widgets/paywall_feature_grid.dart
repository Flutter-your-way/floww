import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/cards/app_icon_tile.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/widgets/premium_feature_tone_color.dart';

class PaywallFeatureGrid extends StatelessWidget {
  const PaywallFeatureGrid({
    super.key,
    required this.title,
    required this.features,
  });

  final String title;
  final List<PremiumFeature> features;

  static const int _columns = 2;

  @override
  Widget build(BuildContext context) {
    final rows = <List<PremiumFeature>>[
      for (var i = 0; i < features.length; i += _columns)
        features.sublist(i, (i + _columns).clamp(0, features.length)),
    ];

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTypography.bodyMediumSemiBold.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          for (final row in rows) ...[
            SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                for (var i = 0; i < _columns; i++) ...[
                  if (i > 0) SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: i < row.length
                        ? _FeatureCell(feature: row[i])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FeatureCell extends StatelessWidget {
  const _FeatureCell({required this.feature});

  final PremiumFeature feature;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconTile(
          icon: feature.icon,
          size: AppSizes.s32,
          iconSize: AppIconSizes.xs,
          radius: AppRadius.sm,
          iconColor: feature.tone.resolve(context),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            feature.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmallSemiBold.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
