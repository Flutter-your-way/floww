import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/tab_reveal_scope.dart';
import 'package:floww/core/progress/models/progress_view_data.dart';

class ProgressBarChart extends StatelessWidget {
  const ProgressBarChart({
    super.key,
    required this.bars,
    this.trackHeight = defaultTrackHeight,
    this.spacing = AppSpacing.md,
  });

  static const double defaultTrackHeight = 203;

  final List<ProgressBarPoint> bars;
  final double trackHeight;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey((
        TabRevealScope.epochOf(context),
        Object.hashAll(bars.map((bar) => (bar.label, bar.fraction))),
      )),
      tween: Tween<double>(begin: 0, end: 1),
      duration: AppMotion.chartRise,
      builder: (context, t, child) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < bars.length; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            Expanded(
              child: _ProgressBar(
                bar: bars[i],
                trackHeight: trackHeight,
                rise: _riseOf(t, i),
              ),
            ),
          ],
        ],
      ),
    );
  }

  double _riseOf(double t, int index) {
    final start = (index * AppMotion.chartRiseStep).clamp(0.0, 1.0);
    final end = (start + AppMotion.chartRiseSpan).clamp(start, 1.0);
    return AppMotion.chartRiseCurve.transform(
      Interval(start, end).transform(t),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.bar,
    required this.trackHeight,
    required this.rise,
  });

  static const double _badgeHeight = AppSizes.s16;
  static const double _badgeOverlap = AppSizes.s4;
  static const double _badgeBorderWidth = AppSizes.s1;
  static const double _badgeShadowBlur = AppSizes.s4;
  static const double _badgeShadowOpacity = 0.25;
  static const double _trackPadding = AppSizes.s2;

  final ProgressBarPoint bar;
  final double trackHeight;
  final double rise;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fillHeight = trackHeight * bar.fraction.clamp(0.0, 1.0) * rise;
    final badgeLabel = bar.badgeLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          height: trackHeight,
          padding: const EdgeInsets.all(_trackPadding),
          alignment: Alignment.bottomCenter,
          decoration: AppShapes.decoration(
            color: colors.borderSubtle,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: badgeLabel != null
              ? _ProgressBarFill(
                  height: fillHeight,
                  badge: Opacity(
                    opacity: rise,
                    child: _ProgressBarBadge(
                      label: badgeLabel,
                      height: _badgeHeight,
                      borderWidth: _badgeBorderWidth,
                      shadowBlur: _badgeShadowBlur,
                      shadowOpacity: _badgeShadowOpacity,
                    ),
                  ),
                  badgeOverlap: _badgeOverlap,
                )
              : bar.fraction > 0
              ? _ProgressBarFill(
                  height: fillHeight,
                  badge: const SizedBox.shrink(),
                  badgeOverlap: _badgeOverlap,
                )
              : const SizedBox.shrink(),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          bar.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.captionMediumSmall.copyWith(
            color: colors.textFaint,
          ),
        ),
      ],
    );
  }
}

class _ProgressBarFill extends StatelessWidget {
  const _ProgressBarFill({
    required this.height,
    required this.badge,
    required this.badgeOverlap,
  });

  final double height;
  final Widget badge;
  final double badgeOverlap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: AppShapes.decoration(
                gradient: context.gradients.barFill,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
            ),
          ),
          Positioned(top: -badgeOverlap, child: badge),
        ],
      ),
    );
  }
}

class _ProgressBarBadge extends StatelessWidget {
  const _ProgressBarBadge({
    required this.label,
    required this.height,
    required this.borderWidth,
    required this.shadowBlur,
    required this.shadowOpacity,
  });

  final String label;
  final double height;
  final double borderWidth;
  final double shadowBlur;
  final double shadowOpacity;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: AppShapes.decoration(
        color: colors.primaryDeep,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: colors.textPrimary, width: borderWidth),
        shadows: [
          BoxShadow(
            color: colors.backgroundPrimary.withValues(alpha: shadowOpacity),
            offset: const Offset(0, AppSizes.s2),
            blurRadius: shadowBlur,
          ),
        ],
      ),
      child: Text(
        label,
        style: AppTypography.captionMedium.copyWith(
          color: colors.backgroundSecondary,
        ),
      ),
    );
  }
}
