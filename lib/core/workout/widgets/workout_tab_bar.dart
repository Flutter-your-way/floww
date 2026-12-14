import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/workout/models/workout_tab.dart';

class WorkoutTabBar extends StatelessWidget {
  const WorkoutTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  static const double _indicatorWidthFactor = 0.42;

  final List<WorkoutTab> tabs;
  final WorkoutTab selected;
  final ValueChanged<WorkoutTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = tabs.length;
    if (count == 0) return const SizedBox.shrink();
    final index = tabs.indexOf(selected).clamp(0, count - 1);
    final alignX = count == 1 ? 0.0 : -1 + 2 * index / (count - 1);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.sizes.screenHorizontalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: AppSizes.s40,
            child: Row(
              children: [
                for (final tab in tabs)
                  Expanded(
                    child: _WorkoutTab(
                      label: tab.label,
                      isSelected: tab == selected,
                      onTap: () {
                        if (tab == selected) return;
                        HapticManager.selection();
                        onSelected(tab);
                      },
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: AppSizes.s4,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(height: AppSizes.s1, color: colors.borderSubtle),
                AnimatedAlign(
                  duration: AppMotion.tabSwitch,
                  curve: AppMotion.segmentCurve,
                  alignment: Alignment(alignX, 0),
                  child: FractionallySizedBox(
                    widthFactor: 1 / count,
                    heightFactor: 1,
                    child: const Center(
                      child: FractionallySizedBox(
                        widthFactor: _indicatorWidthFactor,
                        heightFactor: 1,
                        child: _GlowIndicator(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowIndicator extends StatelessWidget {
  const _GlowIndicator();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: AppShapes.decoration(
        gradient: context.gradients.primaryButton,
        borderRadius: BorderRadius.circular(AppRadius.full),
        shadows: [
          BoxShadow(
            color: colors.primary.withValues(alpha: AppOpacity.guideGlow),
            blurRadius: AppSizes.s12,
            spreadRadius: AppSizes.s1,
          ),
        ],
      ),
    );
  }
}

class _WorkoutTab extends StatelessWidget {
  const _WorkoutTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedDefaultTextStyle(
              duration: AppMotion.tabSwitch,
              curve: AppMotion.segmentCurve,
              style: AppTypography.labelMediumSemiBold.copyWith(
                color: isSelected ? colors.textPrimary : colors.textMuted,
              ),
              child: Text(label, maxLines: 1),
            ),
          ),
        ),
      ),
    );
  }
}
