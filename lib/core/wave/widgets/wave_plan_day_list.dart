import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/images/app_photo_tile.dart';
import 'package:floww/core/wave/models/wave_plan_day_artwork.dart';
import 'package:floww/core/wave/models/wave_plan_preview.dart';
import 'package:floww/core/wave/widgets/wave_plan_week_strip.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';

class WavePlanDayList extends StatefulWidget {
  const WavePlanDayList({
    super.key,
    required this.days,
    required this.discipline,
  });

  final List<WavePlanPreviewDay> days;
  final WorkoutDiscipline discipline;

  @override
  State<WavePlanDayList> createState() => _WavePlanDayListState();
}

class _WavePlanDayListState extends State<WavePlanDayList> {
  final Set<int> _open = {};

  void _toggle(int index) {
    HapticManager.light();
    setState(() {
      if (!_open.remove(index)) _open.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        WavePlanWeekStrip(
          days: widget.days,
          openIndexes: _open,
          onSelect: _toggle,
        ),
        SizedBox(height: AppSpacing.sm),
        for (final (index, day) in widget.days.indexed)
          if (!day.isRest) ...[
            SizedBox(height: AppSpacing.md),
            _WorkoutCard(
              day: day,
              photo: WavePlanDayArtwork.of(day.name, widget.discipline),
              icon: widget.discipline.icon,
              isOpen: _open.contains(index),
              onToggle: () => _toggle(index),
            ),
          ],
      ],
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({
    required this.day,
    required this.photo,
    required this.icon,
    required this.isOpen,
    required this.onToggle,
  });

  static const double _openTurns = 0.5;

  final WavePlanPreviewDay day;
  final String photo;
  final IconData icon;
  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      expanded: isOpen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
        child: AnimatedContainer(
          duration: AppMotion.expand,
          curve: AppMotion.expandCurve,
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: AppShapes.decoration(
            color: colors.backgroundElevated,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(
              color: isOpen ? colors.borderGlow : colors.borderSubtle,
              width: AppSizes.s1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  AppPhotoTile(
                    url: photo,
                    fallbackIcon: icon,
                    size: AppSizes.s60,
                    borderColor: colors.borderSubtle,
                  ),
                  SizedBox(width: AppSpacing.lg),
                  Expanded(child: _WorkoutTitle(day: day)),
                  SizedBox(width: AppSpacing.md),
                  AnimatedRotation(
                    turns: isOpen ? _openTurns : 0,
                    duration: AppMotion.expand,
                    curve: AppMotion.expandCurve,
                    child: AppGlyph(
                      AppIcons.chevronDown,
                      size: AppIconSizes.sm,
                      color: colors.textDim,
                    ),
                  ),
                  SizedBox(width: AppSpacing.xs),
                ],
              ),
              AnimatedSize(
                duration: AppMotion.expand,
                curve: AppMotion.expandCurve,
                alignment: Alignment.topCenter,
                child: isOpen
                    ? _ExerciseRows(exercises: day.exerciseRows)
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutTitle extends StatelessWidget {
  const _WorkoutTitle({required this.day});

  final WavePlanPreviewDay day;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final captionStyle = context.textTheme.labelSmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          day.fullDateLabel,
          style: captionStyle?.copyWith(
            color: day.isKept ? colors.textSecondary : colors.primary,
          ),
        ),
        Text(
          day.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyLargeSemiBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(
          day.detail,
          style: captionStyle?.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

class _ExerciseRows extends StatelessWidget {
  const _ExerciseRows({required this.exercises});

  final List<WavePlanExercise> exercises;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xs,
        right: AppSpacing.xs,
        top: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final exercise in exercises) ...[
            Divider(
              height: AppSizes.s1,
              thickness: AppSizes.s1,
              color: colors.borderSubtle,
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      exercise.name,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.lg),
                  Text(
                    exercise.dose,
                    style: AppTypography.bodySmallSemiBold.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
