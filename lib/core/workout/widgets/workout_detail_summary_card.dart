import 'package:flutter/material.dart';

import 'package:floww/config/widgets/images/app_photo_tile.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/workout_chip.dart';
import 'package:floww/core/workout/widgets/workout_stat_tile.dart';
import 'package:floww/config/constants/app_icons.dart';

class WorkoutDetailSummaryCard extends StatelessWidget {
  const WorkoutDetailSummaryCard({super.key, required this.detail});

  static const double _statRowHeight = AppSizes.s52;

  final WorkoutDetailItem detail;

  @override
  Widget build(BuildContext context) {
    final stats = detail.stats;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _IdentityRow(detail: detail),
          SizedBox(height: AppSpacing.xl2),
          _StatRow(
            left: stats.isNotEmpty ? stats[0] : null,
            right: stats.length > 1 ? stats[1] : null,
          ),
          if (stats.length > 2) ...[
            const _StatDivider(),
            _StatRow(
              left: stats[2],
              right: stats.length > 3 ? stats[3] : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _IdentityRow extends StatelessWidget {
  const _IdentityRow({required this.detail});

  final WorkoutDetailItem detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        AppPhotoTile(
          url: detail.imageUrl,
          fallbackIcon: AppIcons.workouts,
          size: AppSizes.s56,
        ),
        SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                detail.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.heading4SemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                detail.dateLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmallRegularTight.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.lg),
        WorkoutChip(
          label: detail.statusLabel,
          icon: detail.isCompleted ? AppIcons.check : null,
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({this.left, this.right});

  final WorkoutStatItem? left;
  final WorkoutStatItem? right;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: WorkoutDetailSummaryCard._statRowHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _StatCell(stat: left)),
          SizedBox(width: AppSpacing.xl),
          Container(width: AppSizes.s1, color: context.colors.borderMedium),
          SizedBox(width: AppSpacing.xl),
          Expanded(child: _StatCell(stat: right)),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({this.stat});

  final WorkoutStatItem? stat;

  @override
  Widget build(BuildContext context) {
    final stat = this.stat;
    if (stat == null) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.centerLeft,
      child: WorkoutStatTile(stat: stat),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: AppSizes.s1, color: context.colors.borderMedium);
  }
}
