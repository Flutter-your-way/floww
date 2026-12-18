import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/cards/app_bullet_card.dart';
import 'package:floww/config/widgets/cards/app_icon_tile.dart';
import 'package:floww/config/widgets/sheets/app_info_sheet.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/config/widgets/stats/app_stat_column.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/core/home/services/recovery_explainer.dart';
import 'package:floww/core/home/widgets/recovery_metric_row.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class RecoverySheet extends StatelessWidget {
  const RecoverySheet({super.key, required this.detail});

  final RecoveryDetail detail;

  static Future<void> show(
    BuildContext context, {
    required RecoveryDetail detail,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => RecoverySheet(detail: detail),
    );
  }

  void _openInfo(BuildContext context, RecoveryInfo info) {
    HapticManager.light();
    AppInfoSheet.show(
      context,
      title: info.title,
      message: info.message,
      icon: AppIcons.recovery,
    );
  }

  VoidCallback? _infoTapOf(BuildContext context, RecoveryMetric metric) {
    final info = RecoveryExplainer.infoFor(metric.accent);
    if (info == null) return null;
    return () => _openInfo(context, info);
  }

  @override
  Widget build(BuildContext context) {
    final metrics = detail.displayMetrics;

    return AppFloatingSheet(
      child: AppSheetPanel(
        title: 'Recovery',
        closeButtonSize: AppSizes.s32,
        closeIconSize: AppIconSizes.sm,
        onClose: () => NavigationService.instance.pop(),
        leading: AppIconTile(
          icon: AppIcons.heartRate,
          size: AppSizes.s44,
          iconSize: AppIconSizes.lg,
          radius: AppRadius.md,
          backgroundColor: context.colors.tint,
          borderColor: context.colors.borderGlow,
          iconColor: context.colors.primary,
        ),
        titleContent: _RecoveryTitle(
          percent: detail.percent,
          levelLabel: detail.levelLabel,
          hasData: detail.hasData,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              RecoveryExplainer.summary,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.xl),
            for (var i = 0; i < metrics.length; i++) ...[
              if (i > 0) SizedBox(height: AppSpacing.xl),
              RecoveryMetricRow(
                metric: metrics[i],
                onInfoTap: _infoTapOf(context, metrics[i]),
              ),
            ],
            if (!detail.hasData) ...[
              SizedBox(height: AppSpacing.xl),
              Text(
                RecoveryExplainer.emptyMessage,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
            SizedBox(height: AppSpacing.xl2),
            AppBulletCard(
              title: RecoveryExplainer.howItWorksTitle,
              icon: AppIcons.macros,
              items: RecoveryExplainer.points,
              footnote: RecoveryExplainer.levelsNote,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecoveryTitle extends StatelessWidget {
  const _RecoveryTitle({
    required this.percent,
    required this.levelLabel,
    required this.hasData,
  });

  final int percent;
  final String levelLabel;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppStatLabel(label: 'RECOVERY'),
        SizedBox(height: AppSpacing.xxs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              hasData ? '$percent' : '–',
              style: context.textTheme.headlineSmall,
            ),
            if (hasData)
              Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.xxs),
                child: Text(
                  '%',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Container(
                width: AppSizes.s1,
                height: AppSizes.s16,
                color: colors.borderSubtle,
              ),
            ),
            AppStatValue(
              value: hasData ? levelLabel : 'No data',
              dotColor: hasData ? colors.success : colors.textSecondary,
              valueColor: hasData ? colors.success : colors.textSecondary,
            ),
          ],
        ),
      ],
    );
  }
}
