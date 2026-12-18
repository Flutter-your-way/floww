import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/bright_action_button.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/workout_meta_pill.dart';
import 'package:floww/core/workout/widgets/workout_split_card.dart';

class TodayWorkoutHeroCard extends StatelessWidget {
  const TodayWorkoutHeroCard({super.key, required this.workout, this.onTap});

  final WorkoutSuggestionItem workout;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final actionLabel = workout.actionLabel;
    final contextLabel = workout.contextLabel;

    return WorkoutSplitCard(
      imageUrl: workout.imageUrl,
      onTap: onTap,
      eyebrow: WorkoutSplitCardEyebrow(label: workout.eyebrow),
      title: workout.title,
      details: _HeroDetails(workout: workout),
      footer: contextLabel == null
          ? null
          : _HeroContextLine(label: contextLabel),
      action: actionLabel == null
          ? null
          : BrightActionButton(
              label: actionLabel,
              icon: AppIcons.eye,
              onPressed: onTap,
            ),
    );
  }
}

class _HeroDetails extends StatelessWidget {
  const _HeroDetails({required this.workout});

  final WorkoutSuggestionItem workout;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final chip in workout.metaChips)
          WorkoutMetaPill(icon: chip.icon, label: chip.label),
      ],
    );
  }
}

class _HeroContextLine extends StatelessWidget {
  const _HeroContextLine({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        AppGlyph(AppIcons.goal, size: AppIconSizes.sm, color: colors.textMuted),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmallMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
