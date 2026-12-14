import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/images/app_photo_tile.dart';
import 'package:floww/core/workout/models/exercise_view_data.dart';

class ExerciseFocusRail extends StatelessWidget {
  const ExerciseFocusRail({
    super.key,
    required this.items,
    required this.onSelect,
  });

  final List<ExerciseFocusItem> items;
  final ValueChanged<ExerciseFocusItem> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: AppSpacing.lg),
            _FocusBubble(item: items[i], onTap: () => onSelect(items[i])),
          ],
        ],
      ),
    );
  }
}

class _FocusBubble extends StatelessWidget {
  const _FocusBubble({required this.item, required this.onTap});

  final ExerciseFocusItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSelected = item.isSelected;
    final badge = item.badge;

    return PressScale(
      onTap: onTap,
      child: SizedBox(
        width: AppSizes.s72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: AppMotion.expand,
                  curve: AppMotion.expandCurve,
                  width: AppSizes.s72,
                  height: AppSizes.s72,
                  padding: EdgeInsets.all(
                    isSelected ? AppSpacing.xs : AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isSelected
                        ? context.gradients.primaryButton
                        : null,
                    color: isSelected ? null : colors.borderSubtle,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: colors.primary.withValues(
                                alpha: AppOpacity.buttonGlowStrong,
                              ),
                              blurRadius: AppSizes.s24,
                              spreadRadius: -AppSizes.s4,
                            ),
                          ]
                        : null,
                  ),
                  child: AnimatedScale(
                    duration: AppMotion.expand,
                    curve: AppMotion.pop,
                    scale: isSelected ? 1 : AppMotion.tooltipStartScale,
                    child: _BubbleFace(item: item),
                  ),
                ),
                if (badge != null)
                  Positioned(
                    top: -AppSpacing.xxs,
                    right: -AppSpacing.xxs,
                    child: _BubbleBadge(label: badge),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.sm),
            AnimatedDefaultTextStyle(
              duration: AppMotion.expand,
              style: AppTypography.captionSemiBold.copyWith(
                color: isSelected ? colors.primaryAlt : colors.textSecondary,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BubbleFace extends StatelessWidget {
  const _BubbleFace({required this.item});

  final ExerciseFocusItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final imageUrl = item.imageUrl;

    if (imageUrl != null) {
      return AppPhotoTile(
        url: imageUrl,
        fallbackIcon: item.icon,
        size: null,
        radius: AppRadius.full,
      );
    }
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.backgroundSecondary,
      ),
      child: AppGlyph(item.icon, size: AppIconSizes.xl),
    );
  }
}

class _BubbleBadge extends StatelessWidget {
  const _BubbleBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      constraints: const BoxConstraints(
        minWidth: AppSizes.s20,
        minHeight: AppSizes.s20,
      ),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      alignment: Alignment.center,
      decoration: AppShapes.decoration(
        color: colors.primaryAlt,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: colors.backgroundPrimary, width: AppSizes.s2),
      ),
      child: Text(
        label,
        style: AppTypography.captionSemiBold.copyWith(
          color: colors.backgroundPrimary,
        ),
      ),
    );
  }
}
