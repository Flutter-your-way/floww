import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/progress/models/progress_view_data.dart';

class HabitConsistencyCard extends StatelessWidget {
  const HabitConsistencyCard({
    super.key,
    required this.title,
    required this.items,
    required this.strongestLabel,
    required this.weakestLabel,
    required this.periodLabel,
    required this.dayLabels,
    required this.countLabelOf,
    required this.todayIndex,
    required this.weekProgress,
    required this.weekPercentLabel,
    required this.weekCaption,
    this.strongestHabit,
    this.weakestHabit,
  });

  static const double _segmentGap = AppSizes.s2;

  final String title;
  final List<HabitConsistencyItem> items;
  final String strongestLabel;
  final String weakestLabel;
  final String periodLabel;
  final List<String> dayLabels;
  final String Function(int done, int total) countLabelOf;
  final int todayIndex;
  final double weekProgress;
  final String weekPercentLabel;
  final String weekCaption;
  final String? strongestHabit;
  final String? weakestHabit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strongestHabit = this.strongestHabit;
    final weakestHabit = this.weakestHabit;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: title,
            titleStyle: AppTypography.heading4SemiBold,
            trailing: Text(
              periodLabel,
              style: AppTypography.bodySmallMedium.copyWith(
                color: colors.textSubtle,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          _HabitWeekSummary(
            progress: weekProgress,
            percentLabel: weekPercentLabel,
            caption: weekCaption,
          ),
          if (strongestHabit != null || weakestHabit != null) ...[
            SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                if (strongestHabit != null)
                  Expanded(
                    child: _HabitInsightTile(
                      icon: AppIcons.streak,
                      label: strongestLabel,
                      value: strongestHabit,
                      accent: colors.primary,
                    ),
                  ),
                if (strongestHabit != null && weakestHabit != null)
                  SizedBox(width: AppSpacing.md),
                if (weakestHabit != null)
                  Expanded(
                    child: _HabitInsightTile(
                      icon: AppIcons.target,
                      label: weakestLabel,
                      value: weakestHabit,
                      accent: colors.accentOrange,
                    ),
                  ),
              ],
            ),
          ],
          for (var i = 0; i < items.length; i++) ...[
            SizedBox(height: i == 0 ? AppSpacing.xl : AppSpacing.lg),
            _HabitConsistencyRow(item: items[i], todayIndex: todayIndex),
          ],
          if (items.isNotEmpty) ...[
            SizedBox(height: AppSpacing.md),
            _HabitDayAxis(labels: dayLabels, todayIndex: todayIndex),
          ],
        ],
      ),
    );
  }
}

class _HabitWeekSummary extends StatelessWidget {
  const _HabitWeekSummary({
    required this.progress,
    required this.percentLabel,
    required this.caption,
  });

  final double progress;
  final String percentLabel;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          percentLabel,
          style: AppTypography.heading4SemiBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        SizedBox(width: AppSpacing.xl),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  caption,
                  style: AppTypography.captionMediumMicro.copyWith(
                    color: colors.textSubtle,
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                AppProgressBar(
                  progress: progress,
                  glowColor: colors.primary,
                  animated: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HabitInsightTile extends StatelessWidget {
  const _HabitInsightTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        color: colors.textPrimary.withValues(alpha: AppOpacity.frostedTile),
        border: Border.all(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.s28,
            height: AppSizes.s28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              color: accent.withValues(alpha: AppOpacity.accentCardFill),
              border: Border.all(
                color: accent.withValues(
                  alpha: AppOpacity.accentCardBorderQuiet,
                ),
                width: AppSizes.s1,
              ),
            ),
            child: AppGlyph(icon, size: AppIconSizes.xs),
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.captionMediumMicro.copyWith(
                    color: colors.textSubtle,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.captionSemiBold.copyWith(color: accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitConsistencyRow extends StatelessWidget {
  const _HabitConsistencyRow({required this.item, required this.todayIndex});

  final HabitConsistencyItem item;
  final int todayIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final days = item.days;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmallSemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            _HabitFireTag(count: item.completedDays),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        _HabitWeekTrack(days: days, todayIndex: todayIndex),
      ],
    );
  }
}

class _HabitFireTag extends StatelessWidget {
  const _HabitFireTag({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isLit = count > 0;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.full),
        color: isLit
            ? colors.primary.withValues(alpha: AppOpacity.accentCardFill)
            : colors.textPrimary.withValues(alpha: AppOpacity.frostedTile),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppGlyph(
            AppIcons.streak,
            size: AppIconSizes.xs,
            color: isLit
                ? null
                : colors.textPrimary.withValues(alpha: AppOpacity.disabled),
            monochrome: !isLit,
          ),
          SizedBox(width: AppSpacing.xs),
          Text(
            '$count',
            style: AppTypography.captionSemiBoldMicro.copyWith(
              color: isLit ? colors.primary : colors.textSubtle,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitDayAxis extends StatelessWidget {
  const _HabitDayAxis({required this.labels, required this.todayIndex});

  final List<String> labels;
  final int todayIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: HabitConsistencyCard._segmentGap),
          Expanded(
            child: Text(
              labels[i],
              textAlign: TextAlign.center,
              style:
                  (i == todayIndex
                          ? AppTypography.captionSemiBoldMicro
                          : AppTypography.captionMediumMicro)
                      .copyWith(
                        color: i == todayIndex
                            ? colors.primary
                            : colors.textSubtle,
                      ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HabitWeekTrack extends StatelessWidget {
  const _HabitWeekTrack({required this.days, required this.todayIndex});

  final List<HabitDayMark> days;
  final int todayIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        height: AppSizes.s10,
        color: colors.textPrimary.withValues(alpha: AppOpacity.tintFill),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < days.length; i++) ...[
              if (i > 0)
                Container(
                  width: HabitConsistencyCard._segmentGap,
                  color: colors.backgroundPrimary,
                ),
              Expanded(
                child: _HabitDayFill(mark: days[i], isToday: i == todayIndex),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HabitDayFill extends StatelessWidget {
  const _HabitDayFill({required this.mark, required this.isToday});

  final HabitDayMark mark;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ColoredBox(
      color: switch (mark) {
        HabitDayMark.done => colors.primary,
        _ when isToday => colors.primary.withValues(
          alpha: AppOpacity.accentCardBorderQuiet,
        ),
        HabitDayMark.rest => colors.textPrimary.withValues(
          alpha: AppOpacity.frostedTile,
        ),
        _ => Colors.transparent,
      },
    );
  }
}
