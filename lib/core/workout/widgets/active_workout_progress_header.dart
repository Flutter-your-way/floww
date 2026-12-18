import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';

class ActiveWorkoutProgressHeader extends StatelessWidget {
  const ActiveWorkoutProgressHeader({
    super.key,
    required this.progress,
    required this.exerciseLabel,
    required this.setLabel,
    this.segments,
  });

  final double progress;
  final String exerciseLabel;
  final String setLabel;
  final List<double>? segments;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (segments case final segments?)
          Row(
            children: [
              for (var index = 0; index < segments.length; index++) ...[
                if (index > 0) SizedBox(width: AppSpacing.xs),
                Expanded(child: _ProgressTrack(progress: segments[index])),
              ],
            ],
          )
        else
          _ProgressTrack(progress: progress),
        SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                exerciseLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmallMediumTight.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Text(
              setLabel,
              style: AppTypography.bodySmallMediumTight.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProgressTrack extends StatelessWidget {
  const _ProgressTrack({required this.progress});

  static const double _trackHeight = AppSizes.s6;

  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Stack(
        children: [
          Container(height: _trackHeight, color: colors.backgroundElevated),
          LayoutBuilder(
            builder: (context, constraints) => AnimatedContainer(
              duration: AppMotion.expand,
              curve: AppMotion.expandCurve,
              height: _trackHeight,
              width: constraints.maxWidth * progress,
              decoration: AppShapes.decoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
