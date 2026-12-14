import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/core/health/models/health_metric_icon.dart';
import 'package:floww/core/health/models/health_metric_reading.dart';
import 'package:floww/core/home/models/daily_metrics_view_data.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class DailyMetricTileCard extends StatelessWidget {
  const DailyMetricTileCard({super.key, required this.tile, this.onTap});

  final DailyMetricTile tile;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: AppShapes.decoration(
          color: colors.backgroundSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                AppGlyph(
                  tile.kind.icon,
                  size: AppIconSizes.sm,
                  color: colors.primary,
                ),
                SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    tile.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                if (tile.updatedLabel case final updated?) ...[
                  SizedBox(width: AppSpacing.xs),
                  Text(
                    updated,
                    style: AppTypography.bodyXSmallMedium.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: AppSpacing.xxs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  tile.value,
                  style: AppTypography.bodyLargeSemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                if (tile.unit.isNotEmpty) ...[
                  SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      tile.unit,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (tile.detail != null || tile.showsTrend) ...[
              SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tile.detail ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyXSmallMedium.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                  if (tile.showsTrend) ...[
                    SizedBox(width: AppSpacing.xs),
                    _TrendBadge(tile: tile),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  const _TrendBadge({required this.tile});

  final DailyMetricTile tile;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (tile.tone) {
      DailyMetricTone.positive => colors.success,
      DailyMetricTone.negative => colors.destructive,
      DailyMetricTone.neutral => colors.textSecondary,
    };
    final change = tile.changeLabel;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: AppShapes.decoration(
        color: color.withValues(alpha: AppOpacity.accentCardFill),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppGlyph(
            tile.trend == HealthTrend.up
                ? AppIcons.arrowUp
                : AppIcons.arrowDown,
            size: AppIconSizes.xs,
            color: color,
            monochrome: true,
          ),
          if (change != null) ...[
            SizedBox(width: AppSpacing.xxs),
            Text(
              change,
              style: AppTypography.bodyXSmallSemiBold.copyWith(color: color),
            ),
          ],
        ],
      ),
    );
  }
}

class DailyMetricGrid extends StatelessWidget {
  const DailyMetricGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < children.length; index += 2) ...[
          if (index > 0) SizedBox(height: AppSpacing.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[index]),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: index + 1 < children.length
                      ? children[index + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
