import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/cards/app_icon_tile.dart';
import 'package:floww/core/yoga/models/yoga_class_view_data.dart';

class YogaGuidanceCard extends StatelessWidget {
  const YogaGuidanceCard({super.key, required this.items});

  final List<YogaGuidanceItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      variant: AppCardVariant.sunken,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0)
              Container(height: AppSizes.s1, color: colors.borderSubtle),
            _GuidanceRow(item: items[index]),
          ],
        ],
      ),
    );
  }
}

class _GuidanceRow extends StatelessWidget {
  const _GuidanceRow({required this.item});

  final YogaGuidanceItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconTile(
            icon: item.icon,
            size: AppSizes.s40,
            iconSize: AppIconSizes.sm,
            backgroundColor: colors.bgTinted,
            borderColor: colors.borderAccent,
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label.toUpperCase(),
                  style: AppTypography.labelSmallSemiBold.copyWith(
                    color: colors.primary,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  item.text,
                  style: AppTypography.bodyMediumMedium.copyWith(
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
