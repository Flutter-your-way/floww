import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/dates/date_change_direction.dart';
import 'package:floww/config/widgets/animations/date_change_transition.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class DateSelectorPill extends StatelessWidget {
  const DateSelectorPill({
    super.key,
    required this.label,
    this.direction = DateChangeDirection.forward,
    this.onPrevious,
    this.onNext,
    this.onTapDate,
  });

  final String label;
  final DateChangeDirection direction;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onTapDate;

  @override
  Widget build(BuildContext context) {
    final contentColor = context.colors.textPrimary;

    return Container(
      height: AppSizes.s44,
      decoration: AppShapes.decoration(
        color: context.colors.surfaceTranslucent,
        borderRadius: BorderRadius.circular(AppRadius.xl3),
        side: BorderSide(
          color: context.colors.borderAccent,
          width: AppSizes.s1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PillArrow(icon: AppIcons.chevronLeft, onTap: onPrevious),
          GestureDetector(
            onTap: onTapDate,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppGlyph(
                    AppIcons.calendar,
                    color: contentColor,
                    size: AppIconSizes.sm,
                  ),
                  SizedBox(width: AppSpacing.xs),
                  DateChangeTransition(
                    value: label,
                    direction: direction,
                    duration: AppMotion.fast,
                    distance: AppMotion.slideDistanceSmall,
                    child: Text(
                      label,
                      style: AppTypography.bodyLargeSemiBoldTight.copyWith(
                        color: contentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _PillArrow(icon: AppIcons.chevronRight, onTap: onNext),
        ],
      ),
    );
  }
}

class _PillArrow extends StatelessWidget {
  const _PillArrow({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.textPrimary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: AppSizes.s44,
        child: AppGlyph(
          icon,
          size: AppIconSizes.sm,
          color: onTap == null
              ? color.withValues(alpha: AppOpacity.disabled)
              : color,
        ),
      ),
    );
  }
}
