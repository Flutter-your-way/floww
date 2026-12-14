import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/widgets/habit_stat_grid.dart';
import 'package:floww/config/constants/app_icons.dart';

class HabitRecoveryCard extends StatelessWidget {
  const HabitRecoveryCard({
    super.key,
    required this.title,
    required this.stats,
    required this.runsLabel,
    required this.runs,
    required this.message,
  });

  final String title;
  final List<HabitStatItem> stats;
  final String runsLabel;
  final List<HabitRunItem> runs;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: title,
            icon: AppIcons.sync,
            titleStyle: AppTypography.heading4SemiBold,
          ),
          SizedBox(height: AppSpacing.xl),
          HabitStatGrid(items: stats),
          if (runs.length > 1) ...[
            SizedBox(height: AppSpacing.xl2),
            Text(
              runsLabel,
              style: AppTypography.labelSmallSemiBold.copyWith(
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            _RunBars(runs: runs),
          ],
          if (message.isNotEmpty) ...[
            SizedBox(height: AppSpacing.lg),
            Text(
              message,
              style: AppTypography.bodySmallRegularTight.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RunBars extends StatelessWidget {
  const _RunBars({required this.runs});

  final List<HabitRunItem> runs;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.s64 + AppSpacing.xl2,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var index = 0; index < runs.length; index++) ...[
            if (index > 0) SizedBox(width: AppSpacing.md),
            Expanded(child: _RunBar(item: runs[index])),
          ],
        ],
      ),
    );
  }
}

class _RunBar extends StatelessWidget {
  const _RunBar({required this.item});

  final HabitRunItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = item.isCurrent ? colors.primary : colors.borderMedium;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '${item.days}',
          style: AppTypography.bodyXSmallMedium.copyWith(
            color: item.isCurrent ? colors.primary : colors.textSubtle,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        AnimatedContainer(
          duration: AppMotion.expand,
          curve: AppMotion.expandCurve,
          height: AppSizes.s4 + (AppSizes.s48 * item.ratio),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
        ),
      ],
    );
  }
}
