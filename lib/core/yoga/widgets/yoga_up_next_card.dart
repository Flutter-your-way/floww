import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/images/app_photo_tile.dart';
import 'package:floww/core/yoga/models/yoga_class_view_data.dart';

class YogaUpNextCard extends StatelessWidget {
  const YogaUpNextCard({super.key, required this.item});

  final YogaNextUpItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      variant: AppCardVariant.sunken,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          AppPhotoTile(
            url: item.imageUrl,
            fallbackIcon: AppIcons.yoga,
            size: AppSizes.s56,
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UP NEXT',
                  style: AppTypography.labelSmallSemiBold.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyLargeSemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  item.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmallMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md),
          AppGlyph(
            AppIcons.arrowRight,
            size: AppIconSizes.xs,
            color: colors.textTertiary,
          ),
        ],
      ),
    );
  }
}
