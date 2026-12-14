import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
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
    required this.daysLabelOf,
    this.strongestHabit,
    this.weakestHabit,
  });

  final String title;
  final List<HabitConsistencyItem> items;
  final String strongestLabel;
  final String weakestLabel;
  final String periodLabel;
  final List<String> dayLabels;
  final String Function(int done, int total) daysLabelOf;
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
          if (strongestHabit != null && weakestHabit != null) ...[
            SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                HabitToneChip(
                  label: strongestLabel,
                  value: strongestHabit,
                  tint: colors.primary,
                  valueColor: colors.primaryAlt,
                  borderColor: colors.borderGlow,
                ),
                HabitToneChip(
                  label: weakestLabel,
                  value: weakestHabit,
                  tint: colors.accentOrange,
                  valueColor: colors.accentOrangeDeep,
                  borderColor: colors.amberBorder,
                ),
              ],
            ),
          ],
          SizedBox(height: AppSpacing.xl),
          _HabitDayHeader(labels: dayLabels),
          SizedBox(height: AppSpacing.md),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(height: AppSpacing.xl),
            _HabitConsistencyRow(
              item: items[i],
              daysLabel: daysLabelOf(
                items[i].completedDays,
                items[i].targetDays,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class HabitToneChip extends StatelessWidget {
  const HabitToneChip({
    super.key,
    required this.label,
    required this.value,
    required this.tint,
    required this.valueColor,
    required this.borderColor,
  });

  final String label;
  final String value;
  final Color tint;
  final Color valueColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: AppShapes.decoration(
        color: tint.withValues(alpha: AppOpacity.tintFill),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(color: borderColor, width: AppSizes.s1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.captionMediumMicro.copyWith(
              color: context.colors.textSubtle,
            ),
          ),
          SizedBox(width: AppSpacing.xs),
          Text(
            value,
            style: AppTypography.captionSemiBoldMicro.copyWith(
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitDayHeader extends StatelessWidget {
  const _HabitDayHeader({required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              labels[i],
              textAlign: TextAlign.center,
              style: AppTypography.captionMediumMicro.copyWith(
                color: context.colors.textSubtle,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HabitConsistencyRow extends StatelessWidget {
  const _HabitConsistencyRow({required this.item, required this.daysLabel});

  final HabitConsistencyItem item;
  final String daysLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final perfect = item.completedDays >= item.targetDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.label,
                style: AppTypography.labelMediumSemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Text(
              daysLabel,
              style: AppTypography.bodySmallMediumTight.copyWith(
                color: item.completedDays > 0
                    ? colors.primary
                    : colors.textSubtle,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        Row(
          children: [
            for (var i = 0; i < item.days.length; i++) ...[
              if (i > 0) SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _HabitDaySegment(mark: item.days[i], glow: perfect),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _HabitDaySegment extends StatelessWidget {
  const _HabitDaySegment({required this.mark, required this.glow});

  static const double _height = AppSizes.s8;

  final HabitDayMark mark;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.full);

    return Container(
      height: _height,
      decoration: switch (mark) {
        HabitDayMark.done => BoxDecoration(
          color: colors.primary,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(
                alpha: glow ? AppOpacity.barGlow : AppOpacity.softGlow,
              ),
              blurRadius: AppSizes.s8,
            ),
          ],
        ),
        HabitDayMark.missed => BoxDecoration(
          color: colors.borderMedium,
          borderRadius: radius,
        ),
        HabitDayMark.rest => BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: colors.borderMedium, width: AppSizes.s1),
        ),
        HabitDayMark.upcoming => BoxDecoration(
          color: colors.borderSubtle,
          borderRadius: radius,
        ),
      },
    );
  }
}
