import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/app_collapsible_section.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/images/remote_image.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';

class ProgramScheduleRow extends StatefulWidget {
  const ProgramScheduleRow({
    super.key,
    required this.item,
    this.onAddToday,
    this.onOpenExercise,
  });

  final ProgramScheduleItem item;
  final VoidCallback? onAddToday;
  final ValueChanged<String>? onOpenExercise;

  @override
  State<ProgramScheduleRow> createState() => _ProgramScheduleRowState();
}

class _ProgramScheduleRowState extends State<ProgramScheduleRow> {
  final GlobalKey _contentKey = GlobalKey();
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _precacheThumbnails());
  }

  void _precacheThumbnails() {
    if (!mounted) return;
    RemoteImage.precache(context, [
      for (final exercise in widget.item.exercises)
        ?exercise.imageUrl,
    ], isThumbnail: true);
  }

  void _toggle() {
    HapticManager.selection();
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealExpanded());
    }
  }

  void _revealExpanded() {
    if (!mounted || !_isExpanded) return;
    final rowBox = context.findRenderObject();
    final contentBox = _contentKey.currentContext?.findRenderObject();
    final scrollable = Scrollable.maybeOf(context);
    if (rowBox is! RenderBox || contentBox is! RenderBox) return;
    if (scrollable == null) return;
    final viewport = RenderAbstractViewport.maybeOf(rowBox);
    if (viewport == null) return;
    final position = scrollable.position;
    final finalHeight = rowBox.size.height + contentBox.size.height;
    final topAligned = viewport.getOffsetToReveal(rowBox, 0).offset;
    final bottomAligned = topAligned - position.viewportDimension + finalHeight;
    final target = position.pixels
        .clamp(bottomAligned, double.infinity)
        .clamp(double.negativeInfinity, topAligned)
        .clamp(position.minScrollExtent, double.infinity);
    if ((target - position.pixels).abs() < AppSizes.s1) return;
    position.animateTo(
      target,
      duration: AppMotion.expandGentle,
      curve: AppMotion.expandGentleCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final item = widget.item;
    final onOpenExercise = widget.onOpenExercise;
    final canExpand = item.exercises.isNotEmpty;

    return AnimatedContainer(
      duration: AppMotion.expandGentle,
      curve: AppMotion.expandGentleCurve,
      decoration: AppShapes.decoration(
        color: colors.backgroundPrimary,
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: _isExpanded ? colors.primaryAlt : colors.borderSubtle,
          width: AppSizes.s1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ScheduleRowHeader(
            item: item,
            isExpanded: _isExpanded,
            onToggle: canExpand ? _toggle : widget.onAddToday,
            onAddToday: widget.onAddToday,
            canExpand: canExpand,
          ),
          if (canExpand)
            AppCollapsibleSection(
              visible: _isExpanded,
              duration: AppMotion.expandGentle,
              expandCurve: AppMotion.expandGentleCurve,
              collapseCurve: AppMotion.expandGentleCurve,
              fadeInCurve: AppMotion.expandGentleFade,
              fadeOutCurve: AppMotion.expandGentleFade,
              child: Column(
                key: _contentKey,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(height: AppSizes.s1, color: colors.borderSubtle),
                  SizedBox(height: AppSpacing.xs),
                  for (final exercise in item.exercises)
                    ProgramSessionExerciseRow(
                      exercise: exercise,
                      onTap: onOpenExercise == null
                          ? null
                          : () => onOpenExercise(exercise.id),
                    ),
                  SizedBox(height: AppSpacing.xs),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ScheduleRowHeader extends StatelessWidget {
  const _ScheduleRowHeader({
    required this.item,
    required this.isExpanded,
    required this.canExpand,
    this.onToggle,
    this.onAddToday,
  });

  static const String _addLabel = 'Today';

  final ProgramScheduleItem item;
  final bool isExpanded;
  final bool canExpand;
  final VoidCallback? onToggle;
  final VoidCallback? onAddToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onAddToday = this.onAddToday;

    return PressScale(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            SizedBox(
              width: AppSizes.s40,
              child: Text(
                item.weekdayLabel,
                style: AppTypography.captionSemiBold.copyWith(
                  color: colors.primaryAlt,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    style: AppTypography.labelLargeSemiBold.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    item.detail,
                    style: AppTypography.bodySmallRegularTight.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (onAddToday != null) ...[
              SizedBox(width: AppSpacing.md),
              PressScale(
                onTap: onAddToday,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppGlyph(
                      AppIcons.addHabit,
                      size: AppIconSizes.md,
                      color: colors.primaryAlt,
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      _addLabel,
                      style: AppTypography.captionSemiBold.copyWith(
                        color: colors.primaryAlt,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (canExpand) ...[
              SizedBox(width: AppSpacing.md),
              AnimatedRotation(
                turns: isExpanded ? AppMotion.halfTurn : 0,
                duration: AppMotion.expandGentle,
                curve: AppMotion.expandGentleCurve,
                child: AppGlyph(
                  AppIcons.arrowDown,
                  size: AppIconSizes.xs,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ProgramSessionExerciseRow extends StatelessWidget {
  const ProgramSessionExerciseRow({
    super.key,
    required this.exercise,
    this.onTap,
  });

  final ProgramSessionExerciseItem exercise;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: AppSizes.s40,
              height: AppSizes.s40,
              clipBehavior: Clip.antiAlias,
              decoration: AppShapes.decoration(
                color: colors.backgroundElevated,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: RemoteImage(
                url: exercise.imageUrl,
                fallbackIcon: AppIcons.workouts,
                fallbackIconSize: AppIconSizes.sm,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    exercise.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMediumMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    exercise.targetLabel,
                    style: AppTypography.bodySmallRegularTight.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null) ...[
              SizedBox(width: AppSpacing.md),
              AppGlyph(
                AppIcons.chevronRight,
                size: AppIconSizes.sm,
                color: colors.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
