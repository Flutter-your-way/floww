import 'package:flutter/material.dart';

import 'package:floww/config/widgets/images/status_mark_badge.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/bright_action_button.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/app_collapsible_section.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/workout_exercise_row.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WorkoutExercisesCard extends StatelessWidget {
  const WorkoutExercisesCard({
    super.key,
    required this.sections,
    required this.countLabel,
    this.onToggleSection,
    this.onAddExercise,
  });

  final List<WorkoutSectionItem> sections;
  final String countLabel;
  final ValueChanged<String>? onToggleSection;
  final VoidCallback? onAddExercise;

  @override
  Widget build(BuildContext context) {
    final onToggleSection = this.onToggleSection;
    final onAddExercise = this.onAddExercise;
    final horizontalPadding = EdgeInsets.symmetric(horizontal: AppSpacing.xl);

    return AppCard(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: horizontalPadding,
            child: CardHeader(
              title: 'Exercises',
              trailing: Text(
                countLabel,
                style: AppTypography.bodySmallRegularTight.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
          SizedBox(height: AppSpacing.md),
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const _CardDivider(),
            _ExerciseSection(
              section: sections[i],
              onToggle: onToggleSection == null
                  ? null
                  : () => onToggleSection(sections[i].id),
            ),
          ],
          if (onAddExercise != null) ...[
            const _CardDivider(),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.xl,
              ),
              child: BrightActionButton(
                label: 'ADD EXERCISE',
                icon: AppIcons.plus,
                onPressed: onAddExercise,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: AppSizes.s1, color: context.colors.borderSubtle);
  }
}

class _ExerciseSection extends StatelessWidget {
  const _ExerciseSection({required this.section, this.onToggle});

  final WorkoutSectionItem section;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PressScale(
          onTap: onToggle,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.lg,
            ),
            child: Row(
              children: [
                _SectionCheckbox(status: section.status),
                SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          AppGlyph(
                            section.icon,
                            size: AppIconSizes.sm,
                            color: context.colors.primary,
                          ),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              section.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyLargeSemiBoldTight
                                  .copyWith(color: context.colors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        section.countLabel,
                        style: AppTypography.bodySmallRegularTight.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.lg),
                AnimatedRotation(
                  turns: section.isExpanded ? AppMotion.quarterTurn : 0,
                  duration: AppMotion.expandSoft,
                  curve: AppMotion.expandCurve,
                  child: AppGlyph(
                    AppIcons.chevronRight,
                    size: AppIconSizes.sm,
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        AppCollapsibleSection(
          visible: section.isExpanded,
          duration: AppMotion.expandSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < section.exercises.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: const _CardDivider(),
                  ),
                WorkoutExerciseRow(
                  exercise: section.exercises[i],
                  imageUrl: section.exercises[i].imageUrl,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionCheckbox extends StatelessWidget {
  const _SectionCheckbox({required this.status});

  static const double _size = AppSizes.s28;

  final WorkoutSectionStatus status;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _size,
      child: AnimatedSwitcher(
        duration: AppMotion.expand,
        switchInCurve: AppMotion.habitCheckPop,
        switchOutCurve: AppMotion.collapseCurve,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: switch (status) {
          WorkoutSectionStatus.completed => const StatusMarkBadge(
            key: ValueKey(WorkoutSectionStatus.completed),
            size: _size,
            iconSize: AppIconSizes.sm,
          ),
          WorkoutSectionStatus.active => const _ActiveSectionMark(
            key: ValueKey(WorkoutSectionStatus.active),
            size: _size,
          ),
          WorkoutSectionStatus.pending => const _PendingSectionMark(
            key: ValueKey(WorkoutSectionStatus.pending),
            size: _size,
          ),
        },
      ),
    );
  }
}

class _ActiveSectionMark extends StatelessWidget {
  const _ActiveSectionMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.primary.withValues(alpha: AppOpacity.frostedTile),
        border: Border.all(
          color: colors.primary.withValues(alpha: AppOpacity.barGlow),
          width: AppSizes.s1,
        ),
      ),
    );
  }
}

class _PendingSectionMark extends StatelessWidget {
  const _PendingSectionMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.textPrimary.withValues(alpha: AppOpacity.frostedTile),
        border: Border.all(color: colors.borderMedium, width: AppSizes.s1),
      ),
    );
  }
}
