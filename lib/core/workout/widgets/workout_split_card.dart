import 'package:flutter/material.dart';

import 'package:floww/config/widgets/images/status_mark_badge.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/remote_image.dart';
import 'package:floww/core/workout/widgets/hero_title_text.dart';
import 'package:floww/core/workout/widgets/workout_hero_photo.dart';

class WorkoutSplitCard extends StatelessWidget {
  const WorkoutSplitCard({
    super.key,
    required this.imageUrl,
    required this.eyebrow,
    required this.title,
    required this.details,
    this.action,
    this.footer,
    this.onTap,
    this.isHighlighted = false,
    this.fillsDetails = false,
  });

  static const double _photoWidth = AppSizes.s128;
  static const double _cardHeight = AppSizes.s240 + AppSpacing.xl;
  static const EdgeInsets _detailsPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.xl,
    vertical: AppSpacing.lg,
  );

  final String? imageUrl;
  final Widget eyebrow;
  final String title;
  final Widget details;
  final Widget? action;
  final Widget? footer;
  final VoidCallback? onTap;
  final bool isHighlighted;
  final bool fillsDetails;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final borderRadius = BorderRadius.circular(AppRadius.xl2);
    final action = this.action;
    final footer = this.footer;

    return PressScale(
      onTap: onTap,
      child: Container(
        height: _cardHeight,
        clipBehavior: Clip.antiAlias,
        decoration: AppShapes.decoration(
          color: colors.backgroundPrimary,
          borderRadius: borderRadius,
          shadows: isHighlighted
              ? AppShapes.highlightGlow(colors.primary)
              : null,
        ),
        foregroundDecoration: AppShapes.decoration(
          borderRadius: borderRadius,
          side: isHighlighted
              ? AppShapes.highlightSide(colors.primary)
              : BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: _photoWidth,
              child: RemoteImage(
                url: imageUrl,
                alignment: WorkoutHeroPhoto.subjectFocus,
                fallbackIcon: AppIcons.workouts,
                fallbackIconSize: AppSizes.s40,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
                      child: eyebrow,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
                      child: _WorkoutSplitCardHeading(title: title),
                    ),
                    Expanded(
                      child: fillsDetails
                          ? Padding(padding: _detailsPadding, child: details)
                          : SingleChildScrollView(
                              physics: const NeverScrollableScrollPhysics(),
                              padding: _detailsPadding,
                              child: details,
                            ),
                    ),
                    if (action != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        child: action,
                      ),
                    if (footer != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        child: footer,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WorkoutSplitCardEyebrow extends StatelessWidget {
  const WorkoutSplitCardEyebrow({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = this.icon;

    return Row(
      children: [
        if (icon != null) ...[
          StatusMarkBadge(icon: icon, size: AppSizes.s20),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmallExtraBold.copyWith(
              color: colors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _WorkoutSplitCardHeading extends StatelessWidget {
  const _WorkoutSplitCardHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return HeroTitleText(
      text: title.toUpperCase(),
      maxLines: 2,
      style: AppTypography.heroTitle.copyWith(
        color: context.colors.textPrimary,
      ),
    );
  }
}
