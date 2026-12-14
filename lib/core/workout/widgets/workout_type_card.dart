import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/images/remote_image.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';

class WorkoutTypeCard extends StatelessWidget {
  const WorkoutTypeCard({
    super.key,
    required this.discipline,
    required this.isSelected,
    required this.progress,
    required this.onTap,
  });

  final WorkoutDiscipline discipline;
  final bool isSelected;
  final Animation<double> progress;
  final VoidCallback onTap;

  static const double _photoWidthFactor = 0.84;
  static const double _idlePhotoOpacity = 0.55;
  static const double _idleTitleOpacity = 0.72;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.lg);
    final accent = colors.primary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: discipline.label,
      excludeSemantics: true,
      child: FadeTransition(
        opacity: progress,
        child: AnimatedBuilder(
          animation: progress,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, (progress.value - 1) * AppMotion.typeMenuRowRise),
            child: Transform.scale(
              scale:
                  AppMotion.typeMenuStartScale +
                  (1 - AppMotion.typeMenuStartScale) * progress.value,
              child: child,
            ),
          ),
          child: PressScale(
            onTap: onTap,
            child: Container(
              height: AppSizes.s96,
              clipBehavior: Clip.antiAlias,
              decoration: AppShapes.decoration(
                color: colors.backgroundPrimary,
                borderRadius: radius,
                shadows: isSelected
                    ? [
                        BoxShadow(
                          color: accent.withValues(
                            alpha: AppOpacity.buttonGlowStrong,
                          ),
                          blurRadius: AppSizes.s24,
                        ),
                      ]
                    : null,
              ),
              foregroundDecoration: AppShapes.decoration(
                borderRadius: radius,
                side: BorderSide(
                  color: isSelected ? accent : colors.borderSubtle,
                  width: isSelected ? AppSizes.s2 : AppSizes.s1,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      widthFactor: _photoWidthFactor,
                      heightFactor: 1,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Opacity(
                            opacity: isSelected ? 1 : _idlePhotoOpacity,
                            child: RemoteImage(
                              url: discipline.photo,
                              fallbackIcon: discipline.icon,
                              fallbackIconSize: AppIconSizes.md,
                              alignment: Alignment.centerRight,
                              showSpinner: false,
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: context.gradients.photoSideScrim,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Row(
                      children: [
                        WorkoutTypeIconDisc(discipline: discipline),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Text(
                            discipline.label,
                            maxLines: 1,
                            style: AppTypography.heading3ExtraBoldItalic
                                .copyWith(
                                  color: isSelected
                                      ? accent
                                      : colors.textPrimary.withValues(
                                          alpha: _idleTitleOpacity,
                                        ),
                                  shadows: isSelected
                                      ? [
                                          Shadow(
                                            color: accent.withValues(
                                              alpha:
                                                  AppOpacity.buttonGlowStrong,
                                            ),
                                            blurRadius: AppSizes.s16,
                                          ),
                                        ]
                                      : null,
                                ),
                          ),
                        ),
                        if (isSelected)
                          WorkoutTypeCheckDisc(progress: progress),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WorkoutTypeIconDisc extends StatelessWidget {
  const WorkoutTypeIconDisc({super.key, required this.discipline});

  final WorkoutDiscipline discipline;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: AppSizes.s40,
      height: AppSizes.s40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.textPrimary.withValues(alpha: AppOpacity.frostedTile),
        border: Border.all(color: colors.borderMedium, width: AppSizes.s1),
      ),
      child: AppGlyph(discipline.icon, size: AppIconSizes.sm),
    );
  }
}

class WorkoutTypeCheckDisc extends StatelessWidget {
  const WorkoutTypeCheckDisc({super.key, required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ScaleTransition(
      scale: CurvedAnimation(
        parent: progress,
        curve: AppMotion.typeMenuPopCurve,
      ),
      child: Container(
        width: AppSizes.s32,
        height: AppSizes.s32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.primary,
          border: Border.all(
            color: colors.backgroundPrimary,
            width: AppSizes.s2,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: AppOpacity.iconGlow),
              blurRadius: AppSizes.s12,
            ),
          ],
        ),
        child: AppGlyph(
          AppIcons.check,
          size: AppIconSizes.xs,
          color: colors.backgroundPrimary,
          monochrome: true,
        ),
      ),
    );
  }
}
