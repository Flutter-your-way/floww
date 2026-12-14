import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/workout/models/exercise_view_data.dart';
import 'package:floww/core/workout/widgets/exercise_library_row.dart';
import 'package:floww/core/workout/widgets/workout_chip.dart';

class ExerciseGroupBlock extends StatelessWidget {
  const ExerciseGroupBlock({
    super.key,
    required this.group,
    this.onOpenExercise,
    this.onToggleSaved,
    this.fallbackIcon = AppIcons.workouts,
  });

  final ExerciseGroupItem group;
  final IconData fallbackIcon;
  final ValueChanged<String>? onOpenExercise;
  final ValueChanged<String>? onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onOpenExercise = this.onOpenExercise;
    final onToggleSaved = this.onToggleSaved;
    final subtitle = group.subtitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                group.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.heading4SemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            WorkoutChip(label: group.countLabel, tone: WorkoutChipTone.accent),
          ],
        ),
        if (subtitle != null) ...[
          SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
        SizedBox(height: AppSpacing.lg),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < group.exercises.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Container(
                      height: AppSizes.s1,
                      color: colors.borderSubtle,
                    ),
                  ),
                ExerciseLibraryRow(
                  exercise: group.exercises[i],
                  fallbackIcon: fallbackIcon,
                  onOpen: onOpenExercise == null
                      ? null
                      : () => onOpenExercise(group.exercises[i].id),
                  onToggleSaved: onToggleSaved == null
                      ? null
                      : () => onToggleSaved(group.exercises[i].id),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
